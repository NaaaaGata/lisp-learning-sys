import { defineConfig } from 'vite';
import { copyFileSync } from 'node:fs';
export default defineConfig({server:{headers:{'Cross-Origin-Opener-Policy':'same-origin','Cross-Origin-Embedder-Policy':'require-corp'}},preview:{headers:{'Cross-Origin-Opener-Policy':'same-origin','Cross-Origin-Embedder-Policy':'require-corp'}},build:{copyPublicDir:false},plugins:[{name:'copy-headers',apply:'build',closeBundle(){copyFileSync('public/_headers','dist/_headers')}}],assetsInclude:['**/*.wasm']});
