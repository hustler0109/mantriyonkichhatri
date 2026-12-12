/* Close the mobile menu / More dropdown after a link is chosen. Photo viewing is in lightbox.js. */
(() => { const nav = document.getElementById('nav'); if (!nav) return;
  nav.querySelectorAll('a').forEach((l) => l.addEventListener('click', () => { nav.classList.remove('open'); const m = nav.querySelector('.nav-more'); if (m) m.open = false; const b = document.getElementById('mobileMenu'); if (b) b.textContent = '☰'; })); })();
