#version 440
// One glossy blade of colour filling the screen, silk arcs of light sweeping
// across it, and the edges of the next two blades curving in from the right.
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float t;
    vec2 res;
    vec4 tone;
    vec4 tone1;
    vec4 tone2;
    float alarm;
};

float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }

// A blade surface in `c`: lit from the upper left, darker towards the foot.
vec3 blade(vec3 c, vec2 uv, vec2 p) {
    vec3 col = mix(c * 1.18, c * 0.42, smoothstep(-0.1, 1.15, uv.y * 0.75 + uv.x * 0.25));
    col += vec3(1.0) * 0.16 * exp(-dot(p - vec2(0.25, 0.05), p - vec2(0.25, 0.05)) * 1.4);
    for (int k = 0; k < 5; k++) {
        float i = float(k);
        vec2 ctr = vec2(-0.55 + 0.1 * sin(t * 0.05 + i), 1.55 + 0.16 * i);
        float r = 1.05 + 0.27 * i + 0.035 * sin(t * 0.16 + i * 1.7);
        float d = length(p - ctr) - r;
        float hair = smoothstep(0.003, 0.0, abs(d));
        float sheen = d < 0.0 ? exp(d * 7.0) : exp(-d * 60.0);
        col += vec3(1.0) * (hair * 0.10 + sheen * 0.055) * (1.0 - 0.12 * i);
    }
    return col;
}

void main() {
    vec2 uv = qt_TexCoord0;
    float asp = res.x / res.y;
    vec2 p = vec2(uv.x * asp, uv.y);
    vec3 col = blade(tone.rgb, uv, p);

    // edges of the waiting blades: gentle outward curves
    float bow = 0.035 * (1.0 - pow((uv.y - 0.5) * 2.0, 2.0));
    float e1 = 0.905 - bow, e2 = 0.955 - bow * 0.8;
    float s1 = uv.x - e1, s2 = uv.x - e2;
    col *= 1.0 - 0.38 * exp(-max(-s1, 0.0) * 55.0) * step(s1, 0.0);          // shadow cast on the open blade
    if (s1 > 0.0) {
        vec3 b = blade(tone1.rgb, uv, p + vec2(0.7, 0.2));
        b += vec3(1.0) * 0.30 * exp(-s1 * 220.0);                             // lit rim
        b *= 1.0 - 0.34 * exp(-max(-s2, 0.0) * 55.0) * step(s2, 0.0);
        col = b;
    }
    if (s2 > 0.0) {
        vec3 b = blade(tone2.rgb, uv, p + vec2(1.3, 0.5));
        b += vec3(1.0) * 0.30 * exp(-s2 * 220.0);
        col = b;
    }
    col += vec3(1.0) * 0.05 * smoothstep(0.35, 0.0, uv.y);                     // gloss from above
    col = mix(col, vec3(0.75, 0.10, 0.08) * (0.35 + dot(col, vec3(0.6))), alarm * 0.30);
    col += (hash(uv * res) - 0.5) / 255.0;
    fragColor = vec4(col, 1.0) * qt_Opacity;
}
