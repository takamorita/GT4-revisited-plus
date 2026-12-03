# The browser page

The files the page is made of. `index.html`, `start.js`, `data-browser.js`, `disc-bridge.js`, `disc-worker.js` and
`coi-sw.js` go in one folder with `gt4r.js` and `gt4r.wasm` of the build.

The game's threads use `SharedArrayBuffer`, which a browser gives only to a page served with two headers:

```
Cross-Origin-Opener-Policy: same-origin
Cross-Origin-Embedder-Policy: require-corp
```

Where a server cannot send them (GitHub Pages), `coi-sw.js`, a service worker, adds them and the page reloads once.

Two small servers send them, for this computer only:

- `serve.zig`: the programs in the release package (built with Zig 0.15, e.g.
  `zig build-exe serve.zig -O ReleaseSmall -fstrip -target x86_64-windows`).
- `serve.mjs`: with Node.js, `node serve.mjs <folder> [port]`.

Building the game for browsers: Emscripten, `emcmake cmake -S . -B build-web -DCMAKE_BUILD_TYPE=Release`, then
`cmake --build build-web --target gt4r`.
