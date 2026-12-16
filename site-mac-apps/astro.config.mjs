import { defineConfig } from 'astro/config';

// The site is served from https://runlumi.app/mac-apps/ by a Worker route that
// only claims /mac-apps paths, so the root site keeps its own Worker. Every
// generated URL, canonical and sitemap entry is built from this base.
export default defineConfig({
  site: 'https://runlumi.app',
  base: '/mac-apps',
  output: 'static',
  // Build into dist/mac-apps so the Worker's asset root mirrors the URL path.
  outDir: './dist/mac-apps',
  trailingSlash: 'always',
  build: {
    format: 'directory',
    inlineStylesheets: 'always',
  },
});
