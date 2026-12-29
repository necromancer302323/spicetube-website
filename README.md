# Spicetube website

A plain static site. No build step and nothing to install.

- `index.html`: the page and its text
- `styles.css`: the look
- `script.js`: themes, songs, add-on list and interactions (the lists are at the top)
- `favicon.svg`: the tab icon

## Run it

```sh
python3 -m http.server 4321
```

Then open http://localhost:4321. You can also just double-click `index.html`.

## Downloads

The buttons link to the latest release of [spicetube](https://github.com/necromancer302323/spicetube/releases/latest), so a new release needs no change here as long as the file names stay the same: `Spicetube.zip`, `SpicetubeConnect.pkg` and `SpicetubeConnect.exe`. The page shows the installer that matches the visitor's computer.

## Put it online

It's at https://spicetube-website.vercel.app. Vercel publishes every push to `main`.
