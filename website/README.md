# NESd website

The static site for https://nesd.app, built with [jaspr](https://jaspr.site) in static mode.
It is a standalone Dart package.

All commands run from this directory.

```bash
fvm dart pub get
tool/fetch_release.sh                 # needs gh CLI, writes build/release.json
fvm dart run jaspr_cli:jaspr serve    # check http://localhost:8080
fvm dart run jaspr_cli:jaspr build --sitemap-domain https://nesd.app
                                      # -> build/jaspr/
tool/stage.sh                         # -> build/site/ (what gets deployed)
fvm dart test
```

`tool/inject_visit_script.sh` adds the page-view counter tag to the deployed
`/play/index.html`; it's run by the Pages action, not needed locally.

The landing page's download links come from `build/release.json`, which is the GitHub release API response for the latest release.
The privacy page is rendered from `../PRIVACY.md`.
Both are read at build time and a missing file fails the build.
`web/js/visit.js` is the counter script every page loads; it only counts on nesd.app.

## Preview the performance page locally

The `/performance` page fetches `/performance/perf.json`, which only the Pages
action produces. To see it locally, export it from the repo root, then serve:

```bash
dart bin/perf/export_chart.dart --ref origin/main --out website/web/performance/perf.json
cd website && fvm dart run jaspr_cli:jaspr serve
```
