/* Admin sign-in pop-up.
   Opens over the HOME page; everything behind it is blurred, only the card is sharp.
   Click the blurred area (or press Esc / ×) to go back to the home page.
   From any other page, the ADMIN link goes to index.html?login=1 which opens this card. */
(() => {
  if (window.chhatriLogin) return; window.chhatriLogin = true;
  const isHome = /(^|\/)(index\.html)?$/.test(location.pathname);
  let client, box;
  const load = (src) => new Promise((ok, fail) => { const t = document.createElement('script'); t.src = src; t.onload = ok; t.onerror = fail; document.head.append(t); });
  async function connect() {
    if (client) return client;
    if (!window.supabase) await load('https://cdn.jsdelivr.net/npm/@supabase/supabase-js@2.45.4/dist/umd/supabase.js');
    if (!window.SUPABASE_URL) await load('supabase-config.js');
    return (client = window.supabase.createClient(window.SUPABASE_URL, window.SUPABASE_KEY));
  }
  const isAdmin = async (db, id) => !!(await db.from('admins').select('user_id').eq('user_id', id).maybeSingle()).data;
  const DOMAIN = 'admin.chhatri.in';   // hidden: a username like "shristy" signs in as shristy@admin.chhatri.in
  /* spaces are ignored: "Mantri Admin" = mantriadmin */
  const toEmail = (v) => { v = v.trim().toLowerCase(); return v.includes('@') ? v : v.replace(/\s+/g, '') + '@' + DOMAIN; };
  const hi = () => document.documentElement.lang === 'hi';
  const T = (en, h) => (hi() ? h : en);

  function close() {
    if (!box) return;
    box.classList.remove('on'); const b = box; box = null;
    setTimeout(() => b.remove(), 250);
    document.documentElement.classList.remove('login-open');
    document.getElementById('nav') && document.querySelector('.admin-link') && document.querySelector('.admin-link').focus();
    if (/[?&]login=/.test(location.search)) history.replaceState(null, '', location.pathname);
  }
  async function open() {
    if (box) return;
    try { const db = await connect(); const { data } = await db.auth.getSession(); if (data.session && await isAdmin(db, data.session.user.id)) { location.href = 'dashboard.html'; return; } } catch (e) {}
    if (box) return;
    box = document.createElement('div'); box.className = 'login-overlay';
    box.innerHTML = `<form class="login-card" role="dialog" aria-modal="true" aria-labelledby="loginTitle" novalidate>
      <button class="login-x" type="button" aria-label="Close">×</button>
      <p class="login-kicker">✥ MANTRIYON KI CHHATRI</p>
      <h2 id="loginTitle">${T('Admin sign in', 'एडमिन साइन इन')}</h2>
      <label>${T('Username', 'यूज़रनेम')}<input name="user" type="text" required autocomplete="username" autocapitalize="none" spellcheck="false"></label>
      <label>${T('Password', 'पासवर्ड')}<input name="password" type="password" required autocomplete="current-password"></label>
      <label class="login-show"><input type="checkbox" name="show"> ${T('Show password', 'पासवर्ड दिखाएँ')}</label>
      <p class="login-msg" role="alert"></p>
      <button class="login-go" type="submit">${T('Sign in', 'साइन इन')}</button>
      <small>${T('Forgot your password? Ask a site owner to reset it.', 'पासवर्ड भूल गए? साइट के स्वामी से रीसेट करवाएँ।')}</small></form>`;
    const form = box.firstElementChild, msg = form.querySelector('.login-msg');
    box.addEventListener('mousedown', (e) => { if (e.target === box) close(); });       // click on the blur → back to the home page
    box.addEventListener('touchstart', (e) => { if (e.target === box) close(); }, { passive: true });
    form.querySelector('.login-x').onclick = close;
    form.show.onchange = () => { form.password.type = form.show.checked ? 'text' : 'password'; };
    form.onsubmit = async (e) => {
      e.preventDefault(); msg.textContent = '';
      if (!form.user.value || !form.password.value) { msg.textContent = T('Enter your username and password.', 'यूज़रनेम और पासवर्ड दर्ज करें।'); return; }
      const go = form.querySelector('.login-go'); go.disabled = true; go.textContent = '…';
      try {
        const db = await connect();
        const { data, error } = await db.auth.signInWithPassword({ email: toEmail(form.user.value), password: form.password.value });
        if (error) msg.textContent = /invalid login/i.test(error.message) ? T('Wrong username or password.', 'यूज़रनेम या पासवर्ड गलत है।') : error.message;
        else if (await isAdmin(db, data.user.id)) { location.href = 'dashboard.html'; return; }
        else { await db.auth.signOut(); msg.textContent = T('This account is not on the admin list.', 'यह खाता एडमिन सूची में नहीं है।'); }
      } catch (err) { msg.textContent = T('Could not connect. Check supabase-config.js and your internet.', 'कनेक्ट नहीं हो सका। supabase-config.js और इंटरनेट जाँचें।'); }
      go.disabled = false; go.textContent = T('Sign in', 'साइन इन');
    };
    window.scrollTo(0, 0);   // show the hero (home screen) blurred behind the card
    document.body.append(box); document.documentElement.classList.add('login-open');
    requestAnimationFrame(() => box && box.classList.add('on')); form.user.focus();
  }
  document.addEventListener('keydown', (e) => { if (e.key === 'Escape' && box) close(); });
  // capture phase: beats the page-transition handler in pages.js
  document.addEventListener('click', (e) => {
    const a = e.target.closest('.admin-link'); if (!a) return;
    e.preventDefault();
    if (isHome) { e.stopImmediatePropagation(); open(); } else location.href = 'index.html?login=1';
  }, true);
  if (isHome && /[?&]login=/.test(location.search)) open();
})();
