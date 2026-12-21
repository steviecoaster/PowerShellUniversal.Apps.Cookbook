@{
    App = @'
@import url('https://fonts.googleapis.com/css2?family=DM+Sans:wght@400;500;600;700&family=DM+Serif+Display:ital@0;1&display=swap');

:root, html[data-theme="light"] {
    color-scheme: light;
    --cookbook-bg: #f4f6f2;
    --cookbook-surface: #ffffff;
    --cookbook-soft: #e8efeb;
    --cookbook-text: #1d302b;
    --cookbook-muted: #52665f;
    --cookbook-border: #cfdbd4;
    --cookbook-accent: #1d5b4b;
    --cookbook-accent-hover: #123f34;
    --cookbook-on-accent: #ffffff;
    --cookbook-highlight: #a84631;
    --cookbook-shadow: 0 8px 25px rgba(27, 49, 40, .07);
}
html[data-theme="dark"] {
    color-scheme: dark;
    --cookbook-bg: #181f1d;
    --cookbook-surface: #26312d;
    --cookbook-soft: #303e37;
    --cookbook-text: #edf4ee;
    --cookbook-muted: #b6c8bc;
    --cookbook-border: #4a5d51;
    --cookbook-accent: #a7d7bb;
    --cookbook-accent-hover: #c4ead2;
    --cookbook-on-accent: #152b21;
    --cookbook-highlight: #ffb39e;
    --cookbook-shadow: 0 8px 25px rgba(0, 0, 0, .2);
}
body, .ud-dashboard > div { background: var(--cookbook-bg) !important; }
.ud-navbar { background: var(--cookbook-surface) !important; color: var(--cookbook-text) !important; box-shadow: none !important; border-bottom: 1px solid var(--cookbook-border); }
.home-wrap, .page-wrap {
    box-sizing: border-box;
    max-width: 1440px;
    margin: 0 auto;
    padding: 36px 32px 64px;
    color: var(--cookbook-text);
    font-family: 'DM Sans', sans-serif;
}
.home-wrap *, .page-wrap * { box-sizing: border-box; letter-spacing: 0 !important; }
.home-wrap .MuiTypography-root, .page-wrap .MuiTypography-root, .home-wrap button, .page-wrap button, .home-wrap input, .page-wrap input { font-family: 'DM Sans', sans-serif; }
.home-wrap .MuiStack-root, .page-wrap .MuiStack-root { flex-wrap: wrap; row-gap: 8px; }
.home-wrap .MuiStack-root > .MuiFormControl-root, .page-wrap .MuiStack-root > .MuiFormControl-root { flex: 1 1 140px; width: auto; min-width: 0; }
.home-wrap .MuiStack-root > .MuiFormControl-root, .page-wrap .MuiStack-root > .MuiFormControl-root, .home-wrap .MuiStack-root > .MuiButton-root, .page-wrap .MuiStack-root > .MuiButton-root { align-self: flex-start; }
.home-wrap .MuiStack-root > .MuiButton-root, .page-wrap .MuiStack-root > .MuiButton-root { min-height: 40px; }
.home-wrap .MuiInputBase-root, .page-wrap .MuiInputBase-root { min-height: 40px; padding: 0 12px; border: 1px solid var(--cookbook-border); border-radius: 6px; background: var(--cookbook-surface); color: var(--cookbook-text); }
.home-wrap .MuiInputBase-root:before, .home-wrap .MuiInputBase-root:after, .page-wrap .MuiInputBase-root:before, .page-wrap .MuiInputBase-root:after { display: none; }
.home-wrap .MuiInputBase-root:focus-within, .page-wrap .MuiInputBase-root:focus-within { outline: 2px solid var(--cookbook-accent); outline-offset: 1px; }
.home-wrap .MuiInputBase-input, .page-wrap .MuiInputBase-input { padding: 8px 0; }
.home-wrap .MuiCardHeader-root, .page-wrap .MuiCardHeader-root { display: none; }
.home-wrap .card, .page-wrap .card {
    border: 0 !important;
    border-radius: 0 !important;
    background: transparent !important;
    box-shadow: none !important;
    color: var(--cookbook-text) !important;
}
.home-wrap .card > .MuiCollapse-root > .MuiCollapse-wrapper > .MuiCollapse-wrapperInner > .MuiCardContent-root,
.page-wrap .card > .MuiCollapse-root > .MuiCollapse-wrapper > .MuiCollapse-wrapperInner > .MuiCardContent-root { padding: 20px 0 !important; }
.home-wrap .home-intro { border-bottom: 1px solid var(--cookbook-border) !important; margin-bottom: 8px; }
.home-wrap .home-intro > .MuiCollapse-root > .MuiCollapse-wrapper > .MuiCollapse-wrapperInner > .MuiCardContent-root { padding: 10px 0 30px !important; }
.home-wrap .mini {
    border: 0 !important;
    border-bottom: 1px solid var(--cookbook-border) !important;
    border-radius: 0 !important;
    background: transparent !important;
    box-shadow: none !important;
    color: var(--cookbook-text) !important;
}
.home-wrap .mini .MuiCardContent-root { padding: 12px 0 !important; }
.title, .section-title { color: var(--cookbook-text) !important; font-weight: 700 !important; }
.home-intro .title, .recipe-title { font-family: 'DM Serif Display', Georgia, serif !important; font-weight: 400 !important; }
.home-intro .title { font-size: 46px; line-height: 1.08; }
.page-wrap .title { line-height: 1.15; }
.subtitle, .muted { color: var(--cookbook-muted) !important; }
.subtitle { margin-top: 5px !important; }
.section-label, .eyebrow { color: var(--cookbook-highlight) !important; font-size: 12px !important; font-weight: 700 !important; text-transform: uppercase; }
.section-title { font-size: 20px !important; }
.pill, .statpill {
    display: inline-flex;
    align-items: center;
    padding: 6px 10px;
    margin: 6px 6px 0 0;
    border: 1px solid var(--cookbook-border);
    border-radius: 4px;
    background: var(--cookbook-soft);
    color: var(--cookbook-text);
    font-size: 12px;
    font-weight: 700;
}
.statline { display: flex; flex-wrap: wrap; margin-top: 6px; }
.home-wrap .MuiButton-root, .page-wrap .MuiButton-root, .print-wrap .MuiButton-root { border-radius: 6px; font-weight: 700; text-transform: none; box-shadow: none; }
.home-wrap .btn-primary, .page-wrap .btn-primary, .page-wrap .fav-toggle-on {
    background: var(--cookbook-accent) !important;
    color: var(--cookbook-on-accent) !important;
}
.home-wrap .btn-primary:hover, .page-wrap .btn-primary:hover, .page-wrap .fav-toggle-on:hover { background: var(--cookbook-accent-hover) !important; }
.home-wrap .btn-ghost, .page-wrap .btn-ghost, .page-wrap .fav-toggle, .home-wrap .tag-button {
    background: transparent !important;
    border: 1px solid var(--cookbook-border) !important;
    color: var(--cookbook-text) !important;
}
.home-wrap .btn-ghost:hover, .page-wrap .btn-ghost:hover, .page-wrap .fav-toggle:hover, .home-wrap .tag-button:hover { background: var(--cookbook-soft) !important; }
.home-wrap .icon-btn { color: var(--cookbook-accent) !important; min-width: 38px; }
.link { color: var(--cookbook-text) !important; font-weight: 700; text-decoration: none; overflow-wrap: anywhere; }
.link:hover { color: var(--cookbook-accent) !important; text-decoration: underline; }
.page-wrap .MuiChip-root { border-radius: 6px; font-family: 'DM Sans', sans-serif; font-weight: 700; }
.page-wrap .MuiChip-outlined { border-color: var(--cookbook-border); background: transparent; color: var(--cookbook-text); }
.page-wrap .MuiChip-outlined:hover { background: var(--cookbook-soft); }
.page-wrap .MuiChip-colorPrimary { background: var(--cookbook-accent); color: var(--cookbook-on-accent); }
.mini-card, .hero {
    overflow: hidden;
    border: 1px solid var(--cookbook-border) !important;
    border-radius: 8px !important;
    background: var(--cookbook-surface) !important;
    box-shadow: var(--cookbook-shadow) !important;
    color: var(--cookbook-text) !important;
}
.mini-card .MuiCardContent-root { padding: 0 !important; }
.card-img, .recipe-image { display: block; width: 100%; object-fit: cover; }
.card-img { height: 190px; }
.recipe-image { height: 320px; }
.card-img-placeholder, .recipe-image-placeholder, .modal-image-placeholder {
    background: repeating-linear-gradient(135deg, var(--cookbook-soft), var(--cookbook-soft) 12px, var(--cookbook-surface) 12px, var(--cookbook-surface) 24px);
}
.card-img-placeholder { height: 190px; }
.recipe-image-placeholder { height: 130px; }
.recipe-card-content { padding: 18px; }
.recipe-summary { padding: 24px; }
.recipe-title { color: var(--cookbook-text) !important; line-height: 1.15 !important; overflow-wrap: anywhere; }
.recipe-description { color: var(--cookbook-muted) !important; margin-top: 8px !important; line-height: 1.5 !important; overflow-wrap: anywhere; }
.ingredients, .steps { padding-left: 22px; margin: 0; }
.ingredients li, .steps li { margin: 12px 0; line-height: 1.6; color: var(--cookbook-text); overflow-wrap: anywhere; }
.steps li::marker { color: var(--cookbook-highlight); font-weight: 700; }
.modal-image, .modal-image-placeholder { width: 100%; height: 150px; border: 1px solid var(--cookbook-border); border-radius: 6px; margin-bottom: 10px; object-fit: cover; }
.modal-title { font-weight: 700 !important; }
.MuiDialog-paper:has(#recipeForm) {
    width: min(1120px, calc(100% - 32px));
    max-width: 1120px;
    max-height: calc(100% - 32px);
    margin: 16px;
    border: 1px solid var(--cookbook-border);
    border-radius: 8px;
    background: var(--cookbook-surface);
    color: var(--cookbook-text);
    box-shadow: var(--cookbook-shadow);
    font-family: 'DM Sans', sans-serif;
}
.MuiDialog-paper:has(#recipeForm) .MuiDialogTitle-root { padding: 22px 28px 16px; border-bottom: 1px solid var(--cookbook-border); }
.MuiDialog-paper:has(#recipeForm) .MuiDialogContent-root { padding: 24px 28px; }
.MuiDialog-paper:has(#recipeForm) .MuiDialogActions-root { flex-shrink: 0; padding: 14px 28px; border-top: 1px solid var(--cookbook-border); background: var(--cookbook-surface); }
.MuiDialog-paper:has(#recipeForm) .modal-title { font-family: 'DM Serif Display', Georgia, serif; font-size: 28px; font-weight: 400 !important; color: var(--cookbook-text); }
.recipe-editor-heading { margin: 0 0 16px !important; color: var(--cookbook-text); font-family: 'DM Sans', sans-serif !important; font-size: 15px !important; font-weight: 700 !important; }
.recipe-editor-photo-note { margin: 0 0 18px !important; color: var(--cookbook-muted); font-family: 'DM Sans', sans-serif !important; font-size: 13px !important; }
.recipe-editor-media { display: flex; align-items: center; gap: 16px; margin-bottom: 20px; }
.recipe-editor-media .modal-image, .recipe-editor-media .modal-image-placeholder { flex: 0 0 120px; width: 120px; height: 80px; margin: 0; }
.recipe-editor-media-actions { display: flex; flex-wrap: wrap; align-items: center; gap: 8px; }
#recipeForm .MuiFormControl-root { width: 100%; margin: 0 0 16px; }
#recipeForm .MuiInputLabel-root { position: static; transform: none; max-width: none; margin: 0 0 6px; padding: 0; color: var(--cookbook-text); font-family: 'DM Sans', sans-serif; font-size: 13px; font-weight: 700; }
#recipeForm .MuiInputBase-root { box-sizing: border-box; min-height: 42px; margin: 0; padding: 0 12px; border: 1px solid var(--cookbook-border); border-radius: 6px; background: var(--cookbook-bg); color: var(--cookbook-text); font-family: 'DM Sans', sans-serif; }
#recipeForm .MuiInputBase-root:before, #recipeForm .MuiInputBase-root:after { display: none; }
#recipeForm .MuiInputBase-root:focus-within { outline: 2px solid var(--cookbook-accent); outline-offset: 1px; }
#recipeForm .MuiInputBase-input { box-sizing: border-box; padding: 10px 0; color: var(--cookbook-text); font-family: 'DM Sans', sans-serif; font-size: 14px; }
#recipeForm .MuiInputBase-multiline { padding: 0 12px; align-items: flex-start; }
#recipeForm .MuiInputBase-inputMultiline { line-height: 1.55; }
.MuiDialog-paper:has(#recipeForm) .MuiButton-root { border-radius: 6px; font-family: 'DM Sans', sans-serif; font-weight: 700; text-transform: none; box-shadow: none; }
.MuiDialog-paper:has(#recipeForm) .MuiDialogActions-root .MuiButton-root { min-height: 40px; white-space: nowrap; }
.MuiDialog-paper:has(#recipeForm) .MuiButton-outlined { border-color: var(--cookbook-border); color: var(--cookbook-text); }
.MuiDialog-paper:has(#recipeForm) .MuiButton-text { color: var(--cookbook-accent); }
.MuiDialog-paper:has(#recipeForm) .MuiButton-root.Mui-disabled { color: var(--cookbook-muted); opacity: .65; }
.MuiDialog-paper:has(#recipeForm) .MuiButton-contained { background: var(--cookbook-accent); color: var(--cookbook-on-accent); }
.MuiDialog-paper:has(#recipeForm) .MuiButton-contained:hover { background: var(--cookbook-accent-hover); }
.MuiDialog-paper:has(#recipeForm) .modal-delete { color: var(--cookbook-highlight); }
#recipeForm > .MuiGrid-container > .MuiGrid-container:last-child { display: none; }
.MuiDialog-paper:has(.import-dialog), .MuiDialog-paper:has(#recipeImportForm) {
    max-height: calc(100% - 32px);
    margin: 16px;
    border: 1px solid var(--cookbook-border);
    border-radius: 8px;
    background: var(--cookbook-surface);
    color: var(--cookbook-text);
    font-family: 'DM Sans', sans-serif;
}
.MuiDialog-paper:has(#recipeImportForm) { box-sizing: border-box; width: min(1120px, calc(100% - 32px)); max-width: 1120px; }
.MuiDialog-paper:has(#recipeImportForm) .MuiDialogContent-root { min-width: 0; overflow-x: hidden; }
.MuiDialog-paper:has(#recipeImportForm) .MuiDialogActions-root { flex-shrink: 0; background: var(--cookbook-surface); }
#recipeImportForm .MuiGrid-item { min-width: 0; }
.MuiDialog-paper:has(.import-dialog) .MuiDialogTitle-root, .MuiDialog-paper:has(#recipeImportForm) .MuiDialogTitle-root { padding: 22px 28px 16px; border-bottom: 1px solid var(--cookbook-border); }
.MuiDialog-paper:has(.import-dialog) .MuiDialogContent-root, .MuiDialog-paper:has(#recipeImportForm) .MuiDialogContent-root { padding: 24px 28px; }
.MuiDialog-paper:has(.import-dialog) .MuiDialogActions-root, .MuiDialog-paper:has(#recipeImportForm) .MuiDialogActions-root { padding: 14px 28px; border-top: 1px solid var(--cookbook-border); }
.MuiDialog-paper:has(.import-dialog) .modal-title, .MuiDialog-paper:has(#recipeImportForm) .modal-title { font-family: 'DM Serif Display', Georgia, serif; font-size: 28px; font-weight: 400 !important; color: var(--cookbook-text); }
.import-dialog .MuiFormControl-root, #recipeImportForm .MuiFormControl-root { width: 100%; margin: 0 0 16px; }
.import-dialog .MuiInputLabel-root, #recipeImportForm .MuiInputLabel-root { position: static; transform: none; max-width: none; margin: 0 0 6px; color: var(--cookbook-text); font-size: 13px; font-weight: 700; }
.import-dialog .MuiInputBase-root, #recipeImportForm .MuiInputBase-root { box-sizing: border-box; min-height: 42px; margin: 0; padding: 0 12px; border: 1px solid var(--cookbook-border); border-radius: 6px; background: var(--cookbook-bg); color: var(--cookbook-text); }
.import-dialog .MuiInputBase-root:before, .import-dialog .MuiInputBase-root:after, #recipeImportForm .MuiInputBase-root:before, #recipeImportForm .MuiInputBase-root:after { display: none; }
.import-dialog .MuiInputBase-root:focus-within, #recipeImportForm .MuiInputBase-root:focus-within { outline: 2px solid var(--cookbook-accent); outline-offset: 1px; }
.import-dialog .MuiInputBase-input, #recipeImportForm .MuiInputBase-input { box-sizing: border-box; padding: 10px 0; font-family: 'DM Sans', sans-serif; font-size: 14px; }
.import-dialog .MuiInputBase-multiline, #recipeImportForm .MuiInputBase-multiline { padding: 0 12px; align-items: flex-start; }
.import-sites { padding: 14px 16px; margin-bottom: 22px; border-left: 3px solid var(--cookbook-accent); background: var(--cookbook-soft); overflow-wrap: anywhere; }
.import-sites-title, .import-input-title { color: var(--cookbook-text); font-weight: 700 !important; margin-bottom: 6px !important; }
.import-site-list { display: flex; flex-wrap: wrap; gap: 6px; margin: 8px 0; }
.import-site-list .MuiChip-root { max-width: 100%; border-color: var(--cookbook-border); border-radius: 4px; background: var(--cookbook-surface); color: var(--cookbook-text); font-family: 'DM Sans', sans-serif; }
.import-sites-note { color: var(--cookbook-muted); margin-top: 8px !important; }
.MuiDialog-paper:has(.import-dialog) .MuiButton-root, .MuiDialog-paper:has(#recipeImportForm) .MuiButton-root { border-radius: 6px; font-family: 'DM Sans', sans-serif; font-weight: 700; text-transform: none; box-shadow: none; }
.MuiDialog-paper:has(.import-dialog) .MuiButton-contained, .MuiDialog-paper:has(#recipeImportForm) .MuiButton-contained { background: var(--cookbook-accent); color: var(--cookbook-on-accent); }
.MuiDialog-paper:has(.import-dialog) .MuiButton-outlined, .MuiDialog-paper:has(#recipeImportForm) .MuiButton-outlined { border-color: var(--cookbook-border); color: var(--cookbook-text); }
#recipeImportForm > .MuiGrid-container > .MuiGrid-container:last-child { display: none; }
@media (max-width: 600px) {
    .MuiDialog-paper:has(#recipeForm) .MuiDialogTitle-root { padding: 18px 20px 14px; }
    .MuiDialog-paper:has(#recipeForm) .MuiDialogContent-root { padding: 18px 20px; }
    .MuiDialog-paper:has(#recipeForm) .MuiDialogActions-root { padding: 12px 20px; }
    .recipe-editor-media { align-items: flex-start; }
    .recipe-editor-media .modal-image, .recipe-editor-media .modal-image-placeholder { flex-basis: 88px; width: 88px; height: 72px; }
    .MuiDialog-paper:has(.import-dialog) .MuiDialogTitle-root, .MuiDialog-paper:has(#recipeImportForm) .MuiDialogTitle-root { padding: 18px 20px 14px; }
    .MuiDialog-paper:has(.import-dialog) .MuiDialogContent-root, .MuiDialog-paper:has(#recipeImportForm) .MuiDialogContent-root { padding: 18px 20px; }
    .MuiDialog-paper:has(.import-dialog) .MuiDialogActions-root, .MuiDialog-paper:has(#recipeImportForm) .MuiDialogActions-root { padding: 12px 20px; }
}
.modal-actions, .modal-actions-end, .modal-confirm-actions { display: flex; align-items: center; gap: 8px; }
.modal-actions { justify-content: space-between; flex-wrap: wrap; width: 100%; }
.modal-actions-end { flex-shrink: 0; margin-left: auto; }
.modal-confirm-actions { justify-content: flex-end; margin-top: 16px; }
.MuiDialog-paper:has(.modal-confirm-actions) { border: 1px solid var(--cookbook-border); border-radius: 8px; background: var(--cookbook-surface); color: var(--cookbook-text); }
.MuiDialog-paper:has(.modal-confirm-actions) .MuiTypography-root, .MuiDialog-paper:has(.modal-confirm-actions) .MuiButton-root { font-family: 'DM Sans', sans-serif; }
.MuiDialog-paper:has(.modal-confirm-actions) .MuiButton-root { border-radius: 6px; font-weight: 700; text-transform: none; }
.MuiDialog-paper:has(.modal-confirm-actions) .MuiButton-text { color: var(--cookbook-text); }
.MuiDialog-paper:has(.modal-confirm-actions) .MuiButton-contained { background: var(--cookbook-highlight); color: var(--cookbook-surface); }
.space-10 { height: 10px; }
.space-12 { height: 12px; }
.space-14 { height: 14px; }
.space-16 { height: 16px; }
@media (max-width: 600px) {
    .home-wrap, .page-wrap { padding: 22px 16px 48px; }
    .home-intro .title { font-size: 36px; }
    .recipe-image { height: 220px; }
    .recipe-summary { padding: 18px; }
    .home-wrap .MuiStack-root, .page-wrap .MuiStack-root { min-width: 0; }
}
'@
    Print = @'
header, nav, aside, .MuiAppBar-root, .MuiDrawer-root, .MuiToolbar-root { display: none !important; }
body, .ud-dashboard > div, .ud-dashboard main { background: #fff !important; color: #1d2621 !important; }
body { margin: 0 !important; font-family: Georgia, serif; }
.print-wrap { max-width: 800px; margin: 0 auto; padding: 32px 24px 60px; color: #1d2621; }
.print-wrap h1 { font-size: 34px; line-height: 1.15; margin: 0 0 12px; }
.print-wrap .meta { color: #45554b; font-size: 14px; line-height: 1.5; margin-bottom: 12px; }
.print-wrap .section-title { margin: 24px 0 8px; padding-bottom: 6px; border-bottom: 1px solid #ccd5ce; font-size: 19px; font-weight: 700; }
.print-wrap .ingredients, .print-wrap .steps { padding-left: 22px; margin: 0; }
.print-wrap li { margin: 8px 0; line-height: 1.5; }
.print-wrap .top-actions { display: flex; justify-content: flex-end; gap: 10px; margin-bottom: 20px; }
.print-wrap .top-actions button { border: 1px solid #aebfb4; border-radius: 6px; background: #fff; color: #1d302b; text-transform: none; }
@media print {
    .print-wrap .top-actions { display: none !important; }
    .print-wrap { padding: 0 !important; }
    body { background: #fff !important; color: #111 !important; }
}
'@
}