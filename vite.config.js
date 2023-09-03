import { defineConfig } from 'vite'

// import nodePolyfills from "rollup-plugin-polyfill-node";
import { nodePolyfills } from 'vite-plugin-node-polyfills';

import path from 'path'
import { createSvgIconsPlugin } from 'vite-plugin-svg-icons-next'

import pluginRewriteAll from 'vite-plugin-rewrite-all';

import melangePlugin from 'vite-plugin-melange'

export default defineConfig({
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
  },
  plugins: [
    melangePlugin({
      emitDir: "src",
      buildCommand: "make build",
      watchCommand: "make watch",
    }),
    nodePolyfills({
      include: ['buffer', 'process'],
      globals: {
        Buffer: true,
        global: true,
        process: true,
      },
      protocolImports: false,
    }),
    createSvgIconsPlugin({
      // Specify the icon folder to be cached
      iconDirs: [path.resolve(process.cwd(), 'node_modules/bytesize-icons/dist/icons'), path.resolve(process.cwd(), 'icons')],
      // Specify symbolId format
      symbolId: 'icon-[name]',
    }),
    pluginRewriteAll(),
  ],
  server: {
    host: '0.0.0.0',
    watch: {
      awaitWriteFinish: {
        stabilityThreshold: 500,
        pollInterval: 20
      }
    }
  },
})
