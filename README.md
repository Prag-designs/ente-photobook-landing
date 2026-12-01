# Ente Photobook landing page

The marketing page for Ente Photobook. Live preview: https://ente-photobooks.pages.dev (noindex, not linked from anywhere).

It is one static file, `index.html`, with its CSS and JS inline, plus the images in `img/`. No build step, no framework, no packages.

## Run it

```bash
python3 -m http.server 8793
```

Then open http://localhost:8793. Use a server rather than opening the file directly, so lazy images and the scroll code behave like the live page.

## What is on the page

| Section | Where in `index.html` | Notes |
| --- | --- | --- |
| Nav | `<nav class="on-green">` | Logo + "Make your book" |
| Hero | `.opener`, `#start` | Headline, album link field, and the book. On screens wider than 900 px, loose prints fly into the book as you scroll, and each landing presses the book down a pixel and sends a soft ring of light out across the green. The finished book then stays pinned a little longer so the last ring plays in full view. On 900 px and under it is a still flat book (a page flipbook, `.hflip`). |
| Books people made | `.voices`, `#stories` | Three columns: a tall photo, the quote card above a photo, and a tall photo with a quote printed on it |
| How it works | `.steps`, `#how` | Three grey cards, Apple style: one lead-in line on top (the step's name in ink, the rest in grey), a looping demo below: 1 paste a link, 2 the app lays out pages (four layouts in an 18 s loop), 3 the finished book turning its pages |
| What you get | `.pricing`, `#pricing` | Hardcover layflat, the price, a flipbook |
| Good to know | `.faq`, `#faq` | Native `<details>` accordion: one answer open at a time, the whole row is the tap target |
| Footer | `.closing` | Closing line, shelf photo, Ente links |

## Still to do before it goes public

- **Quotes** in "Books people made" are placeholders: the quote card and the quote on the right-hand photo ("Customer name"). They need real customer quotes and names. The three review photos are stand-ins too; swap them for photos from the same customers.
- **Product details**: the page says hardcover layflat, 21 × 21 cm, up to 100 pages, $99. Confirm these. Softcover is not on the page yet.
- **Import form is a demo**: `onsubmit="return false"`, and "or add photos from your device" does nothing. Wire both to the photobook app.
- **Share tags**: no `og:` / Twitter tags or meta description yet, so a shared link has no preview card.
- **Fonts** come from Google Fonts for now (Outfit, Inter, Gochi Hand, a Nunito subset for the footer line). The real page should bundle them like the app does.
- **Photos**: confirm every photo in `img/reviews/` and `img/s/` is cleared for use on a public page.

## Deploy

`./deploy.sh` copies `index.html` and only the images it references into `dist/`, adds `noindex`, and deploys to the Cloudflare Pages project `ente-photobooks` (Prag's account). It needs access to that account. The page is static, so it can also be served from anywhere: `index.html` + `img/`.

Wrangler is pinned to 4.20.0 on purpose. Newer versions turn a Pages project into a Worker.

## Working on it with Claude

`CLAUDE.md` explains how the animations work, why the odd-looking code is there, and the browser bugs it works around. Read it before changing the How it works cards or the hero.
