#extension GL_OES_standard_derivatives : enable
precision highp float;

varying vec2 f_src_pos;

uniform sampler2D u_texture;
uniform vec2 u_src_size;

// ==== SETTINGS ====
const vec4 text_color = __TEXT_COLOR__;
const vec4 border_color = __BORDER_COLOR__;
const int border_width = __BORDER_WIDTH__;

// ==== SRC COLORS ====
const vec3 ecounter      = vec3(0.867, 0.867, 0.867);
const vec3 blockentities = vec3(0.914, 0.427, 0.302);
const vec3 unspecified   = vec3(0.271, 0.796, 0.396);

const float threshold = 0.005;

bool matchesText(vec2 pos) {
    vec2 pixelPos = pos * u_src_size;

    if (pixelPos.x < __SRC_MIN_X__ ||
        pixelPos.x > __SRC_MAX_X__ ||
        pixelPos.y < __SRC_MIN_Y__ ||
        pixelPos.y > __SRC_MAX_Y__) {
        return false;
    }

    vec3 color = texture2D(u_texture, pos).rgb;

    return all(lessThan(abs(color - ecounter), vec3(threshold))) ||
           all(lessThan(abs(color - blockentities), vec3(threshold))) ||
           all(lessThan(abs(color - unspecified), vec3(threshold)));
}

void main() {
    vec2 dx = dFdx(f_src_pos);
    vec2 dy = dFdy(f_src_pos);

    if (matchesText(f_src_pos)) {
        gl_FragColor = text_color;
        return;
    }

    for (int x = -border_width; x <= border_width; x++) {
        for (int y = -border_width; y <= border_width; y++) {
            vec2 offset = float(x) * dx + float(y) * dy;

            if (matchesText(f_src_pos + offset)) {
                gl_FragColor = border_color;
                return;
            }
        }
    }

    gl_FragColor = vec4(0.0);
}

// vim:ft=glsl
