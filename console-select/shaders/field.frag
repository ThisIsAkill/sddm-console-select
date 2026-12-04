#version 440
// A calm, nearly flat field of one colour: a slow drift towards a second
// shade and a barely visible dot grid.
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float t;
    vec2 res;
    vec4 base;
    vec4 drift;
    vec4 dots;
    float alarm;
};

float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }

void main() {
    vec2 uv = qt_TexCoord0;
    float asp = res.x / res.y;
    vec2 p = vec2(uv.x * asp, uv.y);
    // one wide, slow wash wandering across the field
    vec2 c = vec2(asp * (0.62 + 0.22 * sin(t * 0.03)), 0.62 + 0.2 * cos(t * 0.023));
    float wash = smoothstep(1.15, 0.0, length((p - c) * vec2(0.8, 1.0)));
    vec3 col = mix(base.rgb, drift.rgb, wash * (drift.a + 0.25 * alarm));
    // dot grid
    float pitch = res.y / 90.0;
    vec2 g = fract(uv * res / pitch) - 0.5;
    float d = smoothstep(0.16, 0.10, length(g));
    col = mix(col, dots.rgb, d * dots.a);
    col += (hash(uv * res) - 0.5) / 255.0;
    fragColor = vec4(col, 1.0) * qt_Opacity;
}
