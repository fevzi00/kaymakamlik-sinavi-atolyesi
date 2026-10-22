import react from '@vitejs/plugin-react'
import { defineConfig } from 'vite'
// @ts-expect-error Local Node middleware is also exercised directly by node:test.
import { sharedLibraryPlugin } from './server/sharedLibraryPlugin.mjs'

// https://vite.dev/config/
export default defineConfig({
  plugins: [react(), sharedLibraryPlugin()],
  server: { host: '127.0.0.1', port: 5173, strictPort: true },
})
