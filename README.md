# Spicetube website

A plain static site. No build step and nothing to install.

- `index.html`: everything: text, look, and the lists of extensions (`exts`) and themes (`looks`)
- `themes/`: a screenshot of YouTube Music with each theme
- `privacy.html`: the privacy policy
- `install.sh`, `install.ps1`: the one-command installers
- `favicon.svg`: the tab icon

## Run it

```sh
python3 -m http.server 4321
```

Then open http://localhost:4321. You can also just double-click `index.html`.

## Downloads

The buttons link to the latest release of [spicetube](https://github.com/necromancer302323/spicetube/releases/latest), so a new release needs no change here as long as the file names stay the same: `Spicetube.zip`, `SpicetubeConnect.pkg` and `SpicetubeConnect.exe`. The download page starts on the visitor's kind of computer.

## Put it online

It's at https://spicetube-website.vercel.app. Vercel publishes every push to `main`.
