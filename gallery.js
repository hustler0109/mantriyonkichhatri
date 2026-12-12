/* Gallery folders (event delegation so dashboard-made folders work too). */
(() => {
  const home = () => document.getElementById('galleryHome'), views = () => [...document.querySelectorAll('.folder-view')];
  document.addEventListener('click', (e) => {
    const o = e.target.closest('[data-open-folder]');
    if (o) { const v = document.getElementById(o.dataset.openFolder + 'Folder'), h = home(); if (!v || !h) return; h.hidden = true; views().forEach((x) => (x.hidden = true)); v.hidden = false; v.scrollIntoView({ behavior: 'smooth', block: 'start' }); return; }
    if (e.target.closest('[data-back-folders]')) { const h = home(); if (!h) return; views().forEach((x) => (x.hidden = true)); h.hidden = false; h.scrollIntoView({ behavior: 'smooth', block: 'start' }); }
  });
})();
