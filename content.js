/* Public-site content loader.
   Reads PUBLISHED content from Supabase (read-only, public key) and applies it on top of the built-in page.
   If Supabase is unreachable or empty, the built-in content stays exactly as it is. */
(() => {
  const URL_ = window.SUPABASE_URL, KEY = window.SUPABASE_KEY;
  const on = !!(URL_ && KEY && !String(KEY).startsWith('sb_secret'));
  const page = document.body.dataset.page || 'index';
  const lang = () => (document.documentElement.lang === 'hi' ? 'hi' : 'en');
  const esc = (s) => String(s == null ? '' : s).replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;').replace(/"/g, '&quot;');
  const markup = (s) => esc(String(s || '').trim()).replace(/\*([^*\n]+)\*/g, '<i>$1</i>').replace(/\n/g, '<br>');
  const api = (path) => on ? fetch(`${URL_}/rest/v1/${path}`, { headers: { apikey: KEY, Authorization: 'Bearer ' + KEY } }).then((r) => (r.ok ? r.json() : [])).catch(() => []) : Promise.resolve([]);
  const mediaUrl = (p) => !p ? '' : (/^(assets\/|https?:|data:)/.test(p) ? p.replace(/ /g, '%20') : `${URL_}/storage/v1/object/public/media/${encodeURI(p)}`);
  const isVideo = (p) => /\.(mp4|webm)$/i.test(p || '');
  const cache = {};
  const module_ = (m) => cache[m] || (cache[m] = Promise.all([
    api(`folders?module=eq.${m}&published=eq.true&order=sort.asc,created_at.asc`),
    api(`items?module=eq.${m}&published=eq.true&order=sort.asc,created_at.asc`)]).then(([folders, items]) => ({ folders, items })));
  window.Chhatri = { module: module_, mediaUrl, isVideo, esc };

  /* bilingual helper: attributes + text for the current language */
  const bi = (en, hi) => ({ a: `data-en="${esc(en)}" data-hi="${esc(hi || en)}"`, t: esc(lang() === 'hi' ? (hi || en) : en) });
  const tag = (name, en, hi, cls) => { const b = bi(en, hi); return `<${name}${cls ? ` class="${cls}"` : ''} ${b.a}>${b.t}</${name}>`; };
  const pad = (n) => String(n).padStart(2, '0');
  const ttl = (i) => (lang() === 'hi' && i.title_hi) || i.title_en || '';

  /* ---------- fixed page text + pictures (page_content) ---------- */
  function applyPageContent(rows) {
    let texts = false;
    rows.forEach((r) => {
      if (r.media_path) {
        const el = document.querySelector(`[data-ci="${CSS.escape(r.key)}"]`);
        if (el) {
          const u = mediaUrl(r.media_path);
          if (el.tagName === 'IMG') el.src = u;
          else if (el.tagName === 'VIDEO') el.poster = u;
          else if (el.tagName === 'SOURCE') { el.src = u; el.parentElement.load && el.parentElement.load(); }
          else el.style.backgroundImage = `url("${u}")`;
        }
      }
      if (r.en != null || r.hi != null) {
        const el = document.querySelector(`[data-ck="${CSS.escape(r.key)}"]`);
        if (el && (r.en || r.hi)) { el.dataset.en = markup(r.en || r.hi); el.dataset.hi = markup(r.hi || r.en); texts = true; }
      }
    });
    return texts;
  }

  /* ---------- gallery ---------- */
  function figureGallery(i, n) {
    const src = mediaUrl(i.media_path), t = ttl(i);
    if (isVideo(i.media_path)) return `<figure class="archive-item archive-video-item"><video controls playsinline preload="metadata" src="${esc(src)}#t=0.1"></video><figcaption><span>${pad(n)}</span><b>${esc(t)}</b></figcaption></figure>`;
    return `<figure class="archive-item"><button aria-label="Open ${esc(t)}" class="archive-image-button" data-lightbox-alt="${esc(t)}" data-lightbox-src="${esc(src)}" type="button"><img alt="${esc(t)}" loading="lazy" src="${esc(src)}"></button><figcaption><span>${pad(n)}</span><b>${esc(t)}</b></figcaption></figure>`;
  }
  const imgs = (list) => list.filter((i) => i.media_path && !isVideo(i.media_path) && !/\.pdf$/i.test(i.media_path));
  function renderGallery({ folders, items }) {
    const home = document.getElementById('galleryHome'), grid = document.querySelector('.folder-grid'); if (!home || !grid || !folders.length) return false;
    document.querySelectorAll('.folder-view').forEach((v) => v.remove()); grid.replaceChildren();
    let after = home;
    folders.forEach((f, k) => {
      const its = items.filter((i) => i.folder_id === f.id && i.media_path && !/\.pdf$/i.test(i.media_path)), firstImg = its.find((i) => !isVideo(i.media_path)), cover = f.cover_path || (firstImg && firstImg.media_path), no = 'COLLECTION ' + pad(k + 1);
      const paper = its[0] && /paper/i.test(its[0].media_path) ? ' paper-cover' : '';
      grid.insertAdjacentHTML('beforeend', `<button aria-controls="${f.id}Folder" class="folder-card" data-open-folder="${f.id}" type="button"><span class="folder-tab"></span><span class="folder-cover${paper}">${cover ? `<img alt="" loading="lazy" src="${esc(mediaUrl(cover))}">` : ''}<span class="folder-count">${pad(its.length)} ITEMS</span></span><span class="folder-meta"><span class="folder-label">${no}</span>${tag('strong', f.name_en, f.name_hi)}${f.desc_en ? tag('span', f.desc_en, f.desc_hi, 'folder-description') : ''}<span class="folder-open">OPEN FOLDER <i>↗</i></span></span></button>`);
      const sec = document.createElement('section'); sec.className = 'folder-view section'; sec.id = f.id + 'Folder'; sec.hidden = true;
      sec.innerHTML = `<div class="folder-view-head"><button class="back-folders" data-back-folders type="button">← ALL FOLDERS</button><p class="archive-kicker">${no}</p>${tag('h2', f.name_en, f.name_hi)}${f.desc_en ? tag('p', f.desc_en, f.desc_hi) : ''}</div><div class="archive-grid">${its.map((i, n) => figureGallery(i, n + 1)).join('')}</div>`;
      after.after(sec); after = sec;
    });
    return true;
  }

  /* ---------- restoration ---------- */
  function renderRestoration({ folders, items }) {
    const next = document.querySelector('main > .next-page'); if (!folders.length || !next) return false;
    document.querySelectorAll('.restoration-collection').forEach((s) => s.remove());
    folders.forEach((f, k) => {
      const its = imgs(items.filter((i) => i.folder_id === f.id)), s = document.createElement('section');
      s.className = 'restoration-collection ' + (k % 2 ? 'after-collection' : 'prior-collection');
      s.innerHTML = `<div class="collection-heading"><div>${tag('p', 'COLLECTION · ' + pad(k + 1), 'संग्रह · ' + pad(k + 1), 'eyebrow')}${tag('h2', f.name_en, f.name_hi)}${f.desc_en ? tag('p', f.desc_en, f.desc_hi) : ''}</div></div><div class="refined-gallery">${its.map((i) => { const u = esc(mediaUrl(i.media_path)); return `<figure class="archive-photo refined-photo"><a class="archive-lightbox" href="${u}"><img alt="${esc(ttl(i))}" loading="lazy" src="${u}"></a></figure>`; }).join('')}</div>`;
      next.before(s);
    });
    return true;
  }

  /* ---------- press / videos ---------- */
  function renderPress({ items }) {
    const g = document.getElementById('pressGrid'); if (!g || !items.length) return false;
    g.innerHTML = items.filter((i) => i.media_path).map((i, n) => {
      const u = esc(mediaUrl(i.media_path)), t = esc(ttl(i)), pdf = /\.pdf$/i.test(i.media_path);
      return `<figure class="archive-photo press-photo"><a class="archive-lightbox" href="${u}"${pdf ? ' target="_blank" rel="noopener"' : ''}>${pdf ? `<span class="pdf-tile">PDF</span>` : `<img alt="${t}" loading="lazy" src="${u}">`}</a><figcaption><b>${pad(n + 1)}</b><span>${t}</span></figcaption></figure>`;
    }).join('');
    return true;
  }
  const youtube = (u) => { const m = String(u || '').match(/(?:youtu\.be\/|v=|embed\/|shorts\/)([\w-]{11})/); return m ? `https://www.youtube-nocookie.com/embed/${m[1]}` : ''; };
  function renderVideos({ items }) {
    const g = document.getElementById('videoList'); if (!g || !items.length) return false;
    g.innerHTML = items.map((i) => {
      const yt = youtube(i.link_url); let frame = '';
      if (yt) frame = `<iframe allowfullscreen loading="lazy" referrerpolicy="strict-origin-when-cross-origin" src="${yt}" title="${esc(ttl(i))}"></iframe>`;
      else if (i.media_path && isVideo(i.media_path)) frame = `<video controls playsinline preload="metadata" src="${esc(mediaUrl(i.media_path))}"></video>`;
      else if (i.link_url && /^https:\/\//.test(i.link_url)) frame = `<a class="video-link" href="${esc(i.link_url)}" rel="noopener" target="_blank">WATCH ↗</a>`;
      else return '';
      const body = lang() === 'hi' && i.body_hi ? i.body_hi : i.body_en;
      return `<article class="video-card"><div class="video-frame">${frame}</div><div class="video-meta">${tag('h3', i.title_en, i.title_hi)}${body ? tag('p', i.body_en, i.body_hi) : ''}</div></article>`;
    }).join('');
    return true;
  }

  /* ---------- heritage / architecture extra entries ---------- */
  function renderEntries({ items }) {
    if (!items.length) return false; const main = document.querySelector('main'), next = main.querySelector(':scope > .next-page');
    const s = document.createElement('section'); s.className = 'dyn-entries section';
    s.innerHTML = `<div class="section-index">${tag('span', 'FROM THE ARCHIVE', 'अभिलेख से')}</div><div class="dyn-grid">${items.map((i) => {
      const m = i.media_path ? (isVideo(i.media_path) ? `<video controls playsinline preload="metadata" src="${esc(mediaUrl(i.media_path))}"></video>` : `<img alt="${esc(ttl(i))}" loading="lazy" src="${esc(mediaUrl(i.media_path))}">`) : '';
      return `<article class="dyn-card">${m ? `<div class="dyn-media">${m}</div>` : ''}<div class="dyn-copy">${i.label_en ? tag('small', i.label_en, i.label_hi) : ''}${tag('h3', i.title_en, i.title_hi)}${i.body_en ? tag('div', i.body_en, i.body_hi, 'dyn-body') : ''}${i.link_url && /^https:\/\//.test(i.link_url) ? `<a class="dyn-link" href="${esc(i.link_url)}" rel="noopener" target="_blank">READ MORE ↗</a>` : ''}</div></article>`;
    }).join('')}</div>`;
    next ? next.before(s) : main.append(s); return true;
  }

  /* ---------- temple cards (Architecture page) ---------- */
  function renderTemples({ items }) {
    const grid = document.querySelector('.temple-cards-grid'); if (!grid || !items.length) return false;
    grid.innerHTML = items.map((i, n) => {
      const src = i.media_path ? esc(mediaUrl(i.media_path)) : '', pos = /^[a-z0-9% .-]{1,30}$/i.test(i.label_en || '') ? i.label_en : '';
      return `<article class="temple-card"><div class="temple-card-image">${src ? `<img alt="${esc(ttl(i))}" loading="lazy" src="${src}"${pos ? ` style="object-position:${esc(pos)}"` : ''}>` : ''}</div><div class="temple-card-copy"><span class="temple-card-number">${pad(n + 1)}</span>${tag('h3', i.title_en, i.title_hi)}${i.body_en ? tag('p', i.body_en, i.body_hi) : ''}</div></article>`;
    }).join('');
    return true;
  }

  /* ---------- section order (set from the dashboard, "Page sections") ---------- */
  function applyLayout(order) {
    const els = order.map((id) => document.getElementById(id)).filter(Boolean); if (els.length < 2) return;
    const slots = els.slice().sort((a, b) => (a.compareDocumentPosition(b) & Node.DOCUMENT_POSITION_FOLLOWING ? -1 : 1));
    const marks = slots.map((e) => { const m = document.createComment('slot'); e.before(m); return m; });
    marks.forEach((m, n) => m.replaceWith(els[n]));
  }

  /* ---------- visit settings ---------- */
  function applyVisit(row) {
    const v = row && row.value; if (!v) return false; let any = false;
    [['address', v.address_en, v.address_hi], ['info', v.info_en, v.info_hi]].forEach(([k, en, hi]) => {
      const el = document.querySelector(`[data-visit="${k}"]`); if (el && (en || hi)) { el.dataset.en = markup(en || hi); el.dataset.hi = markup(hi || en); any = true; }
    });
    const f = document.querySelector('[data-visit="map"]'); if (f && v.map_url && v.map_url.startsWith('https://www.google.com/maps/embed')) f.src = v.map_url;
    return any;
  }

  /* ---------- visitor count ---------- */
  function track() {
    if (!on || !/^https?:$/.test(location.protocol)) return;
    try {
      // 1. Never count: local testing, bots/automated browsers, or a signed-in admin's own browsing.
      if (/^(localhost|127\.0\.0\.1|\[::1\]|0\.0\.0\.0)$/.test(location.hostname) || /\.local$/.test(location.hostname)) return;
      if (navigator.webdriver || /bot|crawl|spider|slurp|headless|preview|lighthouse|facebookexternalhit|whatsapp|telegram/i.test(navigator.userAgent)) return;
      for (let i = 0; i < localStorage.length; i++) { const k = localStorage.key(i); if (/^sb-.*-auth-token$/.test(k)) return; }
      // 2. Count a visitor once per browser; count a page once per tab session (refreshes are not new views).
      let id = localStorage.getItem('visitor'); if (!id) { id = crypto.randomUUID(); localStorage.setItem('visitor', id); }
      let page = location.pathname.replace(/\/index\.html$/, '/').replace(/(.)\/+$/, '$1'); if (page === '') page = '/';
      const seen = 'tracked:' + page; if (sessionStorage.getItem(seen)) return; sessionStorage.setItem(seen, '1');
      // 3. Look up country + city once per browser session (cached), then send.
      const send = (country, city) => fetch(`${URL_}/rest/v1/rpc/track_visit`, { method: 'POST', keepalive: true, headers: { apikey: KEY, Authorization: 'Bearer ' + KEY, 'Content-Type': 'application/json' }, body: JSON.stringify({ p_page: page, p_visitor: id, p_country: country || null, p_city: city || null }) }).catch(() => {});
      let geo = null; try { geo = JSON.parse(sessionStorage.getItem('geo') || 'null'); } catch (e) {}
      if (geo) return send(geo.c, geo.t);
      const t = new AbortController(); setTimeout(() => t.abort(), 3000);
      const done = (c, t2) => { if (c) sessionStorage.setItem('geo', JSON.stringify({ c, t: t2 || null })); send(c, t2); };
      fetch('https://ipwho.is/?fields=success,country_code,city', { signal: t.signal }).then((r) => r.json()).then((j) => {
        if (j && j.success !== false && j.country_code) done(j.country_code, j.city);
        else throw 0;
      }).catch(() => {
        const t3 = new AbortController(); setTimeout(() => t3.abort(), 2500);
        fetch('https://www.cloudflare.com/cdn-cgi/trace', { signal: t3.signal }).then((r) => r.text()).then((x) => done((x.match(/loc=([A-Z]{2})/) || [])[1], null)).catch(() => send(null, null));
      });
    } catch (e) {}
  }

  /* ---------- run ---------- */
  const RENDER = { gallery: renderGallery, press: renderPress, heritage: renderEntries, architecture: renderEntries };
  const SHIFTABLE = { index: 1, heritage: 1, architecture: 1 };
  async function run() {
    if (!on) return;
    const [rows, mod, visit, temples, layout] = await Promise.all([
      api(`page_content?page=eq.${page}&status=eq.published&select=key,en,hi,media_path`),
      RENDER[page] ? module_(page) : Promise.resolve(null),
      page === 'visit' ? api('settings?key=eq.visit') : Promise.resolve([]),
      page === 'architecture' ? module_('temples') : Promise.resolve(null),
      SHIFTABLE[page] ? api('settings?key=eq.layout') : Promise.resolve([])]);
    let changed = applyPageContent(rows);
    if (mod && RENDER[page](mod)) changed = true;
    if (page === 'visit' && applyVisit(visit[0])) changed = true;
    if (temples && renderTemples(temples)) changed = true;
    const lay = layout[0] && layout[0].value && layout[0].value[page]; if (Array.isArray(lay)) applyLayout(lay);
    if (changed && window.setLang) window.setLang(lang(), false);
    document.dispatchEvent(new CustomEvent('chhatri:content'));
  }
  document.addEventListener('langchange', () => {}); // generated markup already carries data-en / data-hi, setLang swaps it
  run().catch(() => {}); track();
})();
