# AGENT.md — Vita Bandet 2027 (`philipsen/vitabandet-site`)

Use this when creating or publishing a daily log from the trail. Planning notes stay in the private repository. This repository is the public site only.

## 1. Project Overview

- **Purpose:** Public static expedition blog for a winter ski traverse of Sweden's White Ribbon (*Vita Bandet*): Grövelsjön → Treriksröset (5 Feb – 19 Apr 2027).
- **Live URL:** `https://vitabandet.maak-t.com` (`baseURL` in `config/_default/hugo.toml`, `static/CNAME`).
- **Repository:** `https://github.com/philipsen/vitabandet-site` (public). Planning notes live in [`philipsen/VitaBandet`](https://github.com/philipsen/VitaBandet). The tablet may keep a read-only clone of that repo for offline reading (`./scripts/browse.sh`). Do not push it from the tablet, and do not copy those notes into this site.
- **Static site generator:** Hugo Extended (`>= 0.162.0`). GitHub Actions builds with Hugo Extended `0.166.0`. Go modules (`go.mod`, Go `1.22`).
- **Theme and modules** (pins in `go.mod` — do not bump them unless asked):
  - `github.com/nunocoracao/blowfish/v3` `v3.12.0`
  - `github.com/ravelzh/hugo-gpx-module` `v1.5.8` — Leaflet maps, D3 elevation profiles, distance/elevation stats, layer switching, and GPX downloads. Leaflet, D3, and the module SCSS are module resources, so `hugo server` can build offline after `hugo mod get` has been run once.
- **Map default:** `config/_default/params.toml` sets `[gpx] defaultLayer = "winter"`. A daily shortcode does not need `default-layer`.
- **Deployment:** GitHub Pages via `.github/workflows/hugo.yml` on every push to `main`.

## 2. Repository Structure and Content Conventions

- **Daily log page bundles:** `content/posts/YYYY-MM-DD-day-NN/`
  - `index.md` — daily post content and frontmatter.
  - `day.gpx` — optional daily GPS track in the same bundle folder.
  - `photo-01.jpg`, `photo-02.jpg`, ... — compressed images (`<= 1200px`, JPEG quality `80`, EXIF stripped) in the same bundle folder. Reference each one from `index.md` (`![photo-01](photo-01.jpg)`). Files that sit in the bundle and are not linked do not appear in the post.
- **Standalone pages:** `content/*.md` (for example `ritsem-abisko.md`).
- **Local staging directory:** `inbox/` (gitignored). On the tablet this is the drop-box for raw `.gpx` files and camera photos before `./day.sh`. Never commit `inbox/` or raw camera files.
- **Helper scripts (repo root):**
  - `day.sh` — reads `inbox/`, compresses images with ImageMagick (`magick`), creates `content/posts/YYYY-MM-DD-day-NN/index.md`, moves the first track to `day.gpx`, and includes `{{< gpx-map file="day.gpx" >}}` when that file exists.
  - `push.sh` — stages, commits, and pushes the current `main` branch to `origin`.

### Daily post template (`index.md`)

```markdown
---
title: "Day 1 — Klacken"
date: 2027-02-10
draft: false
---

**Planned:** Klacken  
**Actual:**  
**Weather:**  

{{< gpx-map file="day.gpx" >}}

![photo-01](photo-01.jpg)

What happened today.
```

Leave the map shortcode commented out when the bundle has no `day.gpx`. `day.sh` does that. Fill in kilometres, actual route, and weather in the editor. Do not invent those.

## 3. Field Hardware and Offline Tablet Environment

The site is authored and published in the field on a low-power, offline-first Android setup:

- **Tablet:** Samsung Galaxy Tab A11 (Wi-Fi, 8GB RAM / 128GB + microSD for offline maps). No cellular modem. Battery-constrained (5,100 mAh / ~19 Wh).
- **Navigation and track devices:**
  - **Garmin inReach Mini 2 (on loan):** The inReach unit. The GPSMAP 66i stays home and is not the track source. Sync via Bluetooth to Garmin Explore (offline-capable), or copy over USB-C OTG (`Garmin/GPX/` or `Garmin/Activities/`).
  - **Suunto Vertical 2:** Wrist tracker. The Suunto app needs internet to export `.gpx` / `.fit` from the cloud, so those tracks are batch-exported only on hut Wi-Fi. Do not block a daily post on a Suunto export.
  - **Offline maps:** Topo GPS (Swedish *Fjällkartan* raster, plus static map-image export), OsmAnd (vector maps and elevation), CalTopo (slope-angle shading).
- **Android software (F-Droid):**
  - **Termux:** ARM64 shell with `git`, `openssh`, `hugo`, `golang`, and `imagemagick`. Blowfish and `hugo-gpx-module` are pre-cached with `hugo mod get` so `hugo server` at `http://localhost:1313` works offline.
  - **Markor:** Offline Markdown editor for `index.md`.
  - **Material Files:** Exposes Termux directories (`~/vitabandet-site/inbox` and `content/posts`) to the Android share sheet and USB drives.

## 4. Field Publishing Workflow

1. **Acquire the track and media (offline, in the tent):**
   - Export the daily `.gpx` from Garmin Explore, or copy it by USB-C from the inReach Mini 2, into `~/vitabandet-site/inbox/`.
   - Copy the day's photos (and any Topo GPS map images) into `~/vitabandet-site/inbox/`.
2. **Generate the bundle (offline, Termux):**

   ```bash
   cd ~/vitabandet-site
   ./day.sh <day_number> "<Stage Title>" [YYYY-MM-DD]
   ```

   Example: `./day.sh 1 "Klacken" 2027-02-10` creates `content/posts/2027-02-10-day-01/`.
3. **Edit and preview (offline):**
   - Edit `content/posts/YYYY-MM-DD-day-NN/index.md` in Markor.
   - Optional: `hugo server` at `http://localhost:1313`. Stop it with Ctrl+C as soon as the preview is checked. The server keeps the radio and CPU awake.
4. **Sync at a hut (weak Wi-Fi or a short 4G window):**

   ```bash
   cd ~/vitabandet-site
   ./push.sh "Days X-Y"
   ```

   That commits and pushes `main`. GitHub Actions rebuilds the site. Wait for the Action before assuming the live page updated.

## 5. Rules for Agents Editing This Repo

1. **Do not add `layouts/shortcodes/gpx-map.html`.** The map shortcode comes from `hugo-gpx-module`. The old local copy is `layouts/shortcodes/gpx-map.html.bak` and must stay unused. A live local file shadows the module and breaks the build (`toCSS: no Resource provided`). Upgrade the map module only by changing the pin in `go.mod`.
2. **Keep pushes small.** Images under `content/posts/` stay compressed (`<= 1200px`, JPEG quality `~80`, EXIF stripped). Pushes go over weak hut or satellite links. Never commit raw camera files, and never commit `inbox/`.
3. **Keep offline preview working.** Do not add CDN scripts, stylesheets, or fonts that `hugo server` must fetch at build time. Map tiles (`outdoor.tiles.freemap.sk`) load in the browser when a connection exists. The HTML still builds without them.
4. **Stay compatible with `day.sh`.** Frontmatter keys (`title`, `date`, `draft`), bundle names (`YYYY-MM-DD-day-NN`), and the shortcode `{{< gpx-map file="day.gpx" >}}` are what `day.sh` writes. Change those in the script and in this file together.
5. **Publish only the public log.** Do not copy private planning notes, resupply lists, or companion contact details into `content/`. `draft: false` is what goes live on the next push to `main`.
