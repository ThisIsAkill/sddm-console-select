#version 440
// Charcoal plastic with a soft sheen, and four colours of light moving
// slowly inside it like ribbons seen through smoke.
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
float noise(vec2 p) {
    vec2 i = floor(p), f = fract(p);
    f = f * f * (3.0 - 2.0 * f);
    return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x),
               mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
}
float fbm(vec2 p) {
    float a = 0.5, s = 0.0;
    for (int i = 0; i < 4; i++) { s += a * noise(p); p = p * 2.02 + vec2(4.1, 2.3); a *= 0.5; }
    return s;
}
vec3 four(float i) {
    if (i < 0.5) return vec3(0.95, 0.16, 0.12);
    if (i < 1.5) return vec3(0.12, 0.72, 0.30);
    if (i < 2.5) return vec3(0.16, 0.34, 1.00);
    return vec3(1.0, 0.76, 0.10);
}

void main() {
    vec2 uv = qt_TexCoord0;
    float asp = res.x / res.y;
    vec2 p = vec2(uv.x * asp, uv.y);
    vec3 col = vec3(0.050, 0.052, 0.060);
    // the moulded curve of the shell catching a soft light
    float sheen = exp(-pow((uv.y - 0.17 - 0.09 * sin(p.x * 1.05 + 0.5)) * 5.0, 2.0));
    col += vec3(0.075, 0.08, 0.092) * sheen;
    col += vec3(0.02, 0.022, 0.028) * exp(-pow((uv.y - 0.93 + 0.05 * sin(p.x * 0.8)) * 7.0, 2.0));

    float smoke = fbm(p * 1.5 + vec2(t * 0.014, -t * 0.009));
    float smoke2 = fbm(p * 3.1 - vec2(t * 0.02, t * 0.006));
    for (int k = 0; k < 4; k++) {
        float i = float(k);
        float y = 0.54 + 0.17 * sin(p.x * (0.85 + 0.22 * i) + t * (0.045 + 0.011 * i) + i * 1.7)
                + 0.06 * sin(p.x * 2.2 - t * 0.035 + i * 3.1) + (i - 1.5) * 0.065;
        float d = uv.y - y;
        float depth = 0.5 + 0.5 * sin(p.x * 0.75 + t * 0.028 + i * 2.1);       // each ribbon swells and sinks away
        float wide = exp(-d * d * (26.0 + 30.0 * depth));
        float core = exp(-d * d * 900.0) * depth;
        vec3 tone = mix(four(i), vec3(0.95, 0.2, 0.15), alarm * 0.6);
        col += tone * (wide * 0.20 + core * 0.16) * (0.25 + 0.75 * depth) * (0.45 + 0.9 * smoke);
    }
    col *= 0.86 + 0.28 * smoke2;                                              // the smoke itself
    col += (hash(floor(uv * res * 0.75)) - 0.5) * 0.012;                       // fine plastic texture
    col *= 1.0 - 0.5 * smoothstep(0.35, 1.1, length((uv - 0.5) * vec2(1.1, 1.0)));
    col += (hash(uv * res) - 0.5) / 255.0;
    fragColor = vec4(col, 1.0) * qt_Opacity;
}
