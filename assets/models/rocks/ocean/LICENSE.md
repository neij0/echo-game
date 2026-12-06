# Ocean rock kit

## `ocean_rock_kit.glb` — the kit the natural look uses

18 pieces made from **13 real scanned rocks from Poly Haven**
(<https://polyhaven.com>), all **CC0 1.0** (public domain): free for any use,
commercial included, no attribution required — the credits below are given
anyway. Downloaded: 2026-12-06.

| Piece(s) | Source asset | Page | Author(s) | Scan triangles |
|---|---|---|---|---|
| `rock_boulder_a` | Boulder 01 | <https://polyhaven.com/a/boulder_01> | Rico Cilliers | 123,976 |
| `rock_boulder_b` | Namaqualand Boulder 04 | <https://polyhaven.com/a/namaqualand_boulder_04> | Jenelle van Heerden | 110,746 |
| `rock_boulder_c` | Namaqualand Boulder 06 | <https://polyhaven.com/a/namaqualand_boulder_06> | Greg Zaal (photography), Jenelle van Heerden (modeling) | 204,584 |
| `rock_chunk_a` | Namaqualand Boulder 03 | <https://polyhaven.com/a/namaqualand_boulder_03> | Dario Barresi (photography), Jenelle van Heerden (modeling) | 121,546 |
| `rock_chunk_b` | Rock 07 | <https://polyhaven.com/a/rock_07> | Jenelle van Heerden | 27,830 |
| `rock_chunk_c`, `rock_chunk_d`, `rock_boulder_d` | Rock Moss Set 01 (3 of its 6 rocks) | <https://polyhaven.com/a/rock_moss_set_01> | Kless Gyzen | 63,127 |
| `rock_slab_a` | Namaqualand Boulder 05 | <https://polyhaven.com/a/namaqualand_boulder_05> | Dario Barresi (photography), Jenelle van Heerden (modeling) | 117,622 |
| `rock_slab_b` | Coast Rocks 05 | <https://polyhaven.com/a/coast_rocks_05> | Rob Tuytel | 1,446,981 |
| `rock_overhang_a` | Rock Face 02 | <https://polyhaven.com/a/rock_face_02> | Dario Barresi, Rico Cilliers (processing) | 29,566 |
| `rock_overhang_b` | Rock Face 01 | <https://polyhaven.com/a/rock_face_01> | Dario Barresi | 20,174 |
| `rock_rubble_a`, `rock_rubble_b` | Namaqualand Boulders 01 (both rocks) | <https://polyhaven.com/a/namaqualand_boulders_01> | Greg Zaal (photography), Jenelle van Heerden (modeling) | 76,590 |
| `rock_rubble_c` | Rock 09 | <https://polyhaven.com/a/rock_09> | Jenelle van Heerden | 23,280 |
| `rock_pebbles_a`, `rock_pebbles_b`, `rock_pebbles_c` | Namaqualand Stones 01 (3 of its 5 stones) | <https://polyhaven.com/a/namaqualand_stones_01> | Greg Zaal (photography), Jenelle van Heerden (modeling) | 106,602 |

**What was changed** (technical only, by `tools/blender/make_ocean_rock_kit.py`;
no shape was modelled, sculpted or generated):

- the loose parts of a scan that holds several rocks were separated, so each
  rock is its own piece (only the listed ones are kept);
- the split vertices of the glTF were welded, the mesh triangulated and
  reduced with a Decimate (collapse) modifier to 120-480 triangles per piece
  (5,881 in the kit), which keeps the silhouette and the big dents;
- UVs, vertex colours and materials were dropped (the kit carries no
  textures: `shaders/ocean_rock.gdshader` paints every piece in world space),
  shading set to auto-smooth at 34°;
- each piece was scaled **uniformly** (its real shape and proportions stay) to
  the reach the game's rock needs, stood on the middle of its base at the
  origin and sunk 0.06 units into the floor.

**Rebuild**:

```
python tools/fetch_rock_sources.py                      # downloads the scans (geometry only)
blender --background --python tools/blender/make_ocean_rock_kit.py -- assets/models/rocks/ocean/ocean_rock_kit.glb
```

The downloaded scans stay in `.cache/rock_sources/` (git-ignored): only the
reduced kit is in the repository.

## `ocean_rock_kit_blockout.glb` — not used by the game

- 18 pieces made for this project by `tools/blender/make_rock_kit.py`
  (Blender 5.2, run headless, seed 7) from nothing but that script.
- Licence: the project's own.
- Made: 2026-11-14. **Blockout only**: its shapes were designed by an AI
  assistant, so by the project's no-AI-art rule it may not ship. It is kept
  for comparison and for quick layout tests; the natural look uses the scanned
  kit above.
- Rebuild: `blender --background --python tools/blender/make_rock_kit.py -- assets/models/rocks/ocean/ocean_rock_kit_blockout.glb`
