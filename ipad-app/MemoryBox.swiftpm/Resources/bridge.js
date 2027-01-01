// Runs before the booth page. The page uses window.boothApp when it is there, and works as a web page when it isn't.
(() => {
  const call = (act, more) => window.webkit.messageHandlers.booth.postMessage(Object.assign({ do: act }, more));
  const text = blob => new Promise((ok, no) => {
    const r = new FileReader();
    r.onload = () => ok(r.result.slice(r.result.indexOf(',') + 1));
    r.onerror = () => no(r.error);
    r.readAsDataURL(blob);
  });
  const PIECE = 1.5e6; // a long video goes across in pieces, so the iPad never holds it twice

  // the iPad may clear a page's own storage when it is short of space, so the settings are also kept in a file
  const KEYS = ['photoMirror.settings.v2', 'photoMirror.templates.v1'];
  try {
    const saved = JSON.parse(window.boothSettings || '{}');
    KEYS.forEach(k => { if (localStorage.getItem(k) === null && saved[k]) localStorage.setItem(k, saved[k]); });
  } catch (e) {}
  const put = Storage.prototype.setItem;
  let soon;
  Storage.prototype.setItem = function (k, v) {
    put.call(this, k, v);
    if (!KEYS.includes(k)) return;
    clearTimeout(soon);
    soon = setTimeout(() => {
      const all = {};
      KEYS.forEach(key => { all[key] = localStorage.getItem(key); });
      call('settings', { data: JSON.stringify(all) }).catch(() => {});
    }, 600);
  };

  window.boothApp = {
    async save(blob, name, event, sent, photos) {
      await call('begin', { name });
      for (let at = 0; at < blob.size; at += PIECE) await call('chunk', { name, data: await text(blob.slice(at, at + PIECE)) });
      await call('finish', { name, event, sent, photos, size: blob.size });
      return name;
    },
    send: (names, photos) => call('send', { names, photos }),
    list: () => call('list'),
    askPhotos: () => call('askPhotos'),
    openFiles: () => call('openFiles'),
    choosePrinter: () => call('choosePrinter'),
    print: picture => call('print', { data: picture.slice(picture.indexOf(',') + 1) })
  };
})();
