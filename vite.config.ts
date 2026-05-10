import { defineConfig } from 'vite'
import path from 'path'
// Assuming ripple provides a vite plugin for handling .tsrx files
import ripple from 'vite-plugin-ripple'

export default defineConfig({
  plugins: [
    ripple(),
  ],
  build: {
    lib: {
      entry: path.resolve(__dirname, 'src/index.tsrx'),
      name: 'InertiaRipple',
      fileName: (format) => `inertia-ripple.${format === 'es' ? 'js' : format + '.cjs'}`,
      formats: ['es', 'umd'],
    },
    rollupOptions: {
      // Ensure to externalize dependencies that shouldn't be bundled
      // into your library
      external: ['ripple', '@inertiajs/core'],
      output: {
        // Provide global variables to use in the UMD build
        // for externalized deps
        globals: {
          ripple: 'Ripple',
          '@inertiajs/core': 'Inertia',
        },
      },
    },
  },
  test: {
    environment: 'happy-dom',
    globals: true,
  },
})
