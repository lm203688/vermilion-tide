# Game Design Document — Hidden Ones: The Vermilion Tide

## 1. Concept

A single-player, offline, premium story puzzle for iPhone and iPad. The player is colour restorer Vesper Lyle, returning to the Ossory Colour Works on Mowbray Spit on the storm night of 1 February 1929. The puzzle is a colour-flood game on 7×7 pigment vats: the top-left connected same-colour region is the flooded tide; tapping one of five pigment vials recolours the whole tide and swallows every touching cell of that colour. Each restored vat releases a piece of a six-chapter mystery about a tunnel sealed in 1909, forty-eight dead workers, a fire in 1922 blamed on Vesper's father, and a master colourman hidden below the works for seven years.

## 2. Core rules

- Board: 7×7 grid, 49 cells, each an integer pigment index `0..4` — vermilion, saffron, verdigris, indigo, bone. The flooded region is the orthogonal connected component of the top-left cell (index 0) containing all cells of the same pigment.
- Flood move: `pick_color(c)` with `c != current_color` recolours every flooded cell to `c`, then recomputes the flooded component; any touching cells of colour `c`, and chains behind them, are swallowed. The board is unified when `flooded.size() == 49`.
- Free no-ops: picking the tide's current colour returns `{result: "same"}`; picking an out-of-range index returns `{result: "invalid"}`; neither changes the board, history or move count. Picking a pigment absent from the board is allowed but swallows nothing; it still counts as a flood.
- Rewind: every move pushes `{board, moves, score, combo, last_color}`. `rewind()` pops one snapshot and decrements lifetime moves; `reset_scene()` restores the vat to its initial board and removes current-vat moves from lifetime totals. Both are refused once the vat is complete.
- Par / Clean Mix: `par` is the minimum number of floods from the initial board to any unified board, computed at generation time by breadth-first search. Finishing with `moves <= par` sets `clean_align`, increments `clean_count`, and awards `100 + par × 12`; finishing later awards 100. `par` is a target, never a gate.
- Hint: free and unlimited. BFS starts from the current board, explores every boundary pigment from the flooded region, and returns `{color, steps, source}` for the shortest route; `steps` is the exact remaining optimum. If already unified it returns `source="complete"`. The tray rings the hinted vial; the board haloes the tide's corner in the same pigment.
- Content: 24 fixed vats in six chapters of four. Par sequence is `[3,4,4,5,5,5,6,6,6,6,7,7,7,7,8,8,8,8,8,9,8,9,9,9]` (total 162). The first seven vats use four pigments; vat 8 onward use all five. `tools/gen_levels.py` (seed `20261220`) constructs each grid from random flood sequences, verifies with BFS that the target par is the true optimum, rejects any proof that repeats a pigment or makes a non-growing flood, and writes `tools/levels.json` and `scripts/level_data.gd`; rerunning reproduces both byte-for-byte.
- Chapter loop: every fourth vat completes the chapter. The player chooses `print` (put the record into the light) or `seal` (let the water or the Trust keep it). After six chapters, `print_count() >= 4` yields **PRINT THE VERMILION**; otherwise **DROWN THE REGISTER**.
- Stuck recovery: zero-growth floods are legal, never punished, and always reversible. From any state HINT, UNDO or RESTART VAT guarantees a finite shortest route back to a unified vat.

## 3. Story and cast

Candlemas night, 1929. In 1909 the Harbour Trust closed the Ossory tunnel sluice during a collapse and sealed forty-eight night-shift workers behind it; the inquest recorded an abandoned working. A dye works was built on the sealed mouth. Every Candlemas, when the surge floods the old culverts, a vermilion tide seeps into the lowest vats. In 1922 colourman Ewan Lyle found the tunnel alive during the Madder Shed fire and died opening the sluice gate; Corinne Ashby, sister of the nineteen-year-old Nell who died on the cellar stair, signed the Trust's statement blaming Ewan's lamp. The Trust's receiver Lucian Vane buried the report. Ambrose Tull, who wrote the true water level into the Vermilion Register in lightfast dyes across twenty-four vats, was declared drowned and has lived in the cistern for seven years. Vesper returns with a postcard painted in the register's red.

- **Vesper Lyle** — colour restorer, 29, Ewan's daughter. Learned pigment in the works, restored church ceilings for seven years, and chooses whether the record is printed or drowned.
- **Ambrose Tull** — master colourman, 63, officially lost in the 1922 fire. Invented Tull Vermilion and the register; lives below the works in the old cistern.
- **Corinne Ashby** — forewoman, 41, Nell's sister. Signed the false statement in 1922 so the widows would be paid, and has kept the gate, the keys and that signature since.
- **Lucian Vane** — receiver for the Harbour Trust, 46. Pays the widows on time, wants the Spit drained and sold for a deep-water dock, and ends every road through the tunnel mystery at his signature.

Chapters:

1. **The Oyster Gate** — 11:40 p.m., Candlemas surge. A red coat that rain refuses to fade; the gatehouse vat. Choice: PRINT THE FIRST LEAF (`print`) or SEAL THE FIRST VAT (`seal`).
2. **The Madder Shed** — 12:25 a.m. A blackened shed, a charred cost book, Ewan's name in living ink, the receiver's card. Choice: PRESS THE CHARRED PAGE or BURY THE ASHES.
3. **The Drying Lofts** — 1:10 a.m. A mile of cloth on the long line, Nell's apron, Corinne's signature. Choice: PIN IT TO THE LINE or FOLD IT INTO THE SHROUD.
4. **The Colour Vault** — 2:00 a.m. Amber glass, the speaking tube, the Vermilion Register. Choice: TURN THE VAULT PRESS or LOCK THE REGISTER.
5. **The Cistern** — 3:15 a.m. Seven years below the works, the dead lock, the sluice order, forty-eight names. Choice: READ IT INTO THE TUBE or PASS IT HAND TO HAND.
6. **The Vermilion Tide** — 4:38 a.m., high water at 4:50. The last vat and the great press. Choice: PRESS THE VERMILION or DROWN THE REGISTER.

Endings:

- **PRINT THE VERMILION** — "Let the tide be read." Vesper pulls the press instead of the sluice; the register prints across every sheet in the drying lofts; Corinne reads Nell's name and her own lie; Ambrose walks into the dawn; Ewan is named a rescuer; the works reopens as a public colour press.
- **DROWN THE REGISTER** — "The vats keep what the river knows." Vesper opens the vault sluice and lets the surge take the pages; the Trust finds a clean works and pays every widow; Ambrose keeps one stolen leaf; the Spit survives a winter it could not have survived on the truth, and the vermilion tide returns every Candlemas.

## 4. Art direction

- **SceneView** (136 logical px tall): six chapter motifs — oyster-encrusted gate, black madder shed, drying lofts with a mile of cloth, vault of amber jars, brick cistern with dark water, vermilion tide at the sluice — tinted per chapter. Four paper-cut portraits: Vesper (auburn hair, work coat), Ambrose (white hair, dye-stained apron), Corinne (headscarf, forewoman coat), Lucian (black hat, Trust overcoat).
- **BoardView**: a cast-iron and brass dye vat holding a 7×7 grid of glossy pigment cells; flooded cells glow and carry a gold outline; swallowed cells pop and throw pigment sparks; a soft halo sits on the tide corner.
- **TrayView**: five glass vials on a brass shelf — vermilion, saffron, verdigris, indigo, bone — with stoppers, liquid highlights and pigment names; the hinted vial wears a pulsing gold ring.
- **Backdrop**: storm-night Mowbray Spit — blood moon with halo, dye-works chimneys and sawtooth sheds, sluice gate, red tide streaming into the river, rain and ember sparks, tinted per chapter.
- **CrestView**: five colour arcs spiralling into a vermilion basin.
- **Icon**: 1024 px blood moon over the Ossory Colour Works chimneys and sluice, a great pigment basin with five colour ribbons spiralling into vermilion, wordmark `HIDDEN ONES / THE VERMILION TIDE / THE RIVER REMEMBERS IN RED`.

## 5. Experience principles

- **Glanceable state:** every cell, the flooded tide, the five pigments, par and the current flood count are visible at once. Recognition replaces recall; nothing is hidden behind a menu during a move.
- **Fast first win:** the first vat starts with a 29-cell tide and par 3, so the opening flood visibly swallows much of the board. Each swallowed cell pops and sparks; the info line names the number swallowed and the distance to par.
- **Goal gradient and endowed progress:** the goal strip carries `TIDE x / 49`, `FLOODS n` and `PAR p`; a miniature 7×7 tide map fills in as the board is swallowed. Early vats open with large existing tides, giving visible endowment before the first move.
- **Zeigarnik pull:** `TIDE x / 49` and per-vat par leave a concrete unfinished count in view; the tray's hint ring turns the next optimal move into a single ringed target.
- **Competence without punishment:** no timer, no move limit, no fail state; same-colour and absent-pigment taps cost nothing; UNDO and RESTART are free; HINT always shows a provably shortest route. Challenge is the optional CLEAN MIX at par, never a gate.
- **Reward every move:** every growing flood triggers pigment sparks, a combo streak readout in the info line, and a set sound; completing a vat plays a fuller chord and releases an authored aftermath sentence. Rewards are earned by real progress, not chance.
- **Narrative tension and release:** each chapter alternates vat play (focused, low-stakes) with dialogue and a moral choice (high-stakes), and the choice's consequences are reflected in the outro and ending. Choices count toward the ending without revealing it until the final pages.
- **Loss aversion on the record:** chapter outros show `Printed the register n times so far · 4 needed for the print ending`, making the unrecovered truth feel like something that can be lost if not acted on.

## 6. Screen flow

Title (crest, CTA, How to Play, Characters, Settings) → chapter intro → game screen with story scene + dialogue strip + goal strip with tide map + 7×7 vat + five-vial tray + free info line → vat restored overlay (name, CLEAN MIX or par comparison, aftermath line, next vat) → after every fourth vat choice overlay → chapter outro → next chapter intro or ending overlay → title. MENU offers Resume, Restart This Vat, Restart Chapter, Characters, Settings, How to Play and Save & Return to Title. Progress auto-saves to local JSON after floods and choices; corrupt payloads sanitise to safe defaults silently.

## 7. Technical

- Godot 4.8, GL Compatibility renderer, iOS export preset, bundle `com.lixing.hiddenones.vermiliontide`, min iOS 16.0, team `98KA35Y747`; archived with Xcode 27 / iOS 27 SDK.
- `scripts/flood_state.gd` is pure RefCounted logic; `scripts/main.gd` is the single UI flow; backdrop, crest, scene, board and tray views are self-contained Controls.
- `tests/test_rules.gd` (2,119 checks) and `tests/test_playthrough.gd` (406 checks) run headless in CI alongside the deterministic level-generator diff, three screenshot resolutions and store-image composition.