/* One shared photo viewer (gallery, restoration, press). Prev/next, arrows, swipe, Esc. */
(() => {
  const SEL = '[data-lightbox-src], .refined-photo a[href], .press-photo a.archive-lightbox';
  const GROUPS = '.archive-grid, .refined-gallery, .press-grid, .snapshots-grid-refined';
  let box, img, cap, count, list = [], idx = 0, opener, sx = null;
  const srcOf = (el) => el.dataset.lightboxSrc || el.getAttribute('href');
  const altOf = (el) => el.dataset.lightboxAlt || (el.querySelector('img') && el.querySelector('img').alt) || '';
  function build() {
    box = document.createElement('div'); box.className = 'cl-lightbox'; box.hidden = true;
    box.setAttribute('role', 'dialog'); box.setAttribute('aria-modal', 'true'); box.setAttribute('aria-label', 'Photograph viewer');
    box.innerHTML = '<button class="cl-close" type="button" aria-label="Close">×</button><button class="cl-prev" type="button" aria-label="Previous">‹</button><figure><img alt=""><figcaption></figcaption></figure><button class="cl-next" type="button" aria-label="Next">›</button><span class="cl-count"></span>';
    document.body.append(box);
    img = box.querySelector('img'); cap = box.querySelector('figcaption'); count = box.querySelector('.cl-count');
    box.querySelector('.cl-close').onclick = close; box.querySelector('.cl-prev').onclick = () => go(idx - 1); box.querySelector('.cl-next').onclick = () => go(idx + 1);
    box.addEventListener('click', (e) => { if (e.target === box || e.target.tagName === 'FIGURE') close(); });
    box.addEventListener('touchstart', (e) => { sx = e.touches[0].clientX; }, { passive: true });
    box.addEventListener('touchend', (e) => { if (sx === null) return; const d = e.changedTouches[0].clientX - sx; if (Math.abs(d) > 50) go(idx + (d < 0 ? 1 : -1)); sx = null; });
  }
  function go(n) {
    if (!list.length) return; idx = (n + list.length) % list.length; const el = list[idx];
    img.classList.remove('in'); img.src = srcOf(el); img.alt = altOf(el); cap.textContent = altOf(el);
    count.textContent = `${String(idx + 1).padStart(2, '0')} / ${String(list.length).padStart(2, '0')}`;
    box.classList.toggle('single', list.length < 2); requestAnimationFrame(() => img.classList.add('in'));
  }
  function open(el) {
    if (!box) build(); const scope = el.closest(GROUPS) || document;
    list = [...scope.querySelectorAll(SEL)]; idx = Math.max(0, list.indexOf(el)); opener = el;
    box.hidden = false; document.documentElement.classList.add('cl-lock'); go(idx); box.querySelector('.cl-close').focus();
  }
  function close() { if (!box || box.hidden) return; box.hidden = true; img.removeAttribute('src'); document.documentElement.classList.remove('cl-lock'); opener && opener.focus && opener.focus(); }
  document.addEventListener('click', (e) => { const el = e.target.closest(SEL); if (!el) return; e.preventDefault(); open(el); });
  document.addEventListener('keydown', (e) => { if (!box || box.hidden) return; if (e.key === 'Escape') close(); else if (e.key === 'ArrowRight') go(idx + 1); else if (e.key === 'ArrowLeft') go(idx - 1); });
})();
