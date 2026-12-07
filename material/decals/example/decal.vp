#version 140

in highp vec4 position; // <1>
in mediump vec2 texcoord0;
in mediump vec3 normal; // <2>
in mediump vec4 bone_weights; // <3>
in mediump vec4 bone_indices;
in highp vec4 animation_data;
in highp mat4 mtx_world; // <4>

uniform vs_uniforms {
    highp mat4 view_proj; // <5>
    highp mat4 model_to_projector; // <6>
};
out mediump vec2 skin_uv; // <7>
out mediump vec3 projector_position; // <8>
out mediump float facing; // <9>

#include "/builtins/materials/skinning.glsl" // <10>

void main() {
    skin_uv = texcoord0;
    projector_position = (model_to_projector * vec4(position.xyz, 1.0)).xyz; // <11>
    facing = (mat3(model_to_projector) * normal).z; // <12>

    vec4 animated_position = get_skinned_position(position); // <13>
    gl_Position = view_proj * mtx_world * animated_position; // <14>
}

/*
1. Vertex position in the rest pose, in model space.
2. The direction perpendicular to the surface.
3. Bone weights give each bone's influence on the vertex. Bone indices identify
   those bones. Animation data lets Defold find the current skeleton pose.
4. Place the model in the scene.
5. Transform points from the scene to the camera view.
6. The script sets the stamp's position and direction relative to the model.
7. Pass the model's texture coordinates to decal.fp to read the skin.
8. Pass the position relative to the stamp's center to decal.fp.
9. A value near 1 means the surface faces directly toward the stamp.
10. Defold's built-in functions animate vertices with the skeleton.
11. Calculate the logo's position on the stationary model. The value 1 includes
    translation. When the hand moves, the vertex keeps its place on the logo.
12. Rotate the surface direction and read its Z component.
13. Move the vertex with the current bone pose.
14. Draw the animated vertex at its position on screen.
*/
