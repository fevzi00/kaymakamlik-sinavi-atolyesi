import {mkdir,readFile,writeFile,rename} from 'node:fs/promises';
import {join} from 'node:path';
import {createHash,randomUUID} from 'node:crypto';

export function createSharedStore(directory, validate, merge, same) {
  let queue=Promise.resolve();
  const file=join(directory,'library.json');
  async function read(){return validate(JSON.parse(await readFile(file,'utf8')));}
  async function snapshot(value,kind) {
    const text=JSON.stringify(value);
    const hash=createHash('sha256').update(text).digest('hex');
    await mkdir(join(directory,'backups'),{recursive:true});
    await writeFile(join(directory,'backups',`${kind}-${hash}.json`),text,{flag:'wx'}).catch(e=>{if(e.code!=='EEXIST')throw e;});
  }
  async function replace(old,next) {
    await snapshot(old,'previous');
    const tmp=join(directory,`library-${randomUUID()}.tmp`);
    await writeFile(tmp,JSON.stringify(next));
    await rename(tmp,file);
    return next;
  }
  function serialize(fn){const task=queue.then(fn);queue=task.catch(()=>{});return task;}
  return {
    read,
    recovery:async()=>validate(JSON.parse(await readFile(join(directory,'before-restore.json'),'utf8'))),
    connect:incoming=>serialize(async()=>{
      incoming=validate(incoming);await snapshot(incoming,'browser');
      const current=await read();
      const baseline=validate(JSON.parse(await readFile(join(directory,'baseline.json'),'utf8')));
      const next=merge(current,incoming,baseline);
      if(same(next,current))return current;
      next.revision=current.revision+1;
      return replace(current,next);
    }),
    save:(incoming,expected,preserve)=>serialize(async()=>{
      const next=validate(incoming);const current=await read();
      if(current.revision!==expected){const e=new Error('Diğer panelde kayıt değişti. Notun korunuyor; güncel kayıtları açıp yeniden dene.');e.status=409;throw e;}
      next.revision=current.revision+1;
      if(preserve){
        await snapshot(current,'before-restore');
        const recoveryTmp=join(directory,`restore-${randomUUID()}.tmp`);
        await writeFile(recoveryTmp,JSON.stringify(current));await rename(recoveryTmp,join(directory,'before-restore.json'));
        if(current.mobilePublication)next.mobilePublication=structuredClone(current.mobilePublication);
      }
      return replace(current,next);
    }),
  };
}
