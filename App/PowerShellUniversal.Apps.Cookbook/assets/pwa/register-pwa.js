(() => {
    const manifest = document.querySelector('link[rel="manifest"]') || document.createElement('link');
    manifest.rel = 'manifest';
    manifest.href = '/cookbook-assets/manifest.webmanifest';
    document.head.appendChild(manifest);
})();