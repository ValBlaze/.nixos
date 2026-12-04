
varying vec2 f_src_pos;

uniform sampler2D u_texture;

// ==== THRESHOLD ====
const float threshold = 0.005;

// ==== SRC COLORS ====
const vec3 blockentities    = vec3(0.914, 0.427, 0.302);        // #E96D4D
const vec3 unspecified      = vec3(0.271, 0.796, 0.396);        // #45CB65

int get_match(vec3 col) {
    if (all(lessThan(abs(col - blockentities), vec3(threshold)))) return 1;
    if (all(lessThan(abs(col - unspecified), vec3(threshold)))) return 2;
    return 0;
}

void main() {
    vec4 color = texture2D(u_texture, f_src_pos);
    int self_match = get_match(color.rgb);

    if (self_match == 1) {
        gl_FragColor = pie1_color;
        return;
    }
    else if (self_match == 2) {
        gl_FragColor = pie2_color;
        return;
    }

    // Step size of 1 source pixel in texture coordinates
    vec2 texel = vec2(abs(dFdx(f_src_pos.x)), abs(dFdy(f_src_pos.y)));

    for (int x = -1; x <= 1; x++) {
        for (int y = -1; y <= 1; y++) {
            if (x == 0 && y == 0) continue;
            vec3 neighbor = texture2D(u_texture, f_src_pos + vec2(float(x), float(y)) * texel).rgb;
            if (get_match(neighbor) != 0) {
                gl_FragColor = vec4(0.0, 0.0, 0.0, 1.0);
                return;
            }
        }
    }

    gl_FragColor = vec4(0.0, 0.0, 0.0, 0.0);
}

// vim:ft=glsl
