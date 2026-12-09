precision highp float;

varying vec2 f_src_pos;

uniform sampler2D u_texture;

// ==== THRESHOLD ====
const float threshold = 0.005;

// ==== SRC COLORS ====
const vec3 entities         = vec3(0.894, 0.275, 0.769);        // #E446C4
const vec3 blockentities    = vec3(0.925, 0.431, 0.306);        // #EC6E4E
const vec3 unspecified      = vec3(0.275, 0.808, 0.400);        // #46CE66
const vec3 destroyProgress  = vec3(0.800, 0.424, 0.275);        // #CC6C46
const vec3 prepare          = vec3(0.275, 0.298, 0.275);        // #464C46

bool matchesColor(vec3 color, vec3 target) {
    return all(lessThan(abs(color - target), vec3(threshold)));
}

void main() {
    vec4 color = texture2D(u_texture, f_src_pos);

    if (matchesColor(color.rgb, entities) ||
        matchesColor(color.rgb, unspecified) ||
        matchesColor(color.rgb, destroyProgress) ||
        matchesColor(color.rgb, prepare) ||
        matchesColor(color.rgb, blockentities)) {
        gl_FragColor = color;
    } else {
        gl_FragColor = vec4(0.0);
    }
}

// vim:ft=glsl
