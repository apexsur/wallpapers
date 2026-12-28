// SPDX-License-Identifier: AGPL-3.0-or-later
// A path tracer for shapes given as distances. A scene comes before this file and has:
//   float solid(float3 p, thread int& m)   how far the nearest thing is, and what it is made of
//   Mat mat(int m, float3 p)               what that is
//   LC, LU, LV, LE                         a lamp: its middle, its two half sides and its light
//   float3 env(float3 d)                   the light from everywhere else
// and with GLASS defined also `float glass(float3 p)` and `float3 tint(float3 p)`, what a unit of it lets through.
#ifndef BOUNCES
#define BOUNCES 6
#endif
float field(float3 p, thread int& m) {
    float d = solid(p, m);
#ifdef GLASS
    float g = abs(glass(p));
    if (g < d) { d = g; m = -1; }
#endif
    return d;
}
float3 normal(float3 p) {
    int m; float2 e = float2(1, -1) * .0007;
    return normalize(e.xyy * field(p + e.xyy, m) + e.yyx * field(p + e.yyx, m) + e.yxy * field(p + e.yxy, m) + e.xxx * field(p + e.xxx, m));
}
#ifdef GLASS
float3 rim(float3 p) {
    float2 e = float2(1, -1) * .0007;
    return normalize(e.xyy * glass(p + e.xyy) + e.yyx * glass(p + e.yyx) + e.yxy * glass(p + e.yxy) + e.xxx * glass(p + e.xxx));
}
#endif
float march(float3 o, float3 d, float most, thread int& m) {
    float t = 0;
    for (int i = 0; i < 220; i++) {
        float h = field(o + d * t, m);
        if (h < .00035) return t;
        t += h * .95;
        if (t > most) break;
    }
    return -1;
}
// How much of the lamp gets through: glass takes a little and bends nothing here.
float3 lit(float3 o, float3 d, float most) {
#ifdef GLASS
    float t = 0; float3 T = 1;
    for (int i = 0; i < 160; i++) {
        int m; float h = solid(o + d * t, m);
        if (h < .00035) return 0;
        float g = glass(o + d * t);
        float step = max(min(h, max(abs(g), .012)) * .95, .0005);
        if (g < 0.) T *= pow(tint(o + d * t), step);
        t += step;
        if (t > most) break;
    }
    return T * .92;
#else
    int m; return march(o, d, most, m) < 0 ? 1. : 0.;
#endif
}
void onb(float3 n, thread float3& a, thread float3& b) {
    a = normalize(abs(n.z) < .99 ? cross(n, float3(0, 0, 1)) : cross(n, float3(1, 0, 0))); b = cross(n, a);
}
float lum(float3 c) { return dot(c, float3(.2126, .7152, .0722)); }
float3 spread(float3 n, thread uint& s) {
    float u = rn(s), v = rn(s) * 6.2831853, r = sqrt(u); float3 A, B; onb(n, A, B);
    return normalize(A * r * cos(v) + B * r * sin(v) + n * sqrt(1. - u));
}
float3 facet(float3 n, float rough, thread uint& s) {
    float a = rough * rough, u = rn(s), v = rn(s) * 6.2831853;
    float ct = sqrt((1. - u) / (1. + (a * a - 1.) * u)), st = sqrt(max(0., 1. - ct * ct)); float3 A, B; onb(n, A, B);
    return normalize(A * st * cos(v) + B * st * sin(v) + n * ct);
}
// `first` is what is seen first, or -2. With PARTS the light that surface throws back is given as if it were
// white, and its shine apart from that.
float3 path(float3 o, float3 d, thread uint& s, thread int& first, thread float3& shine) {
    float3 T = 1, L = 0; bool sharp = true, shines = false; first = -2; shine = 0;
    float LA = length(cross(LU, LV)) * 4.; float3 LN = normalize(cross(LU, LV));
    for (int b = 0; b < BOUNCES; b++) {
        int m; float t = march(o, d, 24., m); float3 got = 0; bool ends = false;
        if (b > 0 && sharp) {
            float tl = dot(LC - o, LN) / dot(d, LN);
            if (tl > 0 && (t < 0 || tl < t)) {
                float3 q = o + d * tl - LC; float2 uv = float2(dot(q, LU) / dot(LU, LU), dot(q, LV) / dot(LV, LV));
                if (max(abs(uv.x), abs(uv.y)) < 1.) { got = min(T * LE, float3(b > 1 ? 1.2 : 3.)); ends = true; }
            }
        }
        if (!ends && t < 0) { got = T * env(d); ends = true; }
        if (ends) { if (shines) shine += got; else L += got; break; }
        float3 p = o + d * t;
#ifdef GLASS
        if (m == -1) {
            float3 n = rim(p); bool in = dot(n, d) > 0; if (in) n = -n;
            if (in) T *= pow(tint(p - d * .001), t);
            float3 h = FROST > 0. ? facet(n, FROST, s) : n;
            float eta = in ? IOR : 1. / IOR, c = max(dot(h, -d), .001), k = 1. - eta * eta * (1. - c * c);
            float r0 = (1. - IOR) / (1. + IOR); r0 *= r0; float ct = in ? sqrt(max(k, 0.)) : c;
            float F = k < 0. ? 1. : r0 + (1. - r0) * pow(1. - ct, 5.);
            if (rn(s) < F) { d = reflect(d, h); o = p + n * .0022; } else { d = normalize(eta * d + (eta * c - sqrt(k)) * h); o = p - n * .0022; }
            sharp = true; if (first == -2) first = -1; continue;
        }
#endif
        Mat M = mat(m, p); if (b == 0) first = m;
#ifdef PARTS
        if (b == 0) M.alb = 1;
#endif
        if (any(M.em > 0.)) L += min(T * M.em, float3(4.));
        float3 n = normal(p); if (dot(n, d) > 0) n = -n;
        float nv = max(dot(n, -d), .001); float3 F = M.f0 + (1. - M.f0) * pow(1. - nv, 5.) * (1. - M.rough * .7); o = p + n * .0018;
        if (M.metal < .5) {
            float3 q = LC + LU * (rn(s) * 2. - 1.) + LV * (rn(s) * 2. - 1.), l = q - o; float D = length(l); l /= D;
            float nl = dot(n, l), ll = abs(dot(LN, l));
            if (nl > 0) { float3 g = T * M.alb * (1. - F) * LE * nl * ll * LA / (3.14159 * D * D) * lit(o, l, D - .01); if (shines) shine += g; else L += g; }
        }
        float pS = M.metal > .5 ? 1. : clamp(lum(F) / (lum(F) + lum(M.alb) + .001), .12, .88);
#ifdef PARTS
        if (b == 0) pS = .5;
#endif
        if (rn(s) < pS) {
            d = reflect(d, facet(n, M.rough, s)); if (dot(d, n) <= 0) break; T *= F / pS; sharp = true;
            if (b == 0) shines = true;
        } else { d = spread(n, s); T *= M.alb * (1. - F) / (1. - pS); sharp = false; }
        if (b > 2) { float q = min(max(max(T.x, T.y), max(T.z, .05)), 1.); if (rn(s) > q) break; T /= q; }
    }
#ifndef PARTS
    L += shine;
#endif
    return L;
}
kernel void trace(device float4* acc [[buffer(0)]], constant U& u [[buffer(1)]], uint2 g [[thread_position_in_grid]]) {
    g.y += uint(u.row); uint s = (g.x * 1973u + g.y * 9277u + u.frame * 26699u) | 1u; pcg(s); pcg(s);
    float2 j = float2(g) + float2(rn(s), rn(s)), q = (j / float2(u.w, u.h) - .5) * float2(2, -2) * u.zoom * float2(float(u.w) / float(u.h), 1);
    float3 o = float3(u.cx + u.ex, u.cy + u.ey, u.dist), t = float3(u.cx + q.x, u.cy + q.y, 0), shine; int m;
    float3 c = min(path(o, normalize(t - o), s, m, shine), float3(12.)); uint i = g.y * u.w + g.x, n = u.w * u.h;
    acc[i] += float4(c, 1);
#ifdef PARTS
    acc[n + i] += float4(lum(min(shine, float3(4.))), m == 41, m == 45, m == 42); acc[2 * n + i] += float4(m == 46, 0, 0, 0);
#endif
}
float3 film(float3 x) { return clamp((x * (2.51 * x + .03)) / (x * (2.43 * x + .59) + .14), 0., 1.); }
kernel void finish(device float4* acc [[buffer(0)]], constant U& u [[buffer(1)]], device ushort4* o [[buffer(2)]], uint2 g [[thread_position_in_grid]]) {
    float4 a = acc[g.y * u.w + g.x]; float3 c = film(a.xyz / a.w * u.expo);
    c = select(1.055 * pow(c, 1. / 2.4) - .055, 12.92 * c, c < .0031308);
    o[g.y * u.w + g.x] = ushort4(ushort3(clamp(c, 0., 1.) * 65535. + .5), 65535);
}
