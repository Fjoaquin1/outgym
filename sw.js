// Outgym: modo sin conexion. La pagina se pide primero a internet (para recibir novedades) y, si no hay red, se usa la copia guardada.
const V='outgym-v1',PRE=['./','index.html','icon-180.png','icon-512.png','https://cdn.jsdelivr.net/npm/@supabase/supabase-js@2'];
self.addEventListener('install',e=>{e.waitUntil(caches.open(V).then(c=>Promise.all(PRE.map(u=>{const q=new Request(u,{mode:u.startsWith('http')?'no-cors':'same-origin'});return fetch(q).then(res=>c.put(q,res)).catch(()=>{})}))).then(()=>self.skipWaiting()))});
self.addEventListener('activate',e=>{e.waitUntil(caches.keys().then(k=>Promise.all(k.filter(x=>x!==V).map(x=>caches.delete(x)))).then(()=>self.clients.claim()))});
self.addEventListener('fetch',e=>{
  const r=e.request,u=new URL(r.url);
  if(r.method!=='GET')return;
  const mine=u.origin===location.origin,cdn=u.hostname==='cdn.jsdelivr.net';
  if(!mine&&!cdn)return; // Supabase, Anthropic, etc.: siempre a la red
  if(r.mode==='navigate'||(mine&&(u.pathname.endsWith('/')||u.pathname.endsWith('.html')))){
    e.respondWith(fetch(r).then(res=>{if(res.ok){const cp=res.clone();caches.open(V).then(c=>c.put('index.html',cp))}return res}).catch(()=>caches.match('index.html').then(m=>m||caches.match('./'))));
    return;
  }
  e.respondWith(caches.match(r).then(m=>{const net=fetch(r).then(res=>{if(res&&(res.ok||res.type==='opaque')){const cp=res.clone();caches.open(V).then(c=>c.put(r,cp))}return res}).catch(()=>m);return m||net}));
});
