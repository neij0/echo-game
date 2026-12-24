shader_type spatial;
// The shared character surface (character.gdshader) with a soft skin on top: a
// pearl body under very short, fine fuzz (CharacterSkinStyle). A shader of its
// own, so every other surface (the other player, creatures, painted and
// glowing parts) keeps compiling to exactly what it was, at the same cost.
// The render mode, ALPHA and depth are those of character.gdshader.
render_mode depth_draw_always, cull_back;

#define SOFT_SKIN
#include "character_surface.gdshaderinc"
