# Biocentral Tour

A reveal.js based presentation showcasing some of biocentral's capabilities.

## Run Locally

From this directory:

```bash
npm start
```

## Build

The `dist/` folder is a self-contained deployment bundle, generated automatically from the monorepo context:

```bash
npm run build
```

The build script (`build.js`) will:

1. Transform `index.html` paths for the dist layout
2. Copy the logo from `_global/design/biocentral_logo.png` to `dist/img/`
3. Download reveal.js if not already present in `dist/reveal.js/`

## Deploy

Upload the contents of `dist/` to any static web server (nginx, GitHub Pages, Netlify, etc.).
