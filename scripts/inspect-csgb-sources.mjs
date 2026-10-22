const r=await fetch('https://www.csgb.gov.tr/cgm/mevzuat/',{signal:AbortSignal.timeout(15000)});
if(!r.ok)throw new Error(`HTTP ${r.status}`);
const html=await r.text();
for(const m of html.matchAll(/href=["']([^"']+\.pdf[^"']*)["']/gi))console.log(new URL(m[1],r.url).href);
