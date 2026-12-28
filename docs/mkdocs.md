# The style in a site made with MkDocs

For [Material for MkDocs](https://squidfunk.github.io/mkdocs-material/). With this repository as a submodule, one line in `mkdocs.yml` is enough:

```yaml
theme: { name: material }
hooks: [submodules/talos-style/mkdocs/talos_style.py]
```

The hook takes the colours and the font from here each time the site is built, and copies nothing into the project. The site is dark
only, so it also replaces `palette` and `font` of the theme. Whoever builds the site needs the submodule: in GitHub Actions,
`actions/checkout` with `submodules: true`.

CSS of the project comes after it, and can use every variable in [`web/tokens.css`](../web/tokens.css):

```css
.price { color: var(--cyan); }
```
