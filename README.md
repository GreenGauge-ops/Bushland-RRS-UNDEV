# RRS + Undev (Roadsides & Undeveloped Reserves)

Read-only map: City of Casey rural roadsides on the slashing program (blue) and council's
undeveloped reserves (purple). Same app as RRS, under its own name so both can sit on a phone.

- Pulls both layers **live** from Casey Open Data (`parks-reserves-ply-t1eam`,
  `prtype = "Roadside Slashing"` and `prtype = "Undeveloped Reserve"`) every time it opens with signal.
  The service worker keeps the last copy for no-signal days.
- Toggle chips show/hide each layer. Tap an area: name, address, area, sections, ward, Melway,
  asset no. (t1key), Google Maps directions.
- GPS bar, search by road/suburb/asset no., CSV export of the list.

Static site, no build step. Cloudflare Pages: connect this repo, framework preset None,
no build command, output directory `/`.
Bump `VERSION` in `sw.js` on every deploy (the in-app "New version ready" bar relies on it).

App icon: `icon-map.svg` is the picture (top-down map: blue roadside, purple reserve, orange you-are-here);
`sh icon-build.sh` writes icon-512.png / icon-192.png (needs ImageMagick 7).
