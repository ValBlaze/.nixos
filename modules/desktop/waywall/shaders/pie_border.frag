precision highp float;

varying vec2 f_src_pos;

uniform sampler2D u_texture;
uniform vec2 u_src_size;

// ==== SETTINGS ====
const vec4 BORDER_COLOR = __BORDER_COLOR__;
const float BORDER_WIDTH = __BORDER_WIDTH__;
const float DIAMETER = __DIAMETER__;

// ==== VISIBILITY ====
const vec4 VISIBLE_COLOR = vec4(252.0 / 255.0, 252.0 / 255.0, 252.0 / 255.0, 1.0);
const float THRESHOLD = 0.005;

void main() {
    vec2 pixel_pos = f_src_pos * u_src_size;
    vec2 uv = fract(pixel_pos);

    float size = DIAMETER + 2.0 * BORDER_WIDTH + 2.0;
    vec2 pos = (uv - 0.5) * size;

    float dist = length(pos);

    float inner = DIAMETER / 2.0 - 1.0;
    float outer = DIAMETER / 2.0 + BORDER_WIDTH;

    float alpha = smoothstep(inner - 0.5, inner + 0.5, dist)
                * (1.0 - smoothstep(outer - 0.5, outer + 0.5, dist));

    if (alpha <= 0.0) {
        discard;
    }

    vec2 center = (floor(pixel_pos) + 0.5) / u_src_size;
    vec4 color = texture2D(u_texture, center);

    if (!all(lessThan(abs(color - VISIBLE_COLOR), vec4(THRESHOLD)))) {
        discard;
    }

    gl_FragColor = vec4(BORDER_COLOR.rgb, BORDER_COLOR.a * alpha);
}

// vim:ft=glsl
