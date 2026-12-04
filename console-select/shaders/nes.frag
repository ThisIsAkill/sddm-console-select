#version 440
// A slow pan across matte two-tone plastic: light grey above, a black ribbed
// band, dark grey below, debossed seams, and a red line that carries a
// travelling point of light.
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
// A debossed seam at distance d: dark in the cut, a lit lip on one side.
float seam(float d, float w) {
    return -0.22 * exp(-d * d / (w * w)) + 0.07 * exp(-(d - w * 1.8) * (d - w * 1.8) / (w * w));
}

void main() {
    vec2 uv = qt_TexCoord0;
    float asp = res.x / res.y;
    float pan = t * 0.010;
    vec2 q = vec2(uv.x * asp + pan, uv.y);
    float grain = hash(floor(vec2(q.x * res.y, uv.y * res.y) * 0.7)) - 0.5;
    float mottle = noise(q * 2.6) - 0.5;
    float key = 1.0 - 0.36 * length((uv - vec2(0.22 + 0.06 * sin(t * 0.06), 0.05)) * vec2(0.85, 1.25));
    float sweep = exp(-pow((uv.x * 0.8 + uv.y * 0.5 - 0.15 - 0.9 * (0.5 + 0.5 * sin(t * 0.05))) * 3.2, 2.0));

    float bandTop = 0.655, bandBot = 0.745, redY = 0.764;
    float cut = mod(q.x + 0.4, 1.9) - 0.95;                  // vertical seams drifting past
    vec3 col;
    if (uv.y < bandTop) {
        col = vec3(0.790, 0.782, 0.755) * key;
        col += grain * 0.016 + mottle * 0.018 + sweep * 0.05;
        col += seam(uv.y - 0.075, 0.0022);
        col += seam(cut, 0.0022) * 0.55 * step(0.075, uv.y);
        col *= 1.0 - 0.30 * exp(-(bandTop - uv.y) * 70.0);   // shade gathering above the band
    } else if (uv.y < bandBot) {
        float ry = (uv.y - bandTop) / (bandBot - bandTop);
        float rib = sin(ry * 9.0 * 6.2831853 - 1.2);
        col = vec3(0.028) + vec3(0.115, 0.115, 0.12) * pow(max(rib, 0.0), 5.0) * (0.25 + 1.1 * sweep + 0.35 * key);
        col += grain * 0.006;
    } else {
        col = vec3(0.250, 0.250, 0.262) * key * 1.12;
        col += grain * 0.012 + mottle * 0.012 + sweep * 0.035;
        col += seam(uv.y - 0.905, 0.0022) * 0.7;
        col += seam(cut - 0.5, 0.0022) * 0.7 * step(uv.y, 0.905);
        col *= 1.0 - 0.35 * exp(-(uv.y - bandBot) * 60.0);
    }
    // the red line, with a point of light running along it
    float dr = abs(uv.y - redY);
    float pos = fract(t * 0.04) * 1.5 - 0.25;
    float spot = exp(-pow((uv.x - pos) * 3.6, 2.0));
    vec3 red = vec3(0.86, 0.11, 0.07);
    float lit = 0.75 + 0.9 * spot + 1.2 * alarm;
    col = mix(col, red * lit, smoothstep(0.0048, 0.0030, dr));
    col += red * exp(-dr * 60.0) * (0.06 + 0.5 * spot + 0.5 * alarm);
    col *= 1.0 - 0.30 * smoothstep(0.35, 1.05, length((uv - 0.5) * vec2(1.15, 1.0)));
    col += (hash(uv * res + 3.0) - 0.5) / 255.0;
    fragColor = vec4(col, 1.0) * qt_Opacity;
}
