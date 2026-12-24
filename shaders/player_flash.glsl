vec4 effect(vec4 colour, Image tex, vec2 texture_coords, vec2 screen_coords) {
    vec4 output_colour = Texel(tex, texture_coords) * colour;
    output_colour.rgb = vec3(1, 1, 1);
    return output_colour;
}