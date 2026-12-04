#version 440
// Deep blue water-light: broad luminous waves rolling slowly, with a few
// soft particles floating up through them.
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

float crest(float x, float i) {
    return 0.66 + 0.085 * sin(x * 1.25 + t * 0.11 + i * 1.9)
                + 0.040 * sin(x * 2.9 - t * 0.08 + i * 0.7)
                + (i - 1.5) * 0.075;
}
float motes(vec2 p, float scale, float seed, float size) {
    p = p * scale + vec2(sin(t * 0.04 + seed) * 0.5, t * 0.03 * (0.7 + seed * 0.2));
    vec2 cell = floor(p);
    float h = hash(cell + seed * 11.0);
    vec2 o = (vec2(hash(cell + 3.0 + seed), hash(cell + 6.0 + seed)) - 0.5) * 0.7;
    float d = length(fract(p) - 0.5 - o);
    float tw = 0.5 + 0.5 * sin(t * (0.4 + h) + h * 40.0);
    return smoothstep(size, size * 0.15, d) * step(0.72, h) * tw;
}

void main() {
    vec2 uv = qt_TexCoord0;
    float x = uv.x * res.x / res.y;
    vec2 p = vec2(x, uv.y);
    vec3 deep = vec3(0.004, 0.035, 0.17);
    vec3 mid = vec3(0.01, 0.17, 0.52);
    float lightPool = exp(-dot((uv - vec2(0.28, 0.2)) * vec2(1.0, 1.5), (uv - vec2(0.28, 0.2)) * vec2(1.0, 1.5)) * 2.2);
    vec3 col = mix(deep, mid, lightPool * 0.9 + 0.12);
    // four translucent sheets of light, each brighter along its crest
    for (int k = 0; k < 4; k++) {
        float i = float(k);
        float d = uv.y - crest(x, i);
        float sheet = d > 0.0 ? exp(-d * 3.2) : exp(d * 34.0);
        float edge = exp(-abs(d) * 150.0);
        col += vec3(0.10, 0.36, 0.95) * sheet * 0.15;
        col += vec3(0.50, 0.80, 1.0) * edge * 0.20;
    }
    float m = motes(vec2(x, 1.0 - uv.y), 6.0, 1.0, 0.11) * 0.22 + motes(vec2(x, 1.0 - uv.y), 13.0, 2.0, 0.08) * 0.4;
    col += vec3(0.60, 0.85, 1.0) * m;
    col = mix(col, vec3(0.55, 0.05, 0.12) * (0.3 + dot(col, vec3(0.8))), alarm * 0.4);
    col *= 1.0 - 0.3 * smoothstep(0.45, 1.1, length((uv - 0.5) * vec2(1.1, 1.0)));
    col += (hash(uv * res) - 0.5) / 255.0;
    fragColor = vec4(col, 1.0) * qt_Opacity;
}
