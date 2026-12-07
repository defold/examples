#version 140

in mediump vec2 var_texcoord0; // <1>
in mediump vec4 var_color; // <2>

uniform mediump sampler2D texture_sampler; // <3>
uniform fs_uniforms
{
    mediump vec4 highlight; // <4>
    mediump vec4 damage_flash; // <5>
};

out vec4 out_fragColor; // <6>

void main()
{
    vec4 base = texture(texture_sampler, var_texcoord0) * var_color; // <7>
    vec3 damage_color = vec3(1.0, 0.08, 0.08) * base.a; // <8>
    vec3 color = mix(base.rgb, damage_color, damage_flash.x); // <9>
    float distance_to_highlight = abs(var_texcoord0.x - highlight.x); // <10>
    float shine = 1.0 - smoothstep(0.0, 0.15, distance_to_highlight); // <11>
    out_fragColor = vec4(mix(color, vec3(base.a), shine * 0.7), base.a); // <12>
}

/*
1. Receive the texture coordinates for this pixel.
2. Receive the node's premultiplied color.
3. Receive the node's texture, or white for an untextured box.
4. Receive the highlight position in the constant's x component.
5. Receive the damage flash strength in the constant's x component.
6. Declare the color written for this pixel.
7. Combine the texture and node color.
8. Set the red flash color and premultiply it by the pixel's alpha.
9. Blend between the base color and red using the flash strength.
10. Find this pixel's horizontal distance from the highlight.
11. Fade the shine to zero at a distance of 0.15.
12. Brighten the color near the highlight and keep the original alpha.
*/
