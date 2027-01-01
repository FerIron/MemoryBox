// Added to a built copy of the app by the GitHub test build only. Never part of the app itself.
setTimeout(async () => {
  const A = window.boothApp, out = {}, day = '2026-01-01_00-00-0', event = 'Amelia & James, 12 June / 2027';
  const tryIt = async (name, work) => { try { out[name] = await work(); } catch (e) { out[name] = 'ERROR ' + (e && (e.message || e.name) || e); } };
  const names = l => l.items.map(i => i.name.slice(20) + ':' + i.size + ':' + i.sent).sort();
  await tryIt('page', () => ({ secure: isSecureContext, camera: !!(navigator.mediaDevices && navigator.mediaDevices.getUserMedia), mp4: window.MediaRecorder ? MediaRecorder.isTypeSupported('video/mp4') : 'no recorder', db: !!window.indexedDB }));
  await tryIt('mic', () => Promise.race([navigator.mediaDevices.getUserMedia({ audio: true }).then(s => { s.getTracks().forEach(t => t.stop()); return 'ok'; }), new Promise(r => setTimeout(r, 6000, 'no answer'))]));
  const c = document.createElement('canvas'); c.width = 1181; c.height = 1748; c.getContext('2d').fillRect(50, 50, 500, 500);
  const pic = await new Promise(r => c.toBlob(r, 'image/jpeg', .9));
  const big = new Uint8Array(4000001); for (let i = 0; i < big.length; i++) big[i] = (i * 31 + (i >> 9)) & 255;
  await tryIt('savePicture', () => A.save(pic, day + '1_photo_aaaa.jpg', event, false, true));
  await tryIt('saveBig', () => A.save(new Blob([big]), day + '2_voice_bbbb.m4a', event, false, true));
  await tryIt('badName', () => A.save(pic, '../evil.jpg', event, false, true));
  await tryIt('before', async () => names(await A.list()));
  await tryIt('send', () => A.send([day + '1_photo_aaaa.jpg'], true));
  await tryIt('sendAgain', () => A.send([day + '1_photo_aaaa.jpg'], true));
  await tryIt('sendMissing', () => A.send([day + '9_photo_none.jpg'], true));
  await tryIt('after', async () => { const l = await A.list(); return { items: names(l), free: l.free > 1e6, photos: l.photos, printer: l.printer }; });
  localStorage.setItem('photoMirror.settings.v2', localStorage.getItem('photoMirror.settings.v2') || '{"idleC1":"Kept"}');
  await new Promise(r => setTimeout(r, 1500));
  await A.save(new Blob([JSON.stringify(out)]), day + '9_report_zzzz.json', 'Report', true, false);
}, 4000);
