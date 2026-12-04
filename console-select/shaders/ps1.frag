#version 440
// Boot-screen calm: a pale grey field with large soft diamonds of colour
// drifting and overlapping.
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float t;
    vec2 res;
    float alarm;
};

float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }

vec3 tint(float i) {
    if (i < 0.5) return vec3(0.98, 0.72, 0.22);
    if (i < 1.5) return vec3(0.93, 0.36, 0.30);
    if (i < 2.5) return vec3(0.22, 0.66, 0.66);
    if (i < 3.5) return vec3(0.30, 0.42, 0.86);
    if (i < 4.5) return vec3(0.99, 0.84, 0.45);
    return vec3(0.62, 0.48, 0.86);
}

void main() {
    vec2 uv = qt_TexCoord0;
    vec2 p = vec2((uv.x - 0.5) * res.x / res.y, uv.y - 0.5);
    vec3 col = mix(vec3(0.945, 0.945, 0.955), vec3(0.80, 0.81, 0.84), smoothstep(-0.5, 0.6, p.y + 0.15 * p.x));
    for (int k = 0; k < 6; k++) {
        float i = float(k);
        vec2 c = vec2(sin(t * 0.045 * (1.0 + 0.3 * i) + i * 2.4) * 0.72 + (i - 2.5) * 0.08,
                      cos(t * 0.038 * (1.0 + 0.2 * i) + i * 1.7) * 0.30);
        float size = 0.30 + 0.07 * sin(i * 3.1) + 0.03 * sin(t * 0.1 + i);
        float d = abs(p.x - c.x) + abs(p.y - c.y);                 // a diamond
        float body = smoothstep(size, size * 0.45, d);
        float rim = smoothstep(size * 0.06, 0.0, abs(d - size * 0.72)) * 0.12;
        vec3 tone = mix(tint(i), vec3(0.93, 0.30, 0.30), alarm * 0.6);
        col = mix(col, tone, body * 0.30);
        col += vec3(1.0) * rim * body;
    }
    col += vec3(0.05) * exp(-dot(p - vec2(-0.3, -0.35), p - vec2(-0.3, -0.35)) * 2.0);
    col += (hash(uv * res) - 0.5) / 255.0;
    fragColor = vec4(col, 1.0) * qt_Opacity;
}
