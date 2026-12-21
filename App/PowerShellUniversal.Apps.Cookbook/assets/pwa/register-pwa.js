(() => {
    const manifest = document.querySelector('link[rel="manifest"]') || document.createElement('link');
    manifest.rel = 'manifest';
    manifest.href = '/cookbook-assets/manifest.webmanifest';
    document.head.appendChild(manifest);

    const icon = document.querySelector('link[rel="apple-touch-icon"]') || document.createElement('link');
    icon.rel = 'apple-touch-icon';
    icon.href = '/cookbook-assets/apple-touch-icon.png';
    document.head.appendChild(icon);
})();