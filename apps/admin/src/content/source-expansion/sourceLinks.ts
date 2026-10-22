const files:Record<string,string>={
 '518931777-Kaymakamlık-icin-Turkiye-ekonomisi.pdf':'turkey-economy',
 '1062935086-I-dare-Hukuku-2026.pdf':'administrative-2026',
 '1071146450-I-DARE-HUKUK-2026-ataberk-c-ıtlak.pdf':'administrative-citlak',
 'İNKILAP-TARİHİ-VE-ATATÜRK-İLKELERİ.pdf':'history',
 'İNSAN-HAKLARI.pdf':'human-rights', 'mih-secki.pdf':'mih-selection',
};
export function suppliedSourceLink(title:string,reference?:string,location?:string){
 // Mixed-source packages can cite a supplied PDF by its exact registered filename.
 // Sections without that reference must not open an unrelated PDF.
 const referencedFile=Object.keys(files).find(file=>(reference??'').includes(file));
 // Accept only a registered supplied file's exact known local path, not an arbitrary
 // basename or a PDF buried in an external URL. The server still resolves a fixed id.
 const path=(location??'').split(/\s[·|]\s|\n/u)[0].replace(/\\/gu,'/');
 const localFile=Object.keys(files).find(file=>path===`C:/Users/pc/Desktop/KAYMAKAMLIK/${file}`);
 const id=files[title]??(referencedFile?files[referencedFile]:undefined)??(localFile?files[localFile]:undefined);if(!id)return undefined;
 const page=/(?:^|[·;\s])PDF(?: fiziksel)? s\.(\d+)/u.exec(reference??'')?.[1];
 return `/__workshop/source-pdf/${id}${page?`#page=${page}`:''}`;
}
