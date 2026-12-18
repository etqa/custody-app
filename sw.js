const V='cm-11',A=['./','index.html','manifest.webmanifest','icon.svg','https://cdnjs.cloudflare.com/ajax/libs/sql.js/1.10.3/sql-wasm.js','lib/qrcode.js','lib/jsQR.js','https://fonts.googleapis.com/css2?family=Cairo:wght@400;500;600;700;800&display=swap','https://cdnjs.cloudflare.com/ajax/libs/sql.js/1.10.3/sql-wasm.wasm'];
self.addEventListener('install',e=>e.waitUntil(caches.open(V).then(c=>Promise.all(A.map(u=>c.add(u).catch(()=>0)))).then(()=>self.skipWaiting())));
self.addEventListener('activate',e=>e.waitUntil(caches.keys().then(k=>Promise.all(k.filter(x=>x!==V).map(x=>caches.delete(x)))).then(()=>clients.claim())));
self.addEventListener('fetch',e=>{const r=e.request;if(r.method!=='GET')return;const same=new URL(r.url).origin===location.origin;if(!same&&!/(cdnjs\.cloudflare\.com|fonts\.googleapis\.com|fonts\.gstatic\.com)$/.test(new URL(r.url).hostname))return;
const put=n=>{if(n.ok||n.type==='opaque'){const c=n.clone();caches.open(V).then(x=>x.put(r,c))}return n};
e.respondWith(same?fetch(r).then(put).catch(()=>caches.match(r)):caches.match(r).then(h=>h||fetch(r).then(put)))});
