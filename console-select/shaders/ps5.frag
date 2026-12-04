#version 440
// Soft volumetric light in a dark room: slow shafts, a low glow, and fine
// golden dust catching the light as it drifts. `light` flips it to pearl.
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float t;
    vec2 res;
    float alarm;
    float light;
};

float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float noise(vec2 p) {
    vec2 i = floor(p), f = fract(p);
    f = f * f * (3.0 - 2.0 * f);
    return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x),
               mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
}

float dust(vec2 p, float scale, float seed, float size) {
    p = p * scale + vec2(sin(t * 0.05 + seed) * 0.6, -t * 0.035 * (0.6 + seed * 0.3));
    vec2 cell = floor(p);
    float h = hash(cell + seed * 13.0);
    vec2 o = (vec2(hash(cell + 4.0 + seed), hash(cell + 8.0 + seed)) - 0.5) * 0.7;
    float d = length(fract(p) - 0.5 - o);
    float tw = pow(0.5 + 0.5 * sin(t * (0.6 + h * 1.4) + h * 50.0), 3.0);
    return smoothstep(size, size * 0.2, d) * step(0.62, h) * tw;
}

void main() {
    vec2 uv = qt_TexCoord0;
    vec2 p = vec2((uv.x - 0.5) * res.x / res.y, uv.y - 0.5);

    // shafts fanning down from above the top-right corner
    vec2 src = vec2(0.75, -0.95);
    vec2 dv = p - src;
    float ang = atan(dv.x, dv.y);
    float dist = length(dv);
    float shafts = noise(vec2(ang * 9.0 + t * 0.03, 1.0)) * 0.6 + noise(vec2(ang * 23.0 - t * 0.05, 7.0)) * 0.4;
    shafts = smoothstep(0.35, 0.95, shafts) * exp(-dist * 0.9) * smoothstep(1.1, -0.2, abs(ang + 0.45));

    float low = exp(-dot(p - vec2(-0.25, 0.62), p - vec2(-0.25, 0.62)) * 1.6);       // pooled light, lower left
    float warm = exp(-dot(p - vec2(0.85, -0.5), p - vec2(0.85, -0.5)) * 1.1);        // the source, top right
    float d1 = dust(p, 9.0, 1.0, 0.10), d2 = dust(p, 17.0, 2.0, 0.07), d3 = dust(p, 30.0, 3.0, 0.06);
    float lit = 0.35 + shafts * 2.2 + warm * 1.2 + low * 0.6;                        // dust shows where light is
    float specks = (d1 * 0.5 + d2 * 0.8 + d3) * lit;

    vec3 dark = vec3(0.012, 0.016, 0.034);
    dark += vec3(0.05, 0.10, 0.26) * low * 0.9;
    dark += vec3(0.30, 0.24, 0.16) * warm * 0.45;
    dark += vec3(0.42, 0.50, 0.70) * shafts * 0.34;
    dark += vec3(1.0, 0.86, 0.60) * specks * 0.55;
    dark *= 1.0 - 0.4 * smoothstep(0.5, 1.2, length(p * vec2(0.9, 1.2)));

    vec3 pearl = vec3(0.925, 0.93, 0.945);
    pearl += vec3(0.05, 0.05, 0.045) * warm;
    pearl -= vec3(0.10, 0.07, 0.03) * low * 0.7;
    pearl += vec3(0.05) * shafts;
    pearl -= vec3(0.25, 0.30, 0.45) * specks * 0.35;

    vec3 col = mix(dark, pearl, light);
    col = mix(col, col + vec3(0.30, 0.02, 0.05) * (1.0 - 0.6 * light), alarm * 0.5);
    col += (hash(uv * res) - 0.5) / 255.0;
    fragColor = vec4(col, 1.0) * qt_Opacity;
}
