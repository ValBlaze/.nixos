#extension GL_OES_standard_derivatives : enable
precision highp float;

varying vec2 f_src_pos;
varying vec4 f_src_bounds;

uniform sampler2D u_texture;
uniform vec2 u_src_size;

// ==== SETTINGS ====
const vec4 SRC_COLOR = __SRC_COLOR__;
const vec4 TEXT_COLOR = __TEXT_COLOR__;
const vec4 BORDER_COLOR = __BORDER_COLOR__;
const int BORDER_WIDTH = __BORDER_WIDTH__;

const float THRESHOLD = 0.005;

bool matches_text(vec2 pos) {
    vec2 pixel_pos = pos * u_src_size;

    if (any(lessThan(pixel_pos, f_src_bounds.xy)) ||
        any(greaterThan(pixel_pos, f_src_bounds.zw))) {
        return false;
    }

    vec3 color = texture2D(u_texture, pos).rgb;

    return all(lessThan(abs(color - SRC_COLOR.rgb), vec3(THRESHOLD)));
}

void main() {
    vec2 dx = dFdx(f_src_pos);
    vec2 dy = dFdy(f_src_pos);

    if (matches_text(f_src_pos)) {
        gl_FragColor = TEXT_COLOR;
        return;
    }

    for (int x = -BORDER_WIDTH; x <= BORDER_WIDTH; x++) {
        for (int y = -BORDER_WIDTH; y <= BORDER_WIDTH; y++) {
            vec2 offset = float(x) * dx + float(y) * dy;

            if (matches_text(f_src_pos + offset)) {
                gl_FragColor = BORDER_COLOR;
                return;
            }
        }
    }

    gl_FragColor = vec4(0.0);
}

// vim:ft=glsl
