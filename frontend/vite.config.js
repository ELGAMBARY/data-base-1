import {defineConfig} from 'vite';
import {fileURLToPath} from 'node:url';
import react from '@vitejs/plugin-react';
import tailwindcss from '@tailwindcss/vite';
export default defineConfig({
  plugins:[react(),tailwindcss()],
  server:{host:'127.0.0.1',port:5173,strictPort:true,fs:{allow:[fileURLToPath(new URL('..',import.meta.url))]},proxy:{'/api':'http://127.0.0.1:'+(process.env.API_PORT||5000)}}
});
