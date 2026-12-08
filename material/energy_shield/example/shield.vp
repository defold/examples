#version 140

in highp vec4 position;
in mediump vec3 normal;
in highp mat4 mtx_world;
in mediump mat4 mtx_normal;

in mediump vec4 shield_color; // <1>
in mediump vec4 damage_color;
in mediump vec4 shield_state;

uniform shield_vp
{
    highp mat4 mtx_view;
    highp mat4 mtx_proj;
};

out highp vec3 var_local_position;
out highp vec3 var_view_position;
out mediump vec3 var_view_normal;
out mediump vec3 var_color;
out mediump vec2 var_dissolve;

void main()
{
    vec4 world_position = mtx_world * vec4(position.xyz, 1.0); // <2>
    vec4 view_position = mtx_view * world_position;

    var_local_position = position.xyz; // <3>
    var_view_position = view_position.xyz;

    var_view_normal = normalize((mtx_normal * vec4(normal, 0.0)).xyz); // <4>
    var_color = mix(damage_color.rgb, shield_color.rgb, clamp(shield_state.y, 0.0, 1.0)); // <5>
    var_dissolve = shield_state.xz; // <6>

    gl_Position = mtx_proj * view_position; // <7>
}

/*
1. Read the healthy color, damaged color and current state for this shield instance.
2. Place the sphere in the scene, then express its position relative to the camera.
3. Use the original sphere coordinates to keep the grid and rings attached to its surface.
4. Transform the surface normal into camera space for the glowing rim.
5. Use life to mix the damaged and healthy colors. Every point on the shell uses this same color.
6. Pass the reveal amount and pattern offset to the fragment shader.
7. Project the sphere onto the screen.
*/
