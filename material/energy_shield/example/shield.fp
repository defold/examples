#version 140

#define MAX_HITS 6
#define PI 3.14159265

in highp vec3 var_local_position;
in highp vec3 var_view_position;
in mediump vec3 var_view_normal;
in mediump vec3 var_color;
in mediump vec2 var_dissolve; // <1>

out mediump vec4 out_fragColor;

uniform shield_constants
{
    highp vec4 time;
    mediump vec4 fresnel_settings; // <2>
    mediump vec4 hex_settings; // <3>
    mediump vec4 flow_settings; // <4>
    mediump vec4 dissolve_settings; // <5>
    mediump vec4 hit_settings; // <6>
    highp vec4 hits[MAX_HITS]; // <7>
};

// These defines are here only to make it easier to read and decode the meaning of the values in the vectors:
#define TIME_SECONDS (time.x)

#define DISSOLVE_REVEAL (var_dissolve.x)
#define DISSOLVE_PATTERN_OFFSET (var_dissolve.y)

#define FRESNEL_POWER (fresnel_settings.x)
#define FRESNEL_BRIGHTNESS (fresnel_settings.y)

#define HEX_SCALE (hex_settings.x)
#define HEX_BRIGHTNESS (hex_settings.y)
#define HEX_LINE_WIDTH (hex_settings.z)
#define HEX_FLICKER_STRENGTH (hex_settings.w)

#define FLOW_SCALE (flow_settings.x)
#define FLOW_SPEED (flow_settings.y)
#define FLOW_BRIGHTNESS (flow_settings.z)

#define DISSOLVE_SCALE (dissolve_settings.x)
#define DISSOLVE_EDGE_WIDTH (dissolve_settings.y)
#define DISSOLVE_EDGE_BRIGHTNESS (dissolve_settings.z)

#define RIPPLE_SPEED (hit_settings.x)
#define RIPPLE_WIDTH (hit_settings.y)
#define RIPPLE_LIFETIME (hit_settings.z)
#define RIPPLE_DISTORTION (hit_settings.w)

float hash_corner(vec3 corner) // <8>
{
    corner = fract(corner * 0.1031);
    corner += dot(corner, corner.yzx + 33.33);
    return fract((corner.x + corner.y) * corner.z);
}

float value_noise(vec3 sample_position) // <9>
{
    vec3 cell_origin = floor(sample_position);
    vec3 cell_fraction = fract(sample_position);
    vec3 blend_weight = cell_fraction * cell_fraction * (3.0 - 2.0 * cell_fraction);

    float near_lower = mix(hash_corner(cell_origin), hash_corner(cell_origin + vec3(1.0, 0.0, 0.0)), blend_weight.x);
    float near_upper = mix(hash_corner(cell_origin + vec3(0.0, 1.0, 0.0)), hash_corner(cell_origin + vec3(1.0, 1.0, 0.0)), blend_weight.x);
    float far_lower = mix(hash_corner(cell_origin + vec3(0.0, 0.0, 1.0)), hash_corner(cell_origin + vec3(1.0, 0.0, 1.0)), blend_weight.x);
    float far_upper = mix(hash_corner(cell_origin + vec3(0.0, 1.0, 1.0)), hash_corner(cell_origin + vec3(1.0, 1.0, 1.0)), blend_weight.x);

    return mix(mix(near_lower, near_upper, blend_weight.y), mix(far_lower, far_upper, blend_weight.y), blend_weight.z);
}

float hash_cell_id(vec2 cell_id)
{
    return fract(sin(dot(cell_id, vec2(127.1, 311.7))) * 43758.5453);
}

float hex_pattern(vec2 uv, out vec2 cell_id)
{
    const vec2 repeat_size = vec2(1.0, 1.7320508); // <10>
    vec2 grid_position = uv * HEX_SCALE;
    vec4 grid_centres = floor(vec4(grid_position, grid_position - vec2(0.5, 1.0)) / repeat_size.xyxy) + 0.5;
    vec4 centre_offsets = vec4(
        grid_position - grid_centres.xy * repeat_size,
        grid_position - (grid_centres.zw + 0.5) * repeat_size
    );

    bool use_first = dot(centre_offsets.xy, centre_offsets.xy) < dot(centre_offsets.zw, centre_offsets.zw); // <11>
    vec2 offset_from_centre = use_first ? centre_offsets.xy : centre_offsets.zw;
    cell_id = use_first ? grid_centres.xy : grid_centres.zw + 0.5;

    offset_from_centre = abs(offset_from_centre);
    float distance_from_centre = max(dot(offset_from_centre, repeat_size * 0.5), offset_from_centre.x);
    return smoothstep(0.5 - HEX_LINE_WIDTH, 0.5, distance_from_centre); // <12>
}

float cell_flicker(vec2 cell_id)
{
    float random_value = hash_cell_id(cell_id); // <13>
    float phase = random_value * PI * 2.0;
    float speed = 0.5 + random_value * 1.5;
    return smoothstep(0.6, 1.0, sin(TIME_SECONDS * 0.6 * speed + phase));
}

float hex_layer(vec3 local_position, out float flicker)
{
    vec3 axis_weights = abs(normalize(local_position));
    vec2 face_uv;

    if (axis_weights.x >= axis_weights.y && axis_weights.x >= axis_weights.z) { // <14>
        face_uv = local_position.yz;
    } else if (axis_weights.y >= axis_weights.z) {
        face_uv = local_position.xz;
    } else {
        face_uv = local_position.xy;
    }

    float dominance = max(axis_weights.x, max(axis_weights.y, axis_weights.z));
    float hex_fade = smoothstep(0.65, 0.85, dominance); // <15>

    vec2 cell_id;
    float hex_lines = hex_pattern(face_uv, cell_id);
    flicker = cell_flicker(cell_id) * hex_fade;
    return hex_lines * hex_fade;
}

float fresnel_effect(vec3 view_normal, vec3 view_direction)
{
    float facing = max(dot(normalize(view_normal), view_direction), 0.0); // <16>
    return pow(1.0 - facing, FRESNEL_POWER) * FRESNEL_BRIGHTNESS;
}

float flow_noise(vec3 local_position)
{
    float flow_time = TIME_SECONDS * FLOW_SPEED;

    vec3 broad_offset = vec3(flow_time, flow_time * 0.61, -flow_time * 0.37); // <17>
    vec3 fine_offset = vec3(-flow_time * 0.43, flow_time * 0.83, flow_time * 0.29);
    float broad_noise = value_noise(local_position * FLOW_SCALE + broad_offset);
    float fine_noise = value_noise(local_position * FLOW_SCALE * 2.07 + fine_offset);
    float combined_noise = broad_noise * 0.6 + fine_noise * 0.4;

    return smoothstep(0.42, 0.78, combined_noise); // <18>
}

float dissolve_layer(vec3 local_position, out float bright_edge)
{
    float reveal = DISSOLVE_REVEAL;
    bright_edge = 0.0;
    if (reveal <= 0.0 || reveal >= 1.0) return reveal; // <19>

    vec3 variant_offset = DISSOLVE_PATTERN_OFFSET * vec3(13.7, 29.3, 47.1); // <20>
    float dissolve_noise = value_noise(
        local_position * DISSOLVE_SCALE
        + vec3(7.1, 2.3, 5.7)
        + variant_offset
    );
    float edge_width = max(DISSOLVE_EDGE_WIDTH, 0.001);
    float threshold = mix(-edge_width, 1.0 + 1.5 * edge_width, reveal); // <21>

    bright_edge = 1.0 - smoothstep(0.0, edge_width * 1.5, abs(dissolve_noise - threshold)); // <22>
    return smoothstep(0.0, edge_width, threshold - dissolve_noise);
}

float ripple_noise(vec3 surface_direction, float hit_age)
{
    return sin(dot(surface_direction, vec3(13.0, 17.0, 11.0)) + hit_age * 5.0) * RIPPLE_DISTORTION; // <23>
}

float hit_ripples(vec3 local_position)
{
    vec3 surface_direction = normalize(local_position);
    float combined_glow = 0.0;

    for (int slot = 0; slot < MAX_HITS; ++slot) {
        highp vec4 hit_data = hits[slot];
        highp vec3 contact_point = hit_data.xyz;
        highp float start_time = hit_data.w;
        highp float hit_age = TIME_SECONDS - start_time; // <24>

        if (contact_point != vec3(0.0) && hit_age >= 0.0 && hit_age < RIPPLE_LIFETIME) {
            vec3 hit_direction = normalize(contact_point);
            float angle_from_hit = acos(clamp(dot(surface_direction, hit_direction), -1.0, 1.0)); // <25>
            float ring_radius = hit_age * RIPPLE_SPEED; // <26>
            float distance_to_ring = abs(angle_from_hit + ripple_noise(surface_direction, hit_age) - ring_radius);
            float ring_glow = 1.0 - smoothstep(0.0, RIPPLE_WIDTH, distance_to_ring);

            float contact_glow = 1.0 - smoothstep(0.0, 0.2, angle_from_hit); // <27>
            contact_glow *= 1.0 - smoothstep(0.0, 0.28, hit_age);

            float lifetime_fade = 1.0 - smoothstep(RIPPLE_LIFETIME * 0.55, RIPPLE_LIFETIME, hit_age); // <28>
            float radial_fade = 1.0 - smoothstep(PI * 0.72, PI, ring_radius);
            combined_glow += ring_glow * lifetime_fade * radial_fade + contact_glow * 1.35;
        }
    }

    return combined_glow;
}

void main()
{
    float dissolve_edge;
    float dissolve_mask = dissolve_layer(var_local_position, dissolve_edge);
    if (dissolve_mask < 0.005) { // <29>
        discard;
    }

    vec3 view_direction = normalize(-var_view_position); // <30>

    float fresnel = fresnel_effect(var_view_normal, view_direction);
    float flicker;
    float hex = hex_layer(var_local_position, flicker);
    float flow = flow_noise(var_local_position);
    float impacts = hit_ripples(var_local_position);

    float hex_visibility = 0.3 + clamp(fresnel, 0.0, 1.0) * 0.7;

    float base_energy = 0.035;
    float emission = base_energy // <31>
        + fresnel
        + hex * HEX_BRIGHTNESS * hex_visibility
        + flicker * HEX_FLICKER_STRENGTH
        + flow * FLOW_BRIGHTNESS
        + impacts * 1.8
        + dissolve_edge * DISSOLVE_EDGE_BRIGHTNESS;

    vec3 color = var_color * emission * dissolve_mask; // <32>
    out_fragColor = vec4(color, clamp(emission * 0.5, 0.0, 1.0)); // <33>
}

/*
1. The vertex shader passes the reveal amount in X and the dissolve pattern offset in Y.
2. Rim power and brightness.
3. Grid scale, brightness, line width and flicker strength.
4. Current scale, speed and brightness.
5. Dissolve scale, edge width and edge brightness.
6. Ring speed, width, lifetime in seconds and distortion.
7. XYZ stores the contact point on the sphere and W stores the start time. An unused slot has zero XYZ, the center of the sphere.
8. Give a repeatable noise value to each grid corner.
9. Blend the values of eight neighboring corners so the noise changes smoothly through space.
10. Two offset grids supply the possible centers of the hexagons.
11. Choose the nearest cell center so each point belongs to one hexagon.
12. Brighten the line when the point approaches the edge of its cell.
13. Give each cell its own pulse speed and phase.
14. Project the grid onto YZ, XZ or XY according to which axis points most directly out of the sphere here.
15. Soften the grid where the shader switches planes to hide the seam.
16. Fresnel effect. A surface that faces the camera gives a value near 1. Subtracting it from 1 makes the silhouette brighter.
17. Move two noise patterns in different directions to make broad and fine currents.
18. Increase contrast between bright currents and quiet patches.
19. A fully hidden or fully visible shield has no dissolve edge. Return its visibility before sampling the noise.
20. Shift the noise sample when Lua selects a new dissolve pattern.
21. Move a cutoff through the noise when the shield appears or disappears.
22. Light the narrow band where the surface is appearing.
23. Distort the ring slightly over time.
24. Subtract the start time from the current time to get the ring’s age in seconds. Skip empty slots and expired rings.
25. Measure the angle from the hit to this pixel around the sphere’s center.
26. Increase the ring radius with time. Points at this angular distance from the hit form the bright band.
27. Flash at the contact point.
28. Fade each wave with time and distance traveled.
29. Skip the parts of the shell that are still hidden.
30. In camera space the eye is at the origin. Point back toward it to calculate the rim.
31. Add the brightness of the rim, grid, currents, impacts and dissolve edge.
32. Scale the life color from the vertex shader by the glow and visibility at this pixel.
33. The render script adds this RGB value to the color already on screen.
*/
