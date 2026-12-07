const { chromium } = require('playwright');
(async()=>{const b=await chromium.launch();const p=await b.newPage({viewport:{width:1080,height:1920}});
await p.goto('http://localhost:8766/overlays.html');await p.waitForFunction(()=>window.ok);await p.evaluate(()=>document.fonts.ready);
for(const id of ['big','line','corner','end']){await p.evaluate(i=>{document.querySelectorAll('.f').forEach(e=>e.style.display='none');document.getElementById(i).style.display='block'},id);
await p.screenshot({path:id+'.png',omitBackground:true});}
await b.close();})();
