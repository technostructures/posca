import { defineConfig } from 'vite'

import path from 'path'
import { createSvgIconsPlugin } from 'vite-plugin-svg-icons-next'

import melangePlugin from 'vite-plugin-melange'

import { VitePWA } from 'vite-plugin-pwa'

import tailwindcss from '@tailwindcss/vite'

const host = process.env.TAURI_DEV_HOST;

let target;

if (process.env.TAURI_ENV_PLATFORM == 'windows')
  target = 'chrome105';
else if (process.env.TAURI_ENV_PLATFORM)
  target = 'safari13';
else
  target = 'baseline-widely-available';

export default defineConfig({
  base: "",
  build: {
    rollupOptions: {
      output: {
        manualChunks(id) {
          if (id.includes('node_modules')) {
            return id
              .toString()
              .split('node_modules/')[1]
              .split('/')[0]
              .toString()
          }
        },
      },
    },
    target: target
  },
  server: {
    port: 5173,
    strictPort: true,
    host: host || false,
    hmr: host
      ? {
        protocol: 'ws',
        host,
        port: 1421,
      }
      : undefined,
    watch: {
      ignored: ['**/src-tauri/**'],
    },
  },
  envPrefix: ['VITE_', 'TAURI_ENV_'],
  plugins: [
    melangePlugin({
      emitDir: "src",
      buildCommand: "make build",
      watchCommand: "make watch",
    }),
    tailwindcss(),
    createSvgIconsPlugin({
      // Specify the icon folder to be cached
      iconDirs: [path.resolve(process.cwd(), 'node_modules/bytesize-icons/dist/icons'), path.resolve(process.cwd(), 'icons')],
      // Specify symbolId format
      symbolId: 'icon-[name]',
    }),
    VitePWA({
      includeAssets: ['favicon.ico', 'apple-touch-icon.png', 'mask-icon.svg'],
      strategies: 'injectManifest',
      srcDir: 'src',
      filename: 'sw.ts',
      injectManifest: {
        maximumFileSizeToCacheInBytes: 15000000
      },
      devOptions: {
        enabled: true,
        navigateFallback: 'index.html',
        type: 'module'
      },
      manifest: {
        name: 'Posca',
        short_name: 'Posca',
        description: 'A Matrix-based social network',
        theme_color: '#122149',
        background_color: '#122149',
        icons: [
          {
            src: 'pwa-64x64.png',
            sizes: '64x64',
            type: 'image/png'
          },
          {
            src: 'pwa-192x192.png',
            sizes: '192x192',
            type: 'image/png'
          },
          {
            src: 'pwa-512x512.png',
            sizes: '512x512',
            type: 'image/png'
          },
          {
            src: 'maskable-icon-512x512.png',
            sizes: '512x512',
            type: 'image/png',
            purpose: 'maskable'
          }
        ]
      }
    })
  ],
  worker: {
    plugins: () => [
      melangePlugin({
        emitDir: "src",
        buildCommand: "make build",
        watchCommand: "make watch",
      })
    ]
  },
})
