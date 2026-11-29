# SimpleMap's website

https://simplemap.syncster.dev — plain HTML and CSS, nothing to build.
Netlify (project `simplemap-syncster`) deploys this folder whenever `main`
is pushed to GitHub.

- `index.html`: the page; `privacy.html`: what the app sends to whom.
- `downloads.json`: the release feed the download cards read
  (`{"macos": {"version", "url", "size"}, "windows": {…}}`); `{}` until a
  release is published.
- `assets/screenshots/`: made by `tools/make_screenshots.sh <overpass.json>`
  from the project folder (headless; see the script).
- `assets/icon.png`, `assets/favicon.png`: the app's `icon.png`, scaled.

Author: Alexius Academia
