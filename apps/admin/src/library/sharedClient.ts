import { loadLibrary, saveLibrary, readLibraryRecovery, validateLibrary } from './library';
import type { Library } from './library';
import { withStore } from '../editorial';

export const sharedEnabled=import.meta.env.DEV;
let connected=false;
async function request(path:string,body?:unknown):Promise<Library|null>{
  let response:Response;
  try{response=await fetch(`/__workshop/${path}`,{method:body?'POST':'GET',cache:'no-store',headers:body?{'Content-Type':'application/json','X-Workshop-Client':'admin-v1'}:undefined,body:body?JSON.stringify(body):undefined,signal:AbortSignal.timeout(15000)});}
  catch{throw new Error('Ortak kayda ulaşılamıyor. Panel sunucusunu açık tut; değişiklik kaydedilmedi.');}
  const data=await response.json().catch(()=>{throw new Error('Ortak kayıt servisi açılamadı. Panel sunucusunu yeniden başlat.');});
  if(!response.ok)throw new Error(data.error??'Kayıt başarısız.');
  return data.library===null?null:validateLibrary(data.library);
}
export async function openSharedLibrary():Promise<Library>{
  if(!sharedEnabled)return loadLibrary();
  const marker=await withStore('readonly',s=>s.get('shared-connected-v1'));
  let library:Library|null;
  if(marker){library=await request('library');}
  else{
    const local=await loadLibrary();
    // The server snapshots this exact browser library before comparing or merging it.
    library=await request('connect',{library:local});
    await withStore('readwrite',s=>s.put({connectedAt:new Date().toISOString()},'shared-connected-v1'));
  }
  if(!library)throw new Error('Ortak kütüphane eksik.');
  connected=true;return library;
}
export async function refreshSharedLibrary():Promise<Library|null>{return sharedEnabled&&connected?request('library'):null;}
export async function saveSharedLibrary(next:Library,expectedRevision:number,preserve=false):Promise<Library>{
  if(!sharedEnabled)return saveLibrary(next,expectedRevision,preserve);
  if(!connected)throw new Error('Ortak kayıt bağlantısı henüz kurulmadı.');
  const saved=await request('save',{library:next,expectedRevision,preserve});
  if(!saved)throw new Error('Kayıt sonucu eksik.');
  return saved;
}
export async function sharedRecovery():Promise<Library|null>{return sharedEnabled?request('recovery'):readLibraryRecovery();}
export { loadLibrary as readOriginalBrowserLibrary };
