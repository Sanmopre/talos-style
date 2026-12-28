# The style in a web page

`web/talos.css` has everything. It also styles bare `button`, `input`, `select`, `textarea`, `dialog` and headings, so it suits an
application of your own. For a page with a style already, such as a documentation site, take only `web/tokens.css`: the font and
the variables, nothing else.

Keep the font `manrope.woff2` next to the CSS file.

## Classes

| Class | What it is |
|---|---|
| `glass` | A panel of glass. A `dialog` has it by itself |
| `bar` | The bar along the top, together with `glass`. An `h1` in it is the name of the application |
| `head` | First line of a panel: title on the left, buttons on the right |
| `group`, `row` | Buttons side by side. `row` wraps |
| `segments` | One choice out of a few: buttons, the chosen one with `aria-pressed="true"` |
| `choices` | A menu: buttons one below the other, with `hr` between groups |
| `rows` | A list to choose from: `li > button` with `b`, `.num` and `small` |
| `numbers` | A `dl` with names on the left and values on the right |
| `events` | Messages over the view: `li` with `b` and `span`, and `data-level="notice"` or `"alarm"` |
| `troubles` | Red tags for what is broken |
| `readout` | A strip of values |
| `note`, `problem` | A small remark, and text about what went wrong |
| `scrolls` | Thin scroll bars, for something that scrolls inside a panel |

Buttons: `primary` (the main one), `send` (sends one of several forms in a panel), `quiet` (cancel). `aria-pressed="true"` shows a
button as switched on. In a dialog, `<button value="ok">` is the main one without a class.

`data-team="blue"`, `"red"` or `"neutral"` on an element colours the bars and names inside it. For other colours set `--team` yourself.

`class="plain"` on the `body` turns the blur off. The browser does it by itself when the person prefers less transparency.

See [`demo/index.html`](../demo/index.html) and [`demo/parts.html`](../demo/parts.html) for all of it in use. Serve the
repository to open the second one, such as with `npx http-server`.

## Variables

Colours: every name under `colour` in [`tokens.json`](../tokens.json), such as `var(--amber)`. Glass: `--tint`, `--sheen`, `--blur`,
`--rim`, `--shade`. Sizes: `--gap`, `--round`, `--round-dialog`, `--round-field`, `--round-row`, `--control`, `--text`, `--text-small`,
`--text-title`. Also `--glow` and `--font`.

To change one for your application, set it after the style:

```css
:root { --amber: #8dffb0; }
```

Some things keep amber all the same: what is drawn from `tokens.js`.

## On a canvas

```js
import { colour, map, hud, font } from './talos-style/web/tokens.js';
pen.fillStyle = colour.cyan;
pen.font = `600 14px ${font}`;
```

`map` has the colours for signs on a map, `hud` those of a head-up display.

## With npm

```js
import 'talos-style/talos.css';                  // with a bundler such as Vite
import { colour } from 'talos-style/tokens.js';
```
