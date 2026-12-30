// Writes everything that follows from tokens.json and src/controls.css. `node build.js`, then `godot/build.sh` for the theme.
//   web/tokens.css, web/talos.css, web/tokens.js                             for web pages
//   godot/addons/talos_style/tokens.gd, glass_values.gdshaderinc, icons/     for Godot
import { mkdirSync, readFileSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';

const here = import.meta.dirname, addon = join(here, 'godot', 'addons', 'talos_style');
const tokens = JSON.parse(readFileSync(join(here, 'tokens.json'), 'utf8'));
const { colour, glass, size, weight, glow, map, hud } = tokens;
const { version } = JSON.parse(readFileSync(join(here, 'package.json'), 'utf8'));
const MADE = 'Made by build.js from tokens.json. Change that file, not this one.';
const FONT = 'Manrope, system-ui, -apple-system, "Segoe UI", "Noto Sans", sans-serif';

/** '#rrggbb' or 'rgb(r g b / a)' as [r, g, b, a], each from 0 to 1. */
export function parse(text) {
    const hex = /^#([0-9a-f]{2})([0-9a-f]{2})([0-9a-f]{2})$/i.exec(text), rgb = /^rgb\((\d+) (\d+) (\d+) \/ ([\d.]+)\)$/.exec(text);
    if (!hex && !rgb) throw new Error(`Not a colour that build.js knows: ${text}`);
    return hex ? [...hex.slice(1).map(n => parseInt(n, 16) / 255), 1] : [...rgb.slice(1, 4).map(n => n / 255), Number(rgb[4])];
}

// ---- Web ----

const css = Object.entries(colour).map(([name, value]) => `  --${name}: ${value};`).join('\n');
const tokensCss = `/* talos-style ${version}. ${MADE} */
@font-face { font-family: Manrope; src: url("manrope.woff2") format("woff2"); font-weight: 200 800; font-display: swap; }
:root {
${css}
  /* Glass: a sheen from the top left over a dark tint, and behind it the view, blurred and darker so that white can be read on snow. */
  --tint: ${glass.tint};
  --sheen: linear-gradient(${glass['sheen-angle']}deg, ${glass.sheen[0]}, ${glass.sheen[1]} ${glass['sheen-middle']}%, ${glass.sheen[2]});
  --blur: blur(${glass.blur}px) saturate(${glass.saturate}) brightness(${glass.brightness});
  --rim: inset 0 1px 0 ${glass['rim-top']}, inset 0 0 0 1px ${glass.rim};
  --shade: 0 ${glass['shade-down']}px ${glass['shade-size']}px ${glass.shade};
${Object.entries(size).map(([name, value]) => `  --${name}: ${value}px;`).join('\n')}
  --glow: 0 0 ${glow.size}px ${glow.colour};
  --font: ${FONT};
}
/* Without a graphics card the blur would cost more than the view itself: set the class plain on the body. */
.plain { --blur: none; --tint: ${glass['tint-plain']}; }
@media (prefers-reduced-transparency: reduce) { :root { --blur: none; --tint: ${glass['tint-solid']}; } }
`;
writeFileSync(join(here, 'web', 'tokens.css'), tokensCss);
writeFileSync(join(here, 'web', 'talos.css'), tokensCss + '\n' + readFileSync(join(here, 'src', 'controls.css'), 'utf8'));

const camel = name => name.replace(/-(.)/g, (_, c) => c.toUpperCase());
const object = values => `{\n${Object.entries(values).map(([k, v]) => `    ${camel(k)}: ${JSON.stringify(v)},`).join('\n')}\n}`;
writeFileSync(join(here, 'web', 'tokens.js'), `// ${MADE}
// For what CSS does not reach, such as a canvas or WebGL.
export const version = ${JSON.stringify(version)};
export const colour = ${object(colour)};
export const map = ${object(map)};
export const hud = ${object(hud)};
export const size = ${object(size)};
export const font = ${JSON.stringify(FONT)};
`);

// ---- Godot ----

const n = x => { const s = String(Number(x.toFixed(4))); return s.includes('.') ? s : `${s}.0`; };
const numbers = text => parse(text).map(n).join(', ');
const constants = (values, prefix = '') => Object.entries(values)
    .map(([k, v]) => `const ${(prefix + k).replaceAll('-', '_').toUpperCase()} := ${typeof v === 'string' ? `Color(${numbers(v)})` : v}`).join('\n');
mkdirSync(join(addon, 'icons'), { recursive: true });
writeFileSync(join(addon, 'tokens.gd'), `class_name TalosTokens
## Colours and sizes of the TALOS style, for what the theme does not reach, such as _draw().
## ${MADE}

const VERSION := ${JSON.stringify(version)}

${constants(colour)}

const GLASS_PLAIN := Color(${numbers(glass['tint-plain'])})
const GLOW := Color(${numbers(glow.colour)})
const SHADE := Color(${numbers(glass.shade)})
const SHADE_SIZE := ${glass['shade-size']}
const SHADE_DOWN := ${glass['shade-down']}

${constants(size)}

${constants(weight, 'weight-')}

${constants(map, 'map-')}

${constants(hud, 'hud-')}
`);
writeFileSync(join(addon, 'glass_values.gdshaderinc'), `// ${MADE}
const vec4 TINT = vec4(${numbers(glass.tint)});
const vec4 TINT_PLAIN = vec4(${numbers(glass['tint-plain'])});
const vec4 SHEEN_A = vec4(${numbers(glass.sheen[0])});
const vec4 SHEEN_B = vec4(${numbers(glass.sheen[1])});
const vec4 SHEEN_C = vec4(${numbers(glass.sheen[2])});
const float SHEEN_ANGLE = ${n(glass['sheen-angle'])};
const float SHEEN_MIDDLE = ${n(glass['sheen-middle'] / 100)};
const float BLUR = ${n(glass.blur)};
const float SATURATE = ${n(glass.saturate)};
const float BRIGHTNESS = ${n(glass.brightness)};
const vec4 RIM_TOP = vec4(${numbers(glass['rim-top'])});
const vec4 RIM = vec4(${numbers(glass.rim)});
const vec4 SHADE = vec4(${numbers(glass.shade)});
const float SHADE_DOWN = ${n(glass['shade-down'])};
const float SHADE_SIZE = ${n(glass['shade-size'])};
const vec4 LINE = vec4(${numbers(colour.line)});
`);
const svg = (w, h, inside) => `<svg xmlns="http://www.w3.org/2000/svg" width="${w}" height="${h}" viewBox="0 0 ${w} ${h}">${inside}</svg>\n`;
const toggle = (on, x, faded = '') => svg(36, 21, `<g${faded}><rect width="36" height="21" rx="10.5" ${on ? `fill="${colour.amber}"` : 'fill="#fff" fill-opacity=".24"'}/><circle cx="${x}" cy="10.5" r="8.5" fill="#fff"/></g>`);
const stroke = (d, w = 1.6) => `<path d="${d}" fill="none" stroke="#fff" stroke-opacity=".75" stroke-width="${w}" stroke-linecap="round" stroke-linejoin="round"/>`;
const icons = {
    'switch-on': toggle(true, 25.5), 'switch-off': toggle(false, 10.5),
    'switch-on-disabled': toggle(true, 25.5, ' opacity=".45"'), 'switch-off-disabled': toggle(false, 10.5, ' opacity=".45"'),
    down: svg(16, 16, stroke('M4 6l4 4 4-4')), right: svg(16, 16, stroke('M6 4l4 4-4 4')), left: svg(16, 16, stroke('M10 4l-4 4 4 4')),
    updown: svg(16, 16, stroke('M5 6l3-3 3 3M5 10l3 3 3-3')), close: svg(16, 16, stroke('M4 4l8 8M12 4l-8 8')),
    check: svg(16, 16, `<path d="M3.5 8.5l3 3 6-7" fill="none" stroke="${colour.amber}" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>`),
    'radio-on': svg(18, 18, `<circle cx="9" cy="9" r="8" fill="${colour.amber}"/><circle cx="9" cy="9" r="3.5" fill="${colour['on-amber']}"/>`),
    'radio-off': svg(18, 18, '<circle cx="9" cy="9" r="8" fill="#fff" fill-opacity=".24"/>'),
    'box-on': svg(18, 18, `<rect x="1" y="1" width="16" height="16" rx="5" fill="${colour.amber}"/><path d="M5 9.5l2.8 2.8L13 6.5" fill="none" stroke="${colour['on-amber']}" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>`),
    'box-off': svg(18, 18, '<rect x="1" y="1" width="16" height="16" rx="5" fill="#fff" fill-opacity=".24"/>'),
    grabber: svg(18, 18, '<circle cx="9" cy="9" r="8.5" fill="#fff"/>'),
    'grabber-over': svg(18, 18, `<circle cx="9" cy="9" r="8.5" fill="${colour['amber-over']}"/>`),
    'grabber-disabled': svg(18, 18, '<circle cx="9" cy="9" r="8.5" fill="#8b949c"/>'),
};
for (const [name, text] of Object.entries(icons)) writeFileSync(join(addon, 'icons', `${name}.svg`), text);
