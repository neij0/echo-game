shader_type spatial;
// Players and creatures: a dark body with a glowing rim, and for a model's
// glowing parts (core, tips, trims, blade) a glow of their own. Writing ALPHA
// puts them in the transparent pass, so the sonar edge pass (which only reads
// the opaque depth buffer) never outlines them.
render_mode depth_draw_always, cull_back;

#include "character_surface.gdshaderinc"
