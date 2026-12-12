/* Shared navbar. Every page has <div id="site-navbar"></div> followed by this script.
   The markup lives in navbar.html (edit it once, all pages update).
   Loaded synchronously so script.js (menu + language button) finds the nav already in the page. */
(function () {
  var slot = document.getElementById('site-navbar');
  if (!slot) return;

  var html = '';
  try {
    var xhr = new XMLHttpRequest();
    xhr.open('GET', 'navbar.html', false);
    xhr.send();
    if (xhr.status === 200 || (xhr.status === 0 && xhr.responseText)) html = xhr.responseText;
  } catch (e) { /* e.g. file:// — use the fallback below */ }

  if (!html) {
    html = '<header class="topbar"><a class="brand" href="index.html"><span class="brand-seal">✥</span><span class="brand-copy"><b>MANTRIYON KI CHHATRI</b></span></a>' +
      '<button aria-label="Toggle menu" class="mobile-menu" id="mobileMenu">☰</button><nav id="nav">' +
      '<a data-page="index" data-en="Home" data-hi="मुख पृष्ठ" href="index.html">Home</a>' +
      '<a data-page="heritage" data-en="Heritage" data-hi="विरासत" href="heritage.html">Heritage</a>' +
      '<a data-page="architecture" data-en="Architecture" data-hi="वास्तुकला" href="architecture.html">Architecture</a>' +
      '<a data-page="gallery" data-en="Gallery" data-hi="चित्र दीर्घा" href="gallery.html">Gallery</a>' +
      '<a data-page="visit" data-en="Visit" data-hi="दर्शन" href="visit.html">Visit</a>' +
      '<a data-page="press" data-en="In the Press" data-hi="प्रेस में" href="press.html">In the Press</a>' +
      '<button class="language" id="language" type="button">हिंदी</button></nav></header>';
  }

  var tpl = document.createElement('template');
  tpl.innerHTML = html.trim();
  var header = tpl.content.querySelector('header') || tpl.content.firstElementChild;
  slot.replaceWith(header);

  /* mark the current page */
  var page = document.body.getAttribute('data-page') || 'index';
  var current = header.querySelector('a[data-page="' + page + '"]');
  var more = header.querySelector('.nav-more');
  if (current) {
    current.classList.add('active');
    current.setAttribute('aria-current', 'page');
    if (more && more.contains(current)) more.classList.add('has-active');
  }

  /* More dropdown: close on outside click, Escape, choosing a link, or closing the mobile menu */
  if (more) {
    var summary = more.querySelector('summary');
    var sync = function () { summary.setAttribute('aria-expanded', more.open ? 'true' : 'false'); };
    more.addEventListener('toggle', sync); sync();
    document.addEventListener('click', function (e) { if (more.open && !more.contains(e.target)) more.open = false; });
    document.addEventListener('keydown', function (e) { if (e.key === 'Escape' && more.open) { more.open = false; summary.focus(); } });
    more.querySelectorAll('.nav-more-menu a').forEach(function (a) { a.addEventListener('click', function () { more.open = false; }); });
    var burger = header.querySelector('#mobileMenu');
    if (burger) burger.addEventListener('click', function () {
      more.open = false;
      setTimeout(function () { burger.setAttribute('aria-expanded', header.querySelector('#nav').classList.contains('open') ? 'true' : 'false'); }, 0);
    });
  }
})();
