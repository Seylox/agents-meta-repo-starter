# Talk

Slides for "git clone your team: the agents meta repo pattern", AI Coding Graz, December 3, 2026.

- `slides.html`: the deck, one self-contained file. Open it in a browser. Arrow keys move, `f`
  goes full screen, `o` shows the overview.
- `slides-blue.html` and `slides-binder.html`: the same deck in two other designs. Same slides,
  same clicks, same line breaks; only colours and decoration differ.
- `slides.qmd`: the source, Quarto reveal.js. `slides.css` is its stylesheet.
- `designs/`: one small stylesheet per design, loaded after `slides.css`.
- `_sdk-picture.md` and `logos/`: the logo picture on the "Ten SDKs" slides, and the QR code on
  the last slide. The logos are from Simple Icons 16.37.0 (drawings CC0); the marks belong to
  their owners.
- `abstract.md`: the listing text.

The demo inside the slides is not live. Its scenes were cut from recorded sessions against this
repo and shortened. `demo/README.md` has the prompts, to run it yourself. Two things will differ
on your machine: the commit ids, and the line counts, which are 553 and 1,110 on a fresh clone
where the slides say 548 and 1,105.

## Render

```
quarto render talk/slides.qmd
```

Quarto 1.9 or newer.

To render a design, load its stylesheet after `slides.css` in the header of `slides.qmd`:

```
    css: [slides.css, designs/binder.css]
```
