import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { join } from 'node:path';
import { names } from '../tools/names.js';
import { parse, problem } from '../tools/check_version.js';
import * as made from '../web/tokens.js';

const read = name => readFileSync(join(import.meta.dirname, '..', name), 'utf8');
const { version } = JSON.parse(read('package.json'));

test('one version everywhere', () => {
    assert.equal(made.version, version);
    assert.ok(read('web/talos.css').includes(`talos-style ${version}.`));
    assert.ok(read('godot/addons/talos_style/tokens.gd').includes(`const VERSION := "${version}"`));
});

test('the changelog begins with this version', () => {
    assert.equal(/^## (\S+)/m.exec(read('CHANGELOG.md'))[1], version);
});

test('the names that projects use are found', () => {
    const found = names(read);
    for (const name of ['css variable: --amber', 'css class: glass', 'tokens.js: colour', 'Godot type: TalosPrimary', 'TalosTokens: AMBER', 'TalosGlass: radius', 'Typst: talos', 'talos_pdf.py: register_fonts', 'tokens.json: map.grid'])
        assert.ok(found.includes(name), name);
});

test('a renamed name shows as a missing one', () => {
    const renamed = names(f => read(f).replaceAll('--amber-over', '--amber-hover'));
    assert.deepEqual(names(read).filter(n => !renamed.includes(n)), ['css variable: --amber-over']);
});

test('what a change does to the version', () => {
    const v = parse;
    assert.equal(problem(v('1.2.0'), v('1.2.0'), [], []), null);
    assert.match(problem(v('1.2.0'), v('1.2.0'), ['web/talos.css'], []), /higher version/);
    assert.equal(problem(v('1.2.0'), v('1.2.1'), ['web/talos.css'], []), null);
    assert.match(problem(v('1.2.0'), v('1.3.0'), ['web/talos.css'], ['css class: row']), /2\.0\.0/);
    assert.equal(problem(v('1.2.0'), v('2.0.0'), ['web/talos.css'], ['css class: row']), null);
    assert.match(problem(v('1.10.0'), v('1.9.0'), [], []), /older/);
});
