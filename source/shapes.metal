// SPDX-License-Identifier: AGPL-3.0-or-later
// What the scenes are made of.
#include <metal_stdlib>
using namespace metal;
struct U { uint w, h, frame, spp; float cx, cy, zoom, dist; float ex, ey, expo, row; };
struct Mat { float3 alb; float3 f0; float rough; float metal; float3 em; };
inline float rad(float d) { return d * 0.017453293; }
inline uint pcg(thread uint& s) { s = s * 747796405u + 2891336453u; uint w = ((s >> ((s >> 28) + 4u)) ^ s) * 277803737u; return (w >> 22) ^ w; }
inline float rn(thread uint& s) { return float(pcg(s) >> 8) / 16777216.0; }
inline float2 ro(float2 p, float deg) { float a = rad(deg), c = cos(a), s = sin(a); return float2(c * p.x + s * p.y, -s * p.x + c * p.y); }
inline float box2(float2 p, float2 b) { float2 q = abs(p) - b; return length(max(q, 0.)) + min(max(q.x, q.y), 0.); }
// A box with round corners, a line with round ends, and a flat shape made `h` high to each side with an edge of `r`.
inline float rb(float2 p, float2 c, float2 b, float r) { return box2(p - c, b - r) - r; }
inline float seg(float2 p, float2 a, float2 b) { float2 q = p - a, e = b - a; return length(q - e * clamp(dot(q, e) / dot(e, e), 0., 1.)); }
inline float extr(float d, float z, float h, float r) { float2 w = float2(d + r, abs(z) - h + r); return min(max(w.x, w.y), 0.) + length(max(w, 0.)) - r; }
inline float sup(float2 p, float R) { float2 q = abs(p) / R; float n = 4.8; return (pow(pow(q.x, n) + pow(q.y, n), 1. / n) - 1.) * R; }
// Both together with a soft joint, and one without the other.
inline float smn(float a, float b, float k) { float h = max(k - abs(a - b), 0.) / k; return min(a, b) - h * h * k * .25; }
inline float smx(float a, float b, float k) { return -smn(-a, -b, k); }
inline float tri(float2 p, float2 a, float2 b, float2 c) {
    float2 e0 = b - a, e1 = c - b, e2 = a - c, v0 = p - a, v1 = p - b, v2 = p - c;
    float2 q0 = v0 - e0 * clamp(dot(v0, e0) / dot(e0, e0), 0., 1.), q1 = v1 - e1 * clamp(dot(v1, e1) / dot(e1, e1), 0., 1.), q2 = v2 - e2 * clamp(dot(v2, e2) / dot(e2, e2), 0., 1.);
    float s = sign(e0.x * e2.y - e0.y * e2.x);
    float2 d = min(min(float2(dot(q0, q0), s * (v0.x * e0.y - v0.y * e0.x)), float2(dot(q1, q1), s * (v1.x * e1.y - v1.y * e1.x))), float2(dot(q2, q2), s * (v2.x * e2.y - v2.y * e2.x)));
    return -sqrt(d.x) * sign(d.y);
}
// A telephone's handset, open to the upper right. It is drawn straight and then bent around a point, so that its
// back is one curve from end to end: `thick` is half of the grip, and the two cups only grow inwards.
inline float handset(float2 q, float thick, float cup) {
    float2 t = ro(q - float2(.055, .055), -45.), c = t - float2(0, .62); float R = 1.00;
    float2 u = float2(abs(atan2(c.x, -c.y)) * R, R - length(c));
    float grip = rb(u, float2(0, thick), float2(.78, thick), thick * .8), end = rb(u, float2(.78 - cup, .235), float2(cup, .235), .095);
    // Where both end at the same line the soft joint would bulge, so that line cuts it.
    return max(smn(grip, end, .15), rb(u, float2(0, .235), float2(.78, .235), .10)) * .86;
}
