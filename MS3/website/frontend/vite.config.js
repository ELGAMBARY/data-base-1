import { defineConfig } from 'vite';
import react from '@vitejs/plugin-react';
import tailwindcss from '@tailwindcss/vite';

export default defineConfig({
  plugins: [react(), tailwindcss()],
  server: {
    port: 5173,
    // Lets a temporary Cloudflare tunnel link (https://….trycloudflare.com) open the site.
    allowedHosts: ['.trycloudflare.com'],
    // Sends /api calls to the Express server, so the session cookie just works.
    proxy: { '/api': 'http://localhost:5050' },
  },
});
