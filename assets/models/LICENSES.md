# Asset licences

Every model, texture or animation that is not drawn in code is listed here, with a
`LICENSE.md` beside it (source URL, author, licence, date, changes).

| Asset | Path | Source | Licence |
|---|---|---|---|
| Dense Sand (texture) | `assets/textures/ocean/dense_sand/` | Poly Haven, Dimitrios Savva | CC0 1.0 |
| Rock Face (texture) | `assets/textures/ocean/rock_face/` | Poly Haven, Greg Zaal / Dario Barresi | CC0 1.0 |
| Particle sprites (4 of 80) | `assets/textures/particles/` | Kenney Particle Pack, Kenney Vleugels (the author's own upload on OpenGameArt; see the folder's `LICENSE.md`) | CC0 1.0 |
| Fuzz strand map (the Echo's skin) | `assets/textures/skin/fuzz_strands.png` | computed by `tools/make_fuzz_strands.py` (no picture is read) | the project's own |
| Ocean rock kit (18 pieces from 13 scanned rocks) | `assets/models/rocks/ocean/ocean_rock_kit.glb` | Poly Haven: Boulder 01, Coast Rocks 05, Rock 07, Rock 09, Rock Face 01 / 02, Rock Moss Set 01, Namaqualand Boulder 03 / 04 / 05 / 06, Namaqualand Boulders 01, Namaqualand Stones 01 (see the folder's `LICENSE.md`) | CC0 1.0 |
| Ocean rock kit blockout (18 models, not used by the game) | `assets/models/rocks/ocean/ocean_rock_kit_blockout.glb` | made by `tools/blender/make_rock_kit.py` | the project's own |
| Character blockouts (Echo and Guardian: final + 3 first variants each) | `assets/models/characters/blockout/` | made by `tools/blender/make_character_blockouts.py` | the project's own |

Mixamo downloads (the rig and animations of the Guardian, later) go in
`assets/models/characters/mixamo/` and stay out of the repository (see its `README.md`).

**Blockouts**: every model named `*_blockout` is a placeholder made to choose a silhouette,
not final art, and is replaced by the final model later. Shapes designed by an AI assistant
are blockouts by definition (the no-AI-art rule): they never ship.
