const response=await fetch('https://www.ihale.gov.tr/Mevzuat.aspx?AnaSayfa=true&keyword=4734');
const html=await response.text();
for(const m of html.matchAll(/href=["']([^"']+)["']/gi)){
 if(/dosyalar\.kik|DokumanDownload|473[45]/i.test(m[1]))console.log(m[1]);
}
for(const url of ['https://www.ihale.gov.tr/DokumanDownload.aspx?DokumanID=1055','https://www.ombudsman.gov.tr/BizeHangiKonulardaBasvurabilirsiniz']){
 const r=await fetch(url);console.log(JSON.stringify({url,status:r.status,finalUrl:r.url,type:r.headers.get('content-type')}));
 if(r.headers.get('content-type')?.includes('text/html'))console.log((await r.text()).replace(/<script\b[^>]*>[\s\S]*?<\/script>/gi,'').replace(/<[^>]+>/g,' ').replace(/\s+/g,' ').slice(-22000));
}
