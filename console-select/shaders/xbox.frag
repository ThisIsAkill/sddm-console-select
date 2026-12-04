#version 440
// A living green core in the dark: slow tendrils, smoke and a breathing halo.
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float t;
    vec2 res;
    vec2 centre;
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
    for (int i = 0; i < 4; i++) { s += a * noise(p); p = p * 2.07 + vec2(3.1, 1.3); a *= 0.5; }
    return s;
}

void main() {
    vec2 uv = qt_TexCoord0;
    vec2 c = (uv - centre) * vec2(res.x / res.y, 1.0);
    float r = length(c);
    float a = atan(c.y, c.x);
    vec2 dir = vec2(cos(a), sin(a));
    float n = fbm(dir * 1.6 + vec2(r * 3.2 - t * 0.28, t * 0.11));
    float n2 = fbm(dir * 3.5 - vec2(r * 6.0 - t * 0.5, t * 0.07));
    float pulse = 0.86 + 0.14 * sin(t * 1.9) + 0.4 * alarm;

    vec3 green = mix(vec3(0.32, 1.0, 0.08), vec3(1.0, 0.45, 0.05), alarm);
    vec3 col = vec3(0.004, 0.02, 0.004) + green * 0.035 * fbm(uv * 3.0 + t * 0.02);
    // core body and hot centre
    float core = exp(-r * r * (16.0 - 9.0 * n));
    col += green * core * pulse * 0.95;
    col += mix(vec3(0.85, 1.0, 0.55), vec3(1.0, 0.9, 0.6), alarm) * exp(-r * r * 90.0) * pulse;
    // tendrils reaching outwards
    float tend = pow(n, 3.0) * exp(-r * 3.0) * 2.2 + pow(n2, 4.0) * exp(-r * 4.5) * 1.4;
    col += green * tend * pulse;
    // slow smoke drifting through the room, and a faint breathing halo
    float smoke = fbm(uv * vec2(2.4, 1.8) + vec2(t * 0.02, -t * 0.015));
    col += green * 0.07 * smoothstep(0.35, 0.9, smoke) * (0.4 + exp(-r * 1.5));
    float halo = exp(-pow((r - 0.36 - 0.02 * sin(t * 0.6)) * 9.0, 2.0));
    col += green * halo * 0.07 * (0.6 + 0.4 * n);
    col *= 1.0 - 0.55 * smoothstep(0.5, 1.3, length((uv - 0.5) * vec2(res.x / res.y, 1.0)));
    fragColor = vec4(col, 1.0) * qt_Opacity;
}
