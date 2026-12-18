# Hidden Ones: The Vermilion Tide

Godot 4.8 game **Hidden Ones G20 — The Vermilion Tide**, a story-rich 7×7 colour-flood mystery for iOS (iPhone/iPad): six chapters, 24 pigment vats, four named characters, two endings.

Candlemas night, 1929. A storm surge is climbing the culverts beneath the Ossory Colour Works on Mowbray Spit when colour restorer Vesper Lyle returns with a postcard painted in a red no living vat can make. Each of the 24 pigment vats is a seven-by-seven grid of five colours. Tap a pigment vial, let the flooded tide swallow every cell it touches, and unify all 49 cells to restore the vat. Every restored vat uncovers what the Harbour Trust buried in 1909 and blamed on her father in 1922: a sealed tunnel, forty-eight names, a sister's signature, and a master colourman officially dead for seven years.

## Run locally

Requires Godot 4.8 (standard build). Open the folder in Godot or run headless:

```bash
godot --headless --path . --import
godot --headless --path . -s res://tests/test_rules.gd
godot --headless --fixed-fps 60 --path . -s res://tests/test_playthrough.gd
```

Screenshots (needs Xvfb on Linux):

```bash
DECK_SHOT_DIR=$PWD/shots xvfb-run -a -s "-screen 0 720x1280x24" godot --path . --resolution 720x1280 --rendering-driver opengl3 --audio-driver Dummy -s res://scripts/capture_shots.gd
DECK_SHOT_DIR=$PWD/shots-tall xvfb-run -a -s "-screen 0 1320x2868x24" godot --path . --resolution 1320x2868 --rendering-driver opengl3 --audio-driver Dummy -s res://scripts/capture_shots.gd
DECK_SHOT_DIR=$PWD/shots-ipad xvfb-run -a -s "-screen 0 2100x2800x24" godot --path . --resolution 2064x2752 --rendering-driver opengl3 --audio-driver Dummy -s res://scripts/capture_shots.gd
python3 tools/make_store_shots.py shots-tall shots-ipad store
```

## How to play

- Each vat is a 7×7 grid (49 cells) of five pigments: vermilion, saffron, verdigris, indigo and bone. The top-left corner and every same-colour cell orthogonally connected to it form the flooded tide, outlined in gold.
- Tap one of the five glass vials beneath the vat. The whole tide turns to that pigment and swallows every touching cell of the same colour, recursively. Unify all 49 cells into one colour to restore the vat.
- Tapping the tide's current colour, or a pigment not present in the vat, is a free no-op: it only flashes the vial and explains itself in the info line. It never costs a flood.
- Each vat lists its **PAR** — the fewest floods that can unify it. Finish with `moves <= par` for a **CLEAN MIX** and a score of `100 + par × 12`; any later finish restores the vat and scores 100.
- **HINT** is free and unlimited. It runs an exact breadth-first search from the current board to the nearest unified board and rings the next pigment on that shortest route; it also reports the exact remaining floods. **UNDO** rewinds one flood for free; **RESTART VAT** resets the current vat from MENU. There is no timer, move limit, energy, or fail state.
- 24 fixed vats form six chapters of four. Par rises from 3 in Chapter I to 9 in Chapter VI (`3,4,4,5,5,5,6,6,6,6,7,7,7,7,8,8,8,8,8,9,8,9,9,9`, total 162). Early vats use four pigments; from vat 8 onward all five are in play. Every stored proof is exactly `par` floods, never repeats a pigment, and every proof flood swallows at least one new cell.
- Every fourth vat closes a chapter with a two-way story choice: `print` (put the record into the light) or `seal` (let the water or the Trust keep it). Four or more `print` choices out of six give **PRINT THE VERMILION**; otherwise **DROWN THE REGISTER**.
- **CHARACTERS** introduces Vesper Lyle, Ambrose Tull, Corinne Ashby and Lucian Vane; biographies unlock as the story reaches them. **SETTINGS** offers Reduce Motion, High Contrast, Large Text and Sound.

## Project layout

- `scripts/data.gd` — content: six chapters, 24 pigment-vat names, per-vat dialogue/aftermath lines, cast, four character biographies, two endings and store copy.
- `scripts/level_data.gd` — generated constants for 24 vats (grid, par, proof solution).
- `scripts/flood_state.gd` — pure RefCounted rules: recursive flood fill, pigment pick with free no-ops, rewind/restart, exact BFS hint, clean-mix scoring, chapter choices, endings, serialization and sanitising.
- `scripts/meta_state.gd` — JSON local save: comfort settings, progress, met characters and endings.
- `scripts/board_view.gd` — procedural 7×7 pigment vat: glass cells, gold-flooded tide outline, pop and spark animations on swallowed cells, hint halo, deny shake, mini chapter tint.
- `scripts/tray_view.gd` — the five glass pigment vials beneath the vat with brass stoppers, colour names, hint ring and hover states.
- `scripts/backdrop_view.gd` / `scripts/crest_view.gd` — storm-night Mowbray Spit: blood moon, dye-works chimneys, sluice gate, red tide and rain backdrop; five-colour basin-title crest.
- `scripts/scene_view.gd` — six procedural chapter motifs (oyster gate, madder shed, drying lofts, colour vault, cistern, vermilion tide) and four paper-cut portraits: Vesper (auburn hair, work coat), Ambrose (white hair, dye-stained hands), Corinne (headscarf, forewoman's coat), Lucian (black hat, Trust overcoat).
- `scripts/main.gd` — title, game, story overlays, chapter intros/outros, choices, ending, stuck recovery, settings, audio and pointer UI.
- `scripts/capture_shots.gd` — deterministic 17-shot capture lane for phone, tall iPhone and iPad.
- `tests/test_rules.gd` — 2,119 checks covering content, level shapes, flood mechanics, free no-ops, rewind/reset, initial and mid-game BFS hints, all 24 proof playthroughs, chapter progression, both endings, save/load corruption and meta persistence.
- `tests/test_playthrough.gd` — 406 checks driving the real Main scene through title, overlays, all 24 vats, free hint/undo/restart/stuck recovery, both endings, continue, restart chapter and settings.
- `tools/gen_levels.py` / `tools/gen_assets.py` / `tools/make_store_shots.py` — deterministic level generation (seed 20261220), 1024 icon + 11 WAV sound synthesis, and App Store screenshot composition (6 iPhone 1320×2868 + 6 iPad 2064×2752).

## Business shape

English only, iPhone/iPad, iOS 16+. One-time purchase at $3.99; no ads, in-app purchases, subscriptions, accounts or network. App Store availability excludes mainland China while keeping Hong Kong, Macao, Taiwan and the rest of the world. Progress stays on-device. Built with Xcode 27 / iOS 27 SDK.

## Pages

- Landing page: https://lm203688.github.io/vermilion-tide/
- Privacy: https://lm203688.github.io/vermilion-tide/privacy.html
- Support: https://lm203688.github.io/vermilion-tide/support.html