#version 140

in mediump vec2 skin_uv;
in mediump vec3 projector_position; // <1>
in mediump float facing; // <2>
uniform sampler2D skin_texture;
uniform sampler2D logo_texture;
out vec4 color;

const float LOGO_WIDTH = 0.5; // <3>

void main() {
    color = texture(skin_texture, skin_uv); // <4>
    vec3 offset = abs(projector_position);
    if (max(offset.x, offset.y) > LOGO_WIDTH * 0.5 || offset.z > 1.0 || facing < 0.15) { // <5>
        return;
    }
    vec2 uv = projector_position.xy / LOGO_WIDTH + 0.5; // <6>
    vec4 logo = texture(logo_texture, uv);
    color.rgb = logo.rgb + color.rgb * (1.0 - logo.a); // <7>
}

/*
1. The surface point's position relative to the stamp.
2. How directly the surface faces the stamp.
3. The logo's width and height in model units.
4. Start with the character's skin color at this point.
5. Keep the skin color outside the stamp or where the surface turns away.
6. Map the stamp to image coordinates from 0 to 1. Its center maps to (0.5, 0.5).
7. The logo's RGB already includes its opacity. Add the skin color in proportion
   to how much shows through the logo.
*/
