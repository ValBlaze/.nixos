precision highp float;

attribute vec2 v_src_pos;
attribute vec2 v_dst_pos;

uniform vec2 u_src_size;
uniform vec2 u_dst_size;
uniform sampler2D u_texture;

varying vec2 f_src_pos;
varying vec4 f_src_bounds;

// ==== SETTINGS ====
const vec4 SRC_COLOR = __SRC_COLOR__;
const int BORDER_WIDTH = __BORDER_WIDTH__;
const float SCALE = __SCALE__;

const int ROW_HEIGHT = __ROW_HEIGHT__;
const int ROW_COUNT = __ROW_COUNT__;

const vec2 RELATIVE_SRC = __RELATIVE_SRC__;
const vec2 SRC_SIZE = __SRC_SIZE__;

const float THRESHOLD = 0.005;

float find_row() {
    vec2 origin = u_src_size - RELATIVE_SRC;

    for (int row = 0; row < ROW_COUNT; row++) {
        for (int x = 0; x < int(SRC_SIZE.x); x++) {
            vec2 pos = origin + vec2(
                float(x) + 0.5,
                float(row * ROW_HEIGHT) + 1.5
            );

            vec3 color = texture2D(u_texture, pos / u_src_size).rgb;

            if (all(lessThan(abs(color - SRC_COLOR.rgb), vec3(THRESHOLD)))) {
                return float(row * ROW_HEIGHT);
            }
        }
    }

    return -1.0;
}

void main() {
    float offset = find_row();

    if (offset < 0.0) {
        gl_Position = vec4(2.0, 2.0, 0.0, 1.0);
        f_src_pos = vec2(0.0);
        f_src_bounds = vec4(0.0);
        return;
    }

    vec2 origin = u_src_size - RELATIVE_SRC;

    vec2 direction = sign(v_src_pos - (origin + SRC_SIZE / 2.0));
    vec2 padding = direction * float(BORDER_WIDTH);

    vec2 dst_pos = v_dst_pos + padding;
    vec2 src_pos = v_src_pos + padding / SCALE;

    gl_Position.x = 2.0 * (dst_pos.x / u_dst_size.x) - 1.0;
    gl_Position.y = 1.0 - 2.0 * (dst_pos.y / u_dst_size.y);
    gl_Position.zw = vec2(1.0);

    f_src_pos = (src_pos + vec2(0.0, offset)) / u_src_size;

    origin.y += offset;

    f_src_bounds = vec4(
        origin + 0.5,
        origin + SRC_SIZE - 0.5
    );
}

// vim:ft=glsl
