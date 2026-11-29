import {MemoryFs} from 'unkernel';
import init from './emacs-profile/init.el?raw';
const files=import.meta.glob('./emacs-profile/{elpa,obsidian}/**/*.{el,rkt}',{eager:true,query:'?raw',import:'default'});
export function createEmacsProfile(){const home=new MemoryFs();const obsidian=new MemoryFs();home.writeFile('/init.el',init);for(const [name,contents] of Object.entries(files)){const rel=name.replace('./emacs-profile/','');const fs=rel.startsWith('elpa/')?home:obsidian;const path='/'+(rel.startsWith('elpa/')?rel:rel.slice('obsidian/'.length));fs.mkdirp(path.slice(0,path.lastIndexOf('/'))||'/');fs.writeFile(path,contents)}return {home,obsidian}}
