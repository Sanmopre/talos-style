import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { join } from 'node:path';
import * as made from '../web/tokens.js';

const read = name => readFileSync(join(import.meta.dirname, '..', name), 'utf8');
const { colour, glass } = JSON.parse(read('tokens.json'));

test('every variable that the controls use exists', () => {
    const css = read('web/talos.css'), known = new Set([...css.matchAll(/(--[\w-]+):/g)].map(m => m[1])).add('--team');
    for (const [, name] of css.matchAll(/var\((--[\w-]+)/g)) assert.ok(known.has(name), name);
});

test('every variable of the style that documentation sites use exists', () => {
    const known = new Set([...read('web/tokens.css').matchAll(/(--[\w-]+):/g)].map(m => m[1]));
    for (const [, name] of read('mkdocs/material.css').matchAll(/var\((--(?!md-)[\w-]+)/g)) assert.ok(known.has(name), name);
});

test('every colour that the PDF style uses exists', () => {
    for (const [, name] of read('pdf/talos.typ').matchAll(/colour\.([a-z][\w-]*)(?![\w(-])/g)) assert.ok(name in colour || name === 'pairs', name);
});

test('the values are the same for the web, for scripts and for Godot', () => {
    const css = read('web/tokens.css'), gd = read('godot/addons/talos_style/tokens.gd');
    for (const [name, value] of Object.entries(colour)) {
        assert.ok(css.includes(`--${name}: ${value};`), name);
        assert.equal(made.colour[name.replace(/-(.)/g, (_, c) => c.toUpperCase())], value);
        assert.ok(gd.includes(`const ${name.replaceAll('-', '_').toUpperCase()} := Color(`), name);
    }
});

// WCAG: 4.5 to 1 for text.
const parts = text => text.startsWith('#') ? [...text.slice(1).match(/../g).map(n => parseInt(n, 16)), 1] : text.match(/[\d.]+/g).map(Number);
const over = (below, above) => { const [r, g, b, a] = parts(above); return [r, g, b].map((v, i) => v * a + below[i] * (1 - a)); };
const light = rgb => rgb.map(v => v / 255).map(v => v <= 0.04045 ? v / 12.92 : ((v + 0.055) / 1.055) ** 2.4).reduce((sum, v, i) => sum + v * [0.2126, 0.7152, 0.0722][i], 0);
const contrast = (a, b) => { const [x, y] = [light(a), light(b)].sort((p, q) => q - p); return (x + 0.05) / (y + 0.05); };

test('text can be read on glass, also over snow', () => {
    const snow = [255, 255, 255].map(v => v * glass.brightness), panel = over(over(snow, glass.tint), glass.sheen[1]);
    const ratio = contrast(over(panel, colour.ink), panel);
    assert.ok(ratio >= 4.5, `white: ${ratio.toFixed(2)}`);
});

test('text can be read on amber', () => {
    assert.ok(contrast(parts(colour['on-amber']).slice(0, 3), parts(colour.amber).slice(0, 3)) >= 4.5);
});
