# Condenser Row skin — third-party asset provenance

Every file in this folder is a downloaded third-party asset (no self-made art).
The whole skin is **one single pack** — Warped City by Luis Zuno (@ansimuz) — so the
level surface, the parallax layers, the props and the hanging banners share one
authored palette (deep indigo night sky → slate machinery → cyan/teal metal, with a
single warm accent used by the pack itself: the orange banner).

Licence: **public domain** — `LICENSE-warpedcity.txt` (shipped inside the pack) says
"Public domain and free to use on whatever you want, personal or commercial. Credit is
not required but appreciated." Equivalent to CC0 1.0.

| File in project | Source file in pack | Author | Source (downloaded) | Licence |
|---|---|---|---|---|
| `tiles_warped.png` (384×256, 16 px grid, 24×16 cells) | `demo/assets/environment/tileset.png` | Luis Zuno (@ansimuz) | https://ansimuz.itch.io/warped-city — zip `warped_city.zip` | public domain |
| `parallax/w1_sky.png` (384×224) | `demo/assets/environment/bg-1.png` | same | same zip | public domain |
| `parallax/w2_far.png` (384×224) | `demo/assets/environment/bg-2.png` | same | same zip | public domain |
| `parallax/w3_near.png` (1009×224) | `demo/assets/environment/bg-3.png` | same | same zip | public domain |
| `props/control-box-1.png` · `-2` (17×27) · `-3` (62×30) | `ENVIRONMENT/props/control-box-*.png` | same | same zip | public domain |
| `props/antenna.png` (22×96) | `ENVIRONMENT/props/antenna.png` | same | same zip | public domain |
| `props/monitor-face-1.png` (21×18) | `ENVIRONMENT/props/monitorface/monitor-face-1.png` | same | same zip | public domain |
| `props/banner-neon-1..4.png` (19×48) | `ENVIRONMENT/props/banner-neon/banner-neon-*.png` | same | same zip | public domain |
| `props/banner-scroll-1.png` (13×47) | `ENVIRONMENT/props/banner-scroll/banner-scroll-1.png` | same | same zip | public domain |
| `props/banner-open.png` (14×44) | `ENVIRONMENT/props/banner-open.png` | same | same zip | public domain |
| `props/banner-coke-1.png` (27×78) | `ENVIRONMENT/props/banner-coke/banner-coke-1.png` | same | same zip | public domain |

MD5 of the six deployed image sources (verified against the zip after download):
`tiles_warped.png 900ee8ea74cd63106073172910c3b349`,
`w1_sky.png 5d925325f965665c861a163053c4fdf4`,
`w2_far.png 024313ccfd19c16c6dde1b97b4b2023e`,
`w3_near.png e729b7380f1a598f834da9315701bf2d`.

## Role in the level

* `tiles_warped.png` — **level surface tiles** of the Pressure Row. `pressure_row_painter.gd`
  builds its TileSet from it: `FL = (15,9)` (structural cap, bright strip on top) for the
  floor row, `WFACE = (10,2)` (uniform cyan-slate panel, cov = 100 %) for the solid body.
  The same file is cut at load time in `pressure_row_backdrop.gd` — `WALL_REGION`
  (cols 14..16 × rows 6..9 = 48×64) is the machine-wall texture; that window contains the
  pack's lamp column, which is why the wall reads as a row of condenser windows.
* `parallax/w1_sky.png` (×2) · `w2_far.png` (×1) · `w3_near.png` (×2) — the three parallax
  depth layers (sky+skyline / far silhouette / near city block). Integer nearest scales only.
* `props/*` — room dressing (control boxes, antenna, monitor faces) plus the hanging neon
  banners in the foreground frame: one orange banner is the only warm surface in the whole
  district; everything else stays in the pack's indigo/slate/cyan family.

## Palette rule (do not break)

Base = pack indigo/slate (`#190c50` sky, `#050644` far, `#131739` near, `#082433..#084e61`
metal). Accents = pack cyan (`#084e61`, `#0e6167`, monitor `#1691a2`) and pack lamp green
(`#255c4b`, `#a1e198`). The **only** warm values in code are `FURNACE` (kiln red) and the one
orange banner; everything hand-drawn in the painter/backdrop was re-graded to the cool family
so the machines, the props and the surface are one material story.

## Downloads verified

Signature + IHDR + dimensions were checked for every deployed file, and Godot imported all of
them (`.import` files present next to each PNG).
