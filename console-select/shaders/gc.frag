#version 440
// Deep indigo with a single form of glass turning slowly, lit from within.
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
vec3 rotY(vec3 v, float a) { float c = cos(a), s = sin(a); return vec3(c * v.x + s * v.z, v.y, -s * v.x + c * v.z); }
vec3 rotX(vec3 v, float a) { float c = cos(a), s = sin(a); return vec3(v.x, c * v.y - s * v.z, s * v.y + c * v.z); }

// 1 on the bevel near a face's border, 0 in its middle
float bevel(vec3 q) {
    vec3 a = abs(q);
    vec2 f = a.x > a.y && a.x > a.z ? q.yz : (a.y > a.z ? q.xz : q.xy);
    return smoothstep(0.62, 1.0, max(abs(f.x), abs(f.y)));
}
float faceTone(vec3 q) {
    vec3 a = abs(q);
    return a.x > a.y && a.x > a.z ? 1.0 : (a.y > a.z ? 0.55 : 0.78);
}

void main() {
    vec2 uv = qt_TexCoord0;
    float asp = res.x / res.y;
    vec2 p = vec2((uv.x - centre.x) * asp, centre.y - uv.y);
    vec2 pc = vec2((uv.x - 0.5) * asp, 0.5 - uv.y);
    vec3 col = mix(vec3(0.17, 0.11, 0.46), vec3(0.03, 0.015, 0.13), smoothstep(0.0, 1.15, length(pc)));
    col += vec3(0.20, 0.12, 0.45) * exp(-dot(p, p) * 2.2) * 0.55;                // light pooled behind the form

    vec3 glass = mix(vec3(0.66, 0.56, 1.0), vec3(1.0, 0.50, 0.60), alarm * 0.7);
    vec3 ro = vec3(0.0, 0.0, -9.5);
    vec3 rd = normalize(vec3(p, 1.9));
    float ay = t * 0.14, ax = 0.55 + 0.14 * sin(t * 0.09);
    vec3 o = rotX(rotY(ro, ay), ax);
    vec3 d = rotX(rotY(rd, ay), ax);
    // closest approach to the centre: the inner light
    float bq = dot(-o, d);
    float miss = length(o + d * bq);
    col += vec3(0.75, 0.68, 1.0) * exp(-miss * miss * 1.1) * 0.10;

    vec3 inv = 1.0 / d;
    vec3 t0 = (-vec3(1.0) - o) * inv, t1 = (vec3(1.0) - o) * inv;
    vec3 tmin = min(t0, t1), tmax = max(t0, t1);
    float tn = max(max(tmin.x, tmin.y), tmin.z);
    float tx = min(min(tmax.x, tmax.y), tmax.z);
    if (tn < tx && tn > 0.0) {
        vec3 qn = o + d * tn, qf = o + d * tx;
        float thick = (tx - tn) * 0.5;
        col += glass * 0.085 * thick;
        col += glass * faceTone(qn) * 0.16;                                       // each face a different depth of tint
        col += vec3(0.92, 0.88, 1.0) * bevel(qn) * 0.26 * faceTone(qn);          // wide soft edges, no lines
        col += glass * bevel(qf) * 0.10;
        col += vec3(0.95, 0.9, 1.0) * exp(-miss * miss * 3.2) * 0.42;             // core seen through the glass
    }
    // out-of-focus specks
    vec2 g = pc * 6.0 + vec2(t * 0.012, t * 0.03);
    float h = hash(floor(g));
    vec2 off = (vec2(hash(floor(g) + 3.0), hash(floor(g) + 7.0)) - 0.5) * 0.6;
    col += glass * smoothstep(0.16, 0.02, length(fract(g) - 0.5 - off)) * step(0.72, h) * (0.5 + 0.5 * sin(t * 0.5 + h * 30.0)) * 0.13;
    col += (hash(uv * res) - 0.5) / 255.0;
    fragColor = vec4(col, 1.0) * qt_Opacity;
}
