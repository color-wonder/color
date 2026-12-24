import { defineConfig } from 'vite'
import react from '@vitejs/plugin-react'
import tailwindcss from '@tailwindcss/vite'

const rawBase = process.env.VITE_BASE_PATH || './'
const normalizedBase = rawBase === './' ? './' : `/${rawBase.replace(/^\/+|\/+$/g, '')}/`

export default defineConfig({
  plugins: [react(), tailwindcss()],
  base: normalizedBase,
})
