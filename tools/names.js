// The names that other projects write in their own code: classes, variables, types, constants. Removing or renaming one breaks
// them, so it needs a new major version (tools/check_version.js).
const all = (text, pattern) => [...text.matchAll(pattern)].map(m => m[1]);

/** What reads one file of the repository ('' for a file that is not there) -> sorted names, each with where it belongs. */
export function names(read) {
    const css = read('web/talos.css').replace(/\/\*.*?\*\//gs, '').replace(/url\([^)]*\)/g, ''), theme = read('godot/addons/talos_style/theme.tres');
    const flat = (value, path) => value && typeof value === 'object' && !Array.isArray(value) ? Object.entries(value).flatMap(([k, v]) => flat(v, path ? `${path}.${k}` : k)) : [path];
    const found = {
        'tokens.json': flat(JSON.parse(read('tokens.json') || '{}'), '').filter(Boolean),
        'css variable': all(css, /(--[\w-]+)\s*:/g),
        'css class': all(css.replace(/\{[^{}]*\}/g, '{}'), /\.([a-z][\w-]*)/g),
        'tokens.js': all(read('web/tokens.js'), /^export const (\w+)/gm),
        'Godot type': all(theme, /^([A-Z]\w*)\/(?:base_type|colors|constants|fonts|font_sizes|icons|styles)\b/gm),
        'Godot class': ['tokens.gd', 'glass_panel.gd'].flatMap(f => all(read(`godot/addons/talos_style/${f}`), /^class_name (\w+)/gm)),
        'TalosTokens': all(read('godot/addons/talos_style/tokens.gd'), /^const (\w+)/gm),
        'TalosGlass': all(read('godot/addons/talos_style/glass_panel.gd'), /^@export.*?var (\w+)/gm),
        'Typst': all(read('pdf/talos.typ'), /^#let (\w[\w-]*)/gm),
        'talos_pdf.py': all(read('pdf/talos_pdf.py'), /^(?:def )?([A-Za-z]\w*)(?: =|\()/gm),
    };
    return [...new Set(Object.entries(found).flatMap(([where, list]) => list.map(name => `${where}: ${name}`)))].sort();
}
