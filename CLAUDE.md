# CLAUDE.md

Notes for Claude (or anyone) working on this page. `README.md` covers what the page is and how to run it. This file covers how the code works and what breaks if you change it carelessly.

## Shape of the code

- Everything is in `index.html`: the `<style>` block, the markup, then the `<script>` blocks at the bottom. About 1,400 lines.
- Plain HTML, CSS and vanilla JS. Animations are CSS keyframes or the Web Animations API (`el.animate`). No libraries.
- Copy lives in the HTML, not in JS, so it is easy to edit. The one exception is How it works card 3, whose pages are built in JS from a small layout list.
- Comments explain why things are the way they are. Comments tagged `(boss <date>)` record Prag's design calls; don't undo those without asking.

## Breakpoints and sizing

- `max-width: 900px` is the main switch. Above it the hero runs its scroll animation; at 900 and under the hero is still. The `anim` class on `<html>` (set in the first `<script>` in `<head>`) turns the animation on, and is skipped for `prefers-reduced-motion`.
- `max-width: 600px` handles phones.
- **Big screens**: wider than 1728 px (a 16-inch laptop), the whole page is the laptop layout scaled up with CSS `zoom` (second `<script>` in `<head>`). `--zf` holds the factor for CSS, `window.ZF` for JS. Any script that reads `getBoundingClientRect`, `scrollY` or `innerHeight` has to divide by `window.ZF`. Zoom is turned off in engines that scale container units twice under zoom (WebKit), because that breaks the cards and footer.
- The How it works cards and the footer are sized with container query units (`cqw`, `cqh`). Each card's `.vis` is the container.

## Hero (`.opener`)

- `.bookrun` is a tall runway, `.bookpin` is sticky inside it. Scroll progress moves each `.print` from its spot on the desk into its frame in the book.
- Each print's frame in the book (`--sx --sy --sw --sh`, as a share of the page) and its spot on the desk (`--x --y` on desktop, `--qx --qy` on phones) are inline CSS variables on the `<figure>`, so moving a print is an HTML edit.
- On 900 px and under the hero shows `.hflip`, a flat open book driven by `readingBook()`, the same function as the flipbook in What you get.

## The landing shockwave (hero)

- When a print lands, the hero script fires a `print-landed` event on `window` (`detail.el`, `detail.order`, `detail.last`). The "weight and air" script listens for it: the book stage gets a 1 to 2 px press (WAAPI on `translate`), and a canvas lying in the book's own tilted plane (`.w4-floor`, inserted before `.bookstage` so it paints under the book) draws a contact-shadow puff and a ring of light with a green shade behind it. The last print gets one bigger ring. The canvas is removed when the last ring ends.
- Desktop only: it does nothing without the `anim` class, so phones and reduced motion never see it.
- `--hold` (420 px) on `.opener` keeps the finished book pinned after the flights, so the last ring plays with the book in full view. It is not part of the flight mapping: the hero script takes it out of `span`. A print that lands while the book is already scrolling off gets no ring.

## How it works cards

- The text is one `<p class="lead">` per card, Apple style: the step's name in a `<strong>` (ink), the rest of the sentence in grey, all semibold. `.step` is a two-row grid; the `.vis` sits in the last row with `align-self: end`, so the three animations line up whatever the text length.

**Card 1** (`.s1`): the album link types itself, Import is pressed, photo tiles pop in. CSS keyframes.

**Card 2** (`.s2`): an 18 s CSS keyframe loop. The open book changes layout four times: one photo, two, big + two, then the grid of four where a photo is dragged in from outside and dropped into the empty slot, then a calm reset.
- Keyframes: `s2r1` to `s2r4` (the right page's photos), `s2hole` (the empty slot), `s2drag` (the dragged photo), `s2cur` (the cursor), `s2i1` to `s2i4` (the layout bar icons). They all share the 18 s timeline, so change timings in all of them together.
- Drag positions are written as `calc(36cqh + Ncqw)` because Safari's `.vis` box is not square (it is in Chrome). Plain `cqw` puts the drop in the wrong place in Safari.
- The dragged image (`.drag img`) is deliberately not `loading="lazy"`: it waits outside the card, and a lazy image there never loads.

**Card 3** (`.s3`): the finished book turning its pages.
- `paperLeaf(host, front, back)` splits a leaf into vertical strips so the page can bend. `bendTurn(strips, from, to, D, E, P)` turns them with WAAPI, each strip a little behind the last.
- `snap()` puts the book on whole device pixels, with a width that is a multiple of 12 device pixels, through `--sw --sx --sy`. `hold()` keeps the still pages and strips on the same 3D draw path as the turning ones by giving them a paused, do-nothing animation. Both exist because **Chrome draws a 3D-composited layer and a plain 2D layer at slightly different sub-pixels**, so without them the page jumps by a pixel when a turn starts. Don't remove either. `snap()` re-runs on resize and through a `ResizeObserver` on `document.body`, because lazy images loading above the card shift the layout.
- **Safari**: `backface-visibility` is unreliable. Back faces (`.sb`) are `visibility: hidden` at rest and the turn animation switches them on. Without that, Safari shows the back of the sheet on the still page.
- The back face content is offset by `+ 2px` because the face box runs from -1 to the strip width + 2. Change one and change the other.

## Books people made and the FAQ

- Reviews (`.vgrid`): a three-column grid, `"big q pq" / "big a pq"`. `.vt.pq` is a photo with its quote printed on it: a dark fade at the foot (`::after`) and white text in the `figcaption`. Under 900 px it becomes two columns, under 600 px one. Each photo's crop is set with `object-position`, so check the crop at every width after swapping a photo.
- FAQ: each `<details name="faq">` is part of one exclusive group, so opening one closes the others; a small script at the end of the page does the same for older browsers. The padding sits on the `<summary>`, not the `<details>`, so the whole row is the tap target. Keep it that way if you restyle it.

## Flipbooks (`readingBook`)

The hero on phones and the book in What you get. Spreads are built from small layout helpers (`full`, `two`, `wide`, `four`); the book opens, then turns a few leaves at a time. It only runs while on screen and the tab is visible.

## Motion rules

- Every animation has a still end state for `prefers-reduced-motion`: the finished book, the finished grid in card 2, no turning.
- Animate `transform` and `opacity` only.
- Hover effects sit behind `@media (hover: hover) and (pointer: fine)`.

## Checking a change

- Check Chrome and Safari, at a laptop width (1512) and a phone width (390). Most of the bugs above only showed up in one engine.
- Playwright with Chromium and WebKit works well for this headless. To freeze a WAAPI animation for a screenshot use `anim.pause(); anim.currentTime = t`. To jump to the end use `anim.finish()`, not `play()` (that restarts it).
- After a change to card 3, watch the first frames of a turn for a one-pixel jump at the spine. That is the Chrome sub-pixel issue coming back.

## Copy

Plain words, short sentences, no em dashes. Don't invent customer quotes, prices or product details; leave a clear placeholder instead.
