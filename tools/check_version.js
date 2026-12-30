// Is the version in package.json the right one for what changed since the last release (the newest tag v<version>)?
//   node tools/check_version.js
// Nothing that projects take changed: any version is fine. Something did: it has to be higher; when a name was removed or
// renamed (tools/names.js), the first number has to be. Exit code 1 if not. Without a release yet, there is nothing to compare.
import { execFileSync } from 'node:child_process';
import { existsSync, readFileSync } from 'node:fs';
import { join } from 'node:path';
import { names } from './names.js';

const ROOT = join(import.meta.dirname, '..');
/** What projects take. The rest (documents, examples, tests) needs no release. */
export const TAKEN = ['web', 'godot/addons', 'mkdocs', 'pdf', 'tokens.json', 'tools/update.py'];

export const parse = text => {
    const m = /^v?(\d+)\.(\d+)\.(\d+)$/.exec(text.trim());
    return m && m.slice(1).map(Number);
};
export const compare = (a, b) => a[0] - b[0] || a[1] - b[1] || a[2] - b[2];

/** What is wrong with going from the version `last` to `now`, or null. */
export function problem(last, now, changed, removed) {
    if (removed.length && now[0] <= last[0]) return `These names are gone, so the next version is ${last[0] + 1}.0.0:\n  ${removed.join('\n  ')}`;
    if (changed.length && compare(now, last) <= 0) return `Changed since ${last.join('.')}, so package.json needs a higher version:\n  ${changed.join('\n  ')}`;
    if (compare(now, last) < 0) return `package.json has ${now.join('.')}, older than the last release ${last.join('.')}`;
    return null;
}

if (import.meta.filename === process.argv[1]) {
    const git = (...args) => execFileSync('git', args, { cwd: ROOT, encoding: 'utf8', stdio: ['ignore', 'pipe', 'ignore'], maxBuffer: 1 << 26 });
    const here = f => existsSync(join(ROOT, f)) ? readFileSync(join(ROOT, f), 'utf8') : '';
    const now = parse(JSON.parse(here('package.json')).version);
    const last = git('tag', '--list', 'v*').split('\n').map(parse).filter(Boolean).sort(compare).at(-1);
    if (!now) { console.error('package.json: the version is not like 1.2.3'); process.exit(1); }
    if (!last) { console.log(`${now.join('.')} will be the first release`); process.exit(0); }
    const tag = `v${last.join('.')}`;
    const there = f => { try { return git('show', `${tag}:${f}`); } catch { return ''; } };
    const before = names(there), after = new Set(names(here));
    const wrong = problem(last, now, git('diff', '--name-only', tag, '--', ...TAKEN).split('\n').filter(Boolean), before.filter(n => !after.has(n)));
    if (wrong) { console.error(wrong); process.exit(1); }
    console.log(`${now.join('.')} after ${last.join('.')}: fine`);
}
