// Opens the web client in a browser, signs in, visits the home page and every settings page, and
// writes what it asked the server for (calls.json) and what it complained about (errors.txt).
// Usage: node tools/web/walk.js [ADDRESS] [FOLDER]. Needs a user admin / Passw0rd! on that server.
const {chromium}=require('playwright'); const fs=require('fs');
const base=process.argv[2]||'http://127.0.0.1:5024'; const out=process.argv[3]||'.';
const tabs=['account','preferences','custom-key-binds','reading-profiles','customize','clients','kobo','theme','font','devices','remap-rules','admin-activity','admin-device','admin-statistics','admin-general','admin-public-metadata','admin-oidc','admin-email','admin-media','admin-users','admin-libraries','admin-tasks','admin-system','admin-media-issues','admin-email-history','admin-kavitaplus','cbl-import'];
(async()=>{
  const b=await chromium.launch(); const c=await b.newContext(); const p=await c.newPage(); p.setDefaultTimeout(8000);
  let where='first page'; const seen={}; const errors=[];
  p.on('response',async r=>{const u=new URL(r.url()); if(u.origin!==base)return; const k=u.pathname.startsWith('/api')||u.pathname.startsWith('/hubs')?`${r.request().method()} ${u.pathname}`:`GET static .${u.pathname.split('.').pop().slice(0,12)}`; (seen[k]??={where:new Set(),status:new Set()}); seen[k].where.add(where); seen[k].status.add(r.status());});
  p.on('request',r=>{const u=new URL(r.url()); if(u.origin!==base&&!u.protocol.startsWith('data')&&!u.protocol.startsWith('blob'))errors.push(`${where}: outside ${u.origin}`);});
  p.on('websocket',w=>{const k='WS '+new URL(w.url()).pathname;(seen[k]??={where:new Set(),status:new Set()}).where.add(where);});
  p.on('console',m=>{if(m.type()==='error')errors.push(`${where}: ${m.text().slice(0,160)}`)});
  const settle=async()=>{await p.waitForLoadState('networkidle',{timeout:6000}).catch(()=>{}); await p.waitForTimeout(500)};
  await p.goto(base+'/'); await settle(); console.log('start at',p.url());
  await p.screenshot({path:out+'/1.png'});
  await p.screenshot({path:out+'/2.png'});
  if(p.url().includes('login')){where='login'; await p.locator('input').first().fill('admin'); await p.locator('input[type=password]').fill('Passw0rd!'); console.log(await p.locator('button').evaluateAll(a=>a.map(x=>x.type+':'+x.innerText.trim()))); await p.getByRole('button',{name:/sign in/i}).first().click(); await p.waitForURL(u=>!u.toString().includes('login'),{timeout:8000}).catch(()=>{}); await settle(); console.log('after login',p.url());}
  where='home'; await p.goto(base+'/home'); await settle(); await p.screenshot({path:out+'/home.png'}); console.log('home',p.url());
  const watch=(q,at)=>{q.on('response',r=>{const u=new URL(r.url()); if(u.origin!==base||!(u.pathname.startsWith('/api')||u.pathname.startsWith('/hubs')))return; const k=`${r.request().method()} ${u.pathname}`;(seen[k]??={where:new Set(),status:new Set()}).where.add(at());seen[k].status.add(r.status());}); q.on('console',m=>{if(m.type()==='error')errors.push(`${at()}: ${m.text().slice(0,160)}`)});};
  const left=[...tabs]; await Promise.all([1,2,3].map(async()=>{const q=await c.newPage(); let at='';watch(q,()=>at); while(left.length){at=left.shift(); await q.goto(`${base}/settings#${at}`); await q.waitForLoadState('networkidle',{timeout:5000}).catch(()=>{}); await q.waitForTimeout(400); if(['account','admin-general','theme'].includes(at)) await q.screenshot({path:`${out}/s-${at}.png`}); await q.goto('about:blank');}}));
  fs.writeFileSync(out+'/calls.json',JSON.stringify(Object.fromEntries(Object.entries(seen).map(([k,v])=>[k,{status:[...v.status],where:[...v.where]}])),null,1));
  fs.writeFileSync(out+'/errors.txt',[...new Set(errors)].join('\n')); await b.close();
})().catch(e=>{console.error(e);process.exit(1)});
