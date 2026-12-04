#version 440
// A tinted gradient with ribbons of light rolling across it and a little
// glitter riding the crest.
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float t;
    vec2 res;
    vec4 tint;
    float alarm;
};

float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }

float crest(float x, float i) {
    float amp = 1.0 + 2.5 * alarm;
    return 0.56 + amp * (0.075 * sin(x * 2.3 + t * 0.22 + i * 0.55)
                       + 0.035 * sin(x * 5.3 - t * 0.17 + i * 1.3)
                       + 0.012 * sin(x * 11.0 + t * 0.4 + i * 2.1)) + (i - 2.5) * 0.02;
}

void main() {
    vec2 uv = qt_TexCoord0;
    float x = uv.x * res.x / res.y;
    vec3 base = tint.rgb;
    vec3 col = mix(base * 0.55, base * 1.05, uv.y);
    col += base * 0.35 * exp(-pow((uv.y - 0.56) * 3.0, 2.0));
    for (int k = 0; k < 6; k++) {
        float i = float(k);
        float d = uv.y - crest(x, i);
        float line = smoothstep(0.004, 0.0, abs(d));
        float veil = d > 0.0 ? exp(-d * 9.0) : exp(d * 60.0);
        col += vec3(1.0) * (line * 0.16 + veil * 0.035);
    }
    // glitter
    vec2 g = vec2(x * 60.0, uv.y * 60.0);
    vec2 cell = floor(g);
    float h = hash(cell);
    float tw = pow(max(0.0, sin(t * (0.8 + h * 2.0) + h * 40.0)), 12.0);
    float near = exp(-abs(uv.y - crest(x, 2.5)) * 14.0);
    float dotm = smoothstep(0.22, 0.0, length(fract(g) - 0.5));
    col += vec3(1.0) * dotm * tw * near * step(0.82, h) * 0.9;
    col = mix(col, vec3(0.75, 0.12, 0.12) * (0.4 + col.r), alarm * 0.55);
    col += (hash(uv * res) - 0.5) / 255.0;
    fragColor = vec4(col, 1.0) * qt_Opacity;
}
