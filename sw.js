/* RRS + Undev service worker. Bump VERSION on every deploy.
   App files + the roadside data are network-first: fresh when there's signal,
   last good copy when there isn't. Map tiles are left alone. */
const VERSION = "rrsu-v2";
const DATA = "rrs-data";                       // roadside data lives in its own cache so a version bump doesn't throw it away
const SHELL = ["./","./index.html","./manifest.json","./icon-192.png","./icon-512.png",
  "https://unpkg.com/leaflet@1.9.4/dist/leaflet.css","https://unpkg.com/leaflet@1.9.4/dist/leaflet.js"];
const API_HOST = "data.casey.vic.gov.au";

self.addEventListener("install", e=>{ e.waitUntil(caches.open(VERSION).then(c=>c.addAll(SHELL)).then(()=>self.skipWaiting())); });
self.addEventListener("activate", e=>{ e.waitUntil(caches.keys().then(ks=>Promise.all(ks.filter(k=>k!==VERSION&&k!==DATA).map(k=>caches.delete(k)))).then(()=>self.clients.claim())); });

self.addEventListener("fetch", e=>{
  const u = new URL(e.request.url);
  if(e.request.method!=="GET") return;
  if(u.host===API_HOST){ e.respondWith(apiFetch(e.request)); return; }
  if(u.origin!==location.origin && u.host!=="unpkg.com") return;
  e.respondWith(fetch(e.request).then(r=>{ if(r.ok){ const c=r.clone(); caches.open(VERSION).then(ca=>ca.put(e.request,c)); } return r; })
    .catch(()=>caches.match(e.request).then(m=>m||caches.match("./index.html"))));
});

// live roadside data; remember the last good copy (stamped with when it was fetched) for no-signal days
async function apiFetch(req){
  const key = new Request(req.url);
  try{
    const r = await fetch(req);
    if(r.ok){
      const body = await r.clone().blob();
      const h = new Headers(r.headers); h.set("x-rrs-date", new Date().toISOString());
      (await caches.open(DATA)).put(key, new Response(body,{status:200,headers:h}));
    }
    return r;
  }catch(err){
    const m = await (await caches.open(DATA)).match(key);
    if(!m) throw err;
    const h = new Headers(m.headers); h.set("x-rrs-cache","1");
    return new Response(await m.blob(),{status:200,headers:h});
  }
}
