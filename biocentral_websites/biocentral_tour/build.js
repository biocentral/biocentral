#!/usr/bin/env node
/**
 * Build script for biocentral_tour.
 *
 * Generates a self-contained dist/ folder from the monorepo context:
 *   - Transforms index.html paths for the dist layout
 *   - Copies the global logo to dist/img/
 *   - Ensures reveal.js is present in dist/reveal.js/
 */

const fs = require('fs');
const path = require('path');
const { execSync } = require('child_process');

const TOUR_DIR = __dirname;
const REPO_ROOT = path.resolve(TOUR_DIR, '../..');
const GLOBAL_DESIGN_DIR = path.join(REPO_ROOT, '_global', 'design');
const DIST_DIR = path.join(TOUR_DIR, 'dist');
const REVEAL_DIR = path.join(DIST_DIR, 'reveal.js');
const REVEAL_VERSION = '5.1.0';

function log(msg) {
    console.log(`[build] ${msg}`);
}

function ensureDir(dir) {
    if (!fs.existsSync(dir)) {
        fs.mkdirSync(dir, { recursive: true });
        log(`Created directory: ${dir}`);
    }
}

function transformIndexHtml() {
    const srcPath = path.join(TOUR_DIR, 'index.html');
    const destPath = path.join(DIST_DIR, 'index.html');

    let html = fs.readFileSync(srcPath, 'utf-8');

    // Path transformations for the dist layout:
    //   dist/reveal.js/...          -> reveal.js/...
    //   ../../_global/design/...    -> img/biocentral_logo.png
    html = html.replace(/dist\/reveal\.js\//g, 'reveal.js/');
    html = html.replace(/\.\.\/\.\.\/_global\/design\/biocentral_logo\.png/g, 'img/biocentral_logo.png');

    fs.writeFileSync(destPath, html);
    log(`Generated dist/index.html`);
}

function ensureLogo() {
    const srcLogo = path.join(GLOBAL_DESIGN_DIR, 'biocentral_logo.png');
    const destDir = path.join(DIST_DIR, 'img');
    const destLogo = path.join(destDir, 'biocentral_logo.png');

    if (!fs.existsSync(srcLogo)) {
        throw new Error(`Global logo not found: ${srcLogo}`);
    }

    ensureDir(destDir);
    fs.copyFileSync(srcLogo, destLogo);
    log(`Copied logo to dist/img/biocentral_logo.png`);
}

function ensureRevealJs() {
    const revealDist = path.join(REVEAL_DIR, 'dist', 'reveal.js');

    if (fs.existsSync(revealDist)) {
        log(`reveal.js already present in dist/`);
        return;
    }

    log(`Downloading reveal.js v${REVEAL_VERSION}...`);
    ensureDir(REVEAL_DIR);

    try {
        // Download reveal.js tarball from npm and extract
        const tmpDir = path.join(TOUR_DIR, '.tmp_reveal');
        ensureDir(tmpDir);

        execSync(`npm pack reveal.js@${REVEAL_VERSION} --pack-destination ${tmpDir}`, {
            stdio: 'inherit',
            cwd: TOUR_DIR,
        });

        const tarball = fs.readdirSync(tmpDir).find(f => f.endsWith('.tgz'));
        if (!tarball) throw new Error('npm pack did not produce a tarball');

        execSync(`tar -xzf ${path.join(tmpDir, tarball)} -C ${tmpDir}`, { stdio: 'inherit' });

        // Copy package/dist and package/plugin to dist/reveal.js/
        const pkgDir = path.join(tmpDir, 'package');
        fs.cpSync(path.join(pkgDir, 'dist'), path.join(REVEAL_DIR, 'dist'), { recursive: true });
        fs.cpSync(path.join(pkgDir, 'plugin'), path.join(REVEAL_DIR, 'plugin'), { recursive: true });

        // Cleanup
        fs.rmSync(tmpDir, { recursive: true, force: true });
        log(`reveal.js v${REVEAL_VERSION} installed to dist/reveal.js/`);
    } catch (err) {
        throw new Error(`Failed to download reveal.js: ${err.message}`);
    }
}

function main() {
    log('Building biocentral_tour dist/...');
    ensureDir(DIST_DIR);
    transformIndexHtml();
    ensureLogo();
    ensureRevealJs();
    log('Build complete.');
}

main();
