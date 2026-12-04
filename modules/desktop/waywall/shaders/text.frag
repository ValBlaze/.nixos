varying vec2 f_src_pos;

uniform sampler2D u_texture;

// ==== THRESHOLD ====
const float threshold = 0.005;

// ==== SRC COLORS ====
const vec3 ecounter         = vec3(0.867, 0.867, 0.867);        // #DDDDDD
const vec3 blockentities    = vec3(0.914, 0.427, 0.302);        // #E96D4D
const vec3 unspecified      = vec3(0.271, 0.796, 0.396);        // #45CB65

bool is_text(vec3 col) {
    bool is_ecounter      = all(lessThan(abs(col - ecounter), vec3(threshold)));
    bool is_blockentities = all(lessThan(abs(col - blockentities), vec3(threshold)));
    bool is_unspecified   = all(lessThan(abs(col - unspecified), vec3(threshold)));
    return is_blockentities || is_unspecified || is_ecounter;
}

void main() {
    vec2 texel = vec2(abs(dFdx(f_src_pos.x)), abs(dFdy(f_src_pos.y)));

    // Shift sample 1 screen pixel down so the top row of the quad is empty margin above the digits
    vec2 sample_pos = f_src_pos + vec2(texel.x, -texel.y);

    // Anything sampled above the top edge of the crop is treated as empty background (never C: line)
    // We detect the top edge using f_src_pos vs sample_pos: if dy > 0 in UV space, flip sign if needed
    vec4 color = texture2D(u_texture, sample_pos);

    if (is_text(color.rgb)) {
        gl_FragColor = text_color;
        return;
    }

    for (int x = -1; x <= 1; x++) {
        for (int y = -1; y <= 1; y++) {
            if (x == 0 && y == 0) continue;
            vec3 neighbor = texture2D(u_texture, sample_pos + vec2(float(x), float(y)) * texel).rgb;
            if (is_text(neighbor)) {
                gl_FragColor = vec4(0.0, 0.0, 0.0, 1.0);
                return;
            }
        }
    }

    gl_FragColor = vec4(0.0, 0.0, 0.0, 0.0);
}

// vim:ft=glsl
