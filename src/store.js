// The host alone applies writes. Keys are logical paths, never OS paths.
export const validId = id => typeof id === 'string' && /^[a-zA-Z0-9_-]{1,32}$/.test(id) && id !== 'materials';
export function validPath(path){return typeof path==='string' && path.length<=512 && /^\/(?:[A-Za-z0-9_-]+)(?:\/[A-Za-z0-9_.-]+)+$/.test(path) && path.split('/').every(p=>p!=='.'&&p!=='..')}
export function validBytes(bytes){return Array.isArray(bytes)&&bytes.length<=1000000&&bytes.every(b=>Number.isInteger(b)&&b>=0&&b<=255)}
export function applyWrite(state,identity,request){
 if(!request||!validPath(request.path)||!validBytes(request.bytes)||!Number.isSafeInteger(request.base)||request.base<0)throw Error('invalid request');
 if(identity?.role!=='admin'&&(!validId(identity?.id)||request.path.split('/')[1]!==identity.id))throw Error('forbidden');
 const prev=state.files[request.path];if((prev?.version||0)!==request.base)throw Error('conflict');
 const version=state.nextVersion++;state.files[request.path]={version,bytes:request.bytes,deleted:false};return state.files[request.path];
}
export function removeFile(state,identity,path,base){if(!validPath(path)||!Number.isSafeInteger(base)||base<0)throw Error('invalid request');if(identity?.role!=='admin'&&(!validId(identity?.id)||path.split('/')[1]!==identity.id))throw Error('forbidden');const prev=state.files[path];if(!prev||prev.deleted||prev.version!==base)throw Error('conflict');state.trash.push({path,...prev,deletedAt:Date.now()});state.files[path]={version:state.nextVersion++,bytes:[],deleted:true};}
export function newState(){return {format:'classroom-v1',nextVersion:1,files:Object.create(null),trash:[]}}
