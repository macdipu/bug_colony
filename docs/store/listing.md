# Play Store listing (draft)

Status: ready for the Play Console except the real-phone screenshots
(task M8.3). Limits: title 30 characters,
short description 80, full description 4000.

## Title
Bug Colony

## Short description
Dig tunnels, grow your ant colony and keep the queen safe. Fully offline.

## Full description
Lead a tiny ant colony from its first tunnel to a thriving underground city.

DIG AND BUILD
Mark where to dig and your workers carve the tunnels. Build storage rooms,
nurseries, barracks and a royal chamber for your queen.

WORKERS THAT THINK FOR THEMSELVES
You set the priorities: gather, build, raise brood or defend. The ants
decide who does what. Organize the colony, don't micromanage it.

GROW THE COLONY
Food feeds the queen, eggs become larvae, and fed larvae spin cocoons
and hatch as new workers. Balance food, wood, leaves and amber to keep
growth going.

COLONY PULSE
Send a pulse through the nest to boost your workers and see which rooms
are cut off, which digs can't be reached and who is idle.

DEFEND THE NEST
A hungry spider is hunting your queen. Send defenders, build barracks and
drive it off.

15 HANDCRAFTED LEVELS
Three chapters: the Backyard, the Mushroom Forest and the Rocky
Underground. Earn stars, collect amber and spend it on colony upgrades.

PLAY ANYWHERE
No account, no internet needed. Every level can be finished without
paying. The game has no ads.

## Store contact
- Developer name: Chowdhury eLab
- Contact email: c.dipu0@gmail.com (public on the store page)
- Privacy policy: https://macdipu.github.io/bug_colony/privacy.html
  (GitHub Pages from `/docs` on `main`; source text in
  `docs/store/privacy_policy.md`). Live only after the repo is pushed and
  Pages is turned on: repo Settings, Pages, Deploy from a branch, `main`,
  `/docs`. Free Pages needs a public repo.

## Category and tags
Category: Strategy (alternative: Simulation). Tags: colony, ants, casual
strategy, offline.

## Content rating notes
Mild cartoon insect conflict (defenders drive a spider away; no blood).
No user interaction, no data sharing, no purchases, no ads in this
version.

## Data safety form
No data collected, no data shared. Progress is stored only on the device.

## Graphics checklist
- [x] App icon 512 x 512: scale `assets/branding/icon_1024.png`
- [x] Feature graphic 1024 x 500: `assets/branding/feature_graphic.png` (tool/branding/render_feature.py)
- [x] Phone screenshots, landscape, 5 taken from the emulator 2026-12-12, retaken 2026-12-19 at 1920x1080 (16:9, as Play requires; the Pixel AVD gave 2992x1344, over 2:1) on the low-end AVD with gesture navigation (docs/store/screenshots, `bash scripts/store_shots.sh`); retake on a real phone before release
