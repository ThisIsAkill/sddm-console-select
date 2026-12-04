#version 440
// A deep-blue void: three depths of translucent light towers standing in
// drifting fog above a glowing horizon, mirrored faintly below it.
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
    for (int i = 0; i < 4; i++) { s += a * noise(p); p = p * 2.03 + vec2(1.7, 9.2); a *= 0.5; }
    return s;
}

// One depth layer of towers. p.y grows downwards; `base` is where they stand.
float towers(vec2 p, float dens, float drift, float seed, float base, float maxh) {
    float x = p.x * dens + drift;
    float id = floor(x), f = fract(x);
    float h = hash(vec2(id, seed));
    float present = step(0.42, h);
    float w = 0.09 + 0.17 * hash(vec2(id, seed + 3.0));
    float c = 0.5 + (hash(vec2(id, seed + 5.0)) - 0.5) * 0.3;
    float dx = abs(f - c);
    float side = smoothstep(w, w * 0.5, dx);
    float hgt = maxh * (0.25 + 0.75 * hash(vec2(id, seed + 9.0))) * (0.82 + 0.18 * sin(t * 0.12 * (0.5 + h) + h * 20.0));
    float top = base - hgt;
    float k = clamp((p.y - top) / max(hgt, 0.001), 0.0, 1.0);
    float inside = smoothstep(top - 0.003, top + 0.003, p.y) * (1.0 - smoothstep(base - 0.01, base + 0.02, p.y));
    float body = mix(0.55, 0.06, k * k);                              // light gathers at the top
    float cap = exp(-abs(p.y - top) * 110.0) * 0.55;
    float rim = exp(-abs(dx - w * 0.7) * 480.0 / dens) * 0.18 * (1.0 - k);
    return present * side * inside * (body + rim) + present * side * cap;
}

void main() {
    vec2 uv = qt_TexCoord0;
    vec2 p = vec2(uv.x * res.x / res.y, uv.y);
    float horizon = 0.70;
    float d = uv.y - horizon;

    vec3 col = mix(vec3(0.0, 0.003, 0.018), vec3(0.008, 0.03, 0.12), smoothstep(0.0, horizon, uv.y));
    // light pooled on the horizon
    float glow = exp(-abs(d) * 7.0) * (0.8 - 0.5 * abs(uv.x - 0.5));
    col += vec3(0.04, 0.16, 0.62) * glow;

    // mirror below the horizon
    vec2 q = p;
    float mirror = 1.0;
    if (d > 0.0) { q.y = horizon - d * 1.6; mirror = 0.30 * exp(-d * 9.0); }

    float fogFar = fbm(vec2(p.x * 1.2 + t * 0.02, uv.y * 4.0));
    float far = towers(q, 15.0, t * 0.010, 1.0, horizon, 0.16);
    float mid = towers(q, 8.5, t * 0.018 + 3.0, 2.0, horizon, 0.30);
    float near = towers(q, 4.6, t * 0.030 + 7.0, 3.0, horizon, 0.46);
    vec3 ice = vec3(0.45, 0.68, 1.0);
    col += ice * far * 0.22 * mirror;
    col += vec3(0.05, 0.14, 0.5) * fogFar * exp(-abs(d) * 5.0) * 0.5;      // fog between the depths
    col += ice * mid * 0.36 * mirror;
    float fogNear = fbm(vec2(p.x * 2.4 - t * 0.035, uv.y * 7.0 + 4.0));
    col += vec3(0.07, 0.2, 0.7) * smoothstep(0.35, 0.95, fogNear) * exp(-abs(d) * 3.4) * 0.55;
    col += mix(ice, vec3(0.8, 0.9, 1.0), 0.3) * near * 0.5 * mirror;
    col += vec3(0.5, 0.75, 1.0) * exp(-abs(d) * 90.0) * 0.28;              // the horizon line itself

    // a few slow motes of light
    vec2 g = vec2(p.x * 7.0 + t * 0.02, uv.y * 7.0 - t * 0.015);
    float h = hash(floor(g));
    vec2 o = (vec2(hash(floor(g) + 2.0), hash(floor(g) + 5.0)) - 0.5) * 0.6;
    float mote = smoothstep(0.06, 0.0, length(fract(g) - 0.5 - o)) * step(0.86, h) * (0.5 + 0.5 * sin(t * 0.7 + h * 40.0));
    col += vec3(0.6, 0.8, 1.0) * mote * 0.6;

    col = mix(col, vec3(dot(col, vec3(0.5)) * 1.6, 0.02, 0.06), clamp(alarm, 0.0, 1.0) * 0.45);
    col *= 1.0 - 0.35 * smoothstep(0.4, 1.1, length((uv - 0.5) * vec2(1.2, 1.0)));
    col += (hash(uv * res + t) - 0.5) / 255.0;
    fragColor = vec4(col, 1.0) * qt_Opacity;
}
