(() => {
    const manifest = document.querySelector('link[rel="manifest"]') || document.createElement('link');
    manifest.rel = 'manifest';
    manifest.href = '/cookbook-assets/manifest.webmanifest';
    document.head.appendChild(manifest);

    for (const rel of ['icon', 'apple-touch-icon']) {
        const icon = document.querySelector(`link[rel="${rel}"]`) || document.createElement('link');
        icon.rel = rel;
        icon.href = rel === 'apple-touch-icon' ? '/apple-touch-icon.png' : '/cookbook-assets/icon-192.png';
        document.head.appendChild(icon);
    }
})();