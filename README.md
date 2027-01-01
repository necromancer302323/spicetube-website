# Spicetube website

A plain static site. No build step and nothing to install.

- `index.html`: everything: text, look, and the lists of extensions (`exts`) and themes (`looks`)
- `guides.mjs`: the guide pages people find through search (`phone-sync/` and so on), `sitemap.xml` and the guide links at the bottom of the first page. Change the text there and run `node guides.mjs`. `guides.css` is their look, `social.jpg` the picture shown when the site is shared
- `themes/`: screenshots of YouTube Music with each theme: `name.webp` (large) and `name-960.webp` (for the cards)
- `privacy.html`: the privacy policy
- `Spicetube-Mac.zip`: what `install.sh` downloads. Copy it here from `site/` for every release
- `Install-Spicetube.zip` (Mac) and `Install-Spicetube.cmd` (Windows): the Download button. They fetch `install.sh` and `install.ps1`, which show a checklist of browsers and also work as a command. Copy the zip from `site/` and the rest from `install/`
- `spicetube.user.js`, `spicetube.meta.js`: Spicetube for Firefox and Safari, built by `install/userscript.mjs` in the spicetube repo
- `favicon.svg`: the tab icon
- `count.js`: counts visits (Vercel) and presses of the download button (Google Analytics)
- `api/stats.js`: the private page with those numbers, at `/stats`. Its password and keys are in the Vercel project settings, never here

## Run it

```sh
python3 -m http.server 4321
```

Then open http://localhost:4321. You can also just double-click `index.html`.

## Downloads

The buttons link to the latest release of [spicetube](https://github.com/necromancer302323/spicetube/releases/latest), so a new release needs no change here as long as the file names stay the same: `Spicetube.zip`, `Spicetube-Mac.zip`, `Spicetube-Windows.zip`, `SpicetubeConnect.pkg` and `SpicetubeConnect.exe`. The download page shows the steps for the visitor's computer and browser.

## Put it online

It's at https://spicetube.in. Vercel publishes every push to `main`.
