// SPDX-License-Identifier: AGPL-3.0-or-later
// apex.sur's wallpapers: reliefs seen from above. SCENE says which. FORM is 0 for a phone, 1 for a wide screen.
// A phone shows -0.74 to 0.74 across and -1.6 to 1.6 up; a wide screen -1.6 (16:10) or -1.78 (16:9) and -1 to 1.
#define PUT(D, Z, H, R, M) { float c_ = extr((D), p.z - (Z), (H), (R)); if (c_ < d) { d = c_; m = (M); } }
inline float hash(float2 p) { float3 q = fract(float3(p.xyx) * .1031); q += dot(q, q.yzx + 33.33); return fract((q.x + q.y) * q.z); }
inline float noise(float2 p) {
    float2 i = floor(p), f = fract(p); f = f * f * f * (f * (f * 6. - 15.) + 10.);
    return mix(mix(hash(i), hash(i + float2(1, 0)), f.x), mix(hash(i + float2(0, 1)), hash(i + 1.), f.x), f.y);
}
inline float3 rgb(int c) { float3 v = float3(c >> 16 & 255, c >> 8 & 255, c & 255) / 255.; return pow(v, 2.2); }
// The mark, as in the logo: where each star is, and how large. The last but one is the small one.
constant float3 STARS[5] = {float3(.069, .638, .194), float3(-.487, .119, .206), float3(.525, .238, .169), float3(.350, -.181, .094), float3(-.069, -.575, .256)};

#ifdef LOGO // the mark in drops, `size` large, and the name, `width` wide, both around 0 on a floor at 0
float mark(float3 p, float size, thread int& which) {
    float d = 1e9; for (int i = 0; i < 5; i++) { float r = STARS[i].z; float c = (length(float3(p.xy / size - STARS[i].xy, (p.z / size - r * .22) * 1.75)) - r) * .57 * size; if (c < d) { d = c; which = i; } } return d;
}
float word(float2 p, float width) {
    float2 n = float2(WORD_SIZE), q = float2(p.x / width + .5, .5 - p.y / width * n.x / n.y) * n - .5, c = clamp(q, 0., n - 1.001), f = fract(c); int2 i = int2(c); int k = i.y * WORD_SIZE.x + i.x;
    float v = mix(mix(float(WORD[k]), float(WORD[k + 1]), f.x), mix(float(WORD[k + WORD_SIZE.x]), float(WORD[k + WORD_SIZE.x + 1]), f.x), f.y) / 32767.;
    return (v * WORD_CAP + length(q - c) / n.x) * width;
}
#endif

#if SCENE == 1 // cruz: the logo itself, black drops on white
constant float S = FORM == 0 ? .92 : .82;
constant float2 AT = FORM == 0 ? float2(0, -.12) : float2(.62, 0);
float solid(float3 p, thread int& m) {
    float3 q = float3((p.xy - AT) / S, p.z / S); float d = q.z; m = 100;
    for (int i = 0; i < 5; i++) {
        float r = STARS[i].z; float2 e = q.xy - STARS[i].xy;
        d = smx(d, -(length(float3(e, q.z - r * 1.1)) - r * 1.36), .10 * r + .02);
        float3 b = float3(e, (q.z - r * .26) * 1.75); float c = (length(b) - r) * .57; if (c < d) { d = c; m = i; }
    }
    return d * S * .85;
}
Mat mat(int m, float3 p) {
    Mat M; M.em = 0; M.metal = 0; M.rough = .6; M.f0 = .04; M.alb = rgb(0xf6f7f8);
    if (m < 5) { M.alb = rgb(0x0b0c0e); M.rough = .10; M.f0 = .04; }
    return M;
}
#elif SCENE == 2 // eclipse: the mark's black stars, each with a light behind it
constant float S = FORM == 0 ? .90 : .80;
constant float2 AT = FORM == 0 ? float2(0, -.12) : float2(.62, 0);
float solid(float3 p, thread int& m) {
    float2 q = (p.xy - AT) / S; float d = p.z; m = 100;
    for (int i = 0; i < 5; i++) {
        float r = STARS[i].z * S, l = length(q - STARS[i].xy) * S - r; PUT(l, .30 * r + .045, .018, .012, i)
        PUT(l + .16 * r, .30 * r + .012, .010, .008, 10 + i)
    }
    return d * .9;
}
Mat mat(int m, float3 p) {
    Mat M; M.em = 0; M.metal = 0; M.rough = .5; M.f0 = .04; M.alb = rgb(0x59616b);
    if (m < 5) { M.alb = rgb(0x050607); M.rough = .30; }
    if (m >= 10 && m < 15) { M.alb = 0; M.f0 = 0; M.em = m == 13 ? rgb(0xbfdcff) * 7. : rgb(0xff8420) * 9.; }
    return M;
}
#elif SCENE == 3 // apice: plates that turn on their way up to one bright point
constant float2 AT = FORM == 0 ? float2(0, -.42) : float2(.62, -.10);
float tri(float2 q, float r) { // a triangle with round corners, r from the middle to a side
    const float k = 1.7320508; q.x = abs(q.x) - r; q.y = q.y + r / k; if (q.x + k * q.y > 0.) q = float2(q.x - k * q.y, -k * q.x - q.y) / 2.; q.x -= clamp(q.x, -2. * r, 0.); return -length(q) * sign(q.y);
}
constant int N = 15;
#ifdef LOGO
constant float TOP = .36;
#else
constant float TOP = .035;
#endif
float solid(float3 p, thread int& m) {
    float d = p.z + .62; m = 100; float2 q = p.xy - AT;
    for (int i = 0; i < N; i++) {
        float t = float(i) / float(N - 1), r = mix(3.3, TOP, pow(t, .60));
        float e = tri(ro(q, 7.5 * (i - N + 1)), r * .92) - r * .30 - .012; PUT(e, -.58 + .078 * i, .032, .012, i)
    }
#ifdef LOGO
    int k = 0; float c = mark(p - float3(AT + float2(-.005, .005), -.58 + .078 * (N - 1) + .032), .27, k); if (c < d) { d = c; m = 60 + k; }
#endif
    return d * .9;
}
Mat mat(int m, float3 p) {
    Mat M; M.em = 0; M.metal = 1; M.rough = .34; M.alb = 0; float t = saturate(float(m) / float(N - 1));
    M.f0 = mix(rgb(0x2c3641), rgb(0xb9c6d3), pow(t, 1.15)); 
#ifdef LOGO
    if (m >= 60 && m < 65) { M.metal = 0; M.alb = rgb(0x0b0c0e); M.f0 = .045; M.rough = .10; t = 0; } if (m == 63) { M.metal = 1; M.f0 = rgb(0xffa62b); M.rough = .24; }
#else
    if (m == N - 1) { M.f0 = rgb(0xffa62b); M.rough = .24; }
#endif
    if (m == 100) M.f0 = rgb(0x1b2128);
    return M;
}
#elif SCENE == 4 // sur: the continent with the south up, in layers
constant int K = 62;
constant float2 LAND[K] = { // longitude and latitude along the coast, from Panama by the Caribbean and the Atlantic
    float2(-77.3, 8.6), float2(-75.6, 10.6), float2(-74.2, 11.3), float2(-71.7, 12.4), float2(-71.4, 11.0), float2(-70.2, 11.9), float2(-68.2, 10.8), float2(-65.8, 10.2), float2(-62.7, 10.7), float2(-61.0, 9.5), float2(-60.0, 8.4),
    float2(-57.5, 6.3), float2(-54.0, 5.8), float2(-51.8, 4.6), float2(-50.6, 1.8), float2(-50.0, .4), float2(-48.4, -.7), float2(-46.0, -1.1), float2(-44.3, -2.6), float2(-41.5, -2.9), float2(-39.0, -3.3), float2(-37.2, -4.7), float2(-35.4, -5.2), float2(-34.8, -7.2),
    float2(-35.3, -9.3), float2(-37.1, -11.2), float2(-38.6, -13.1), float2(-39.0, -15.5), float2(-39.3, -17.8), float2(-40.2, -20.2), float2(-41.0, -22.0), float2(-43.2, -23.0), float2(-45.4, -23.8), float2(-48.2, -25.6), float2(-48.7, -28.3), float2(-50.3, -30.3), float2(-52.2, -32.4), float2(-53.8, -34.3),
    float2(-56.2, -34.9), float2(-58.4, -34.1), float2(-57.2, -36.2), float2(-57.8, -38.2), float2(-62.2, -38.9), float2(-62.5, -40.9), float2(-65.0, -41.0), float2(-63.8, -42.7), float2(-65.5, -45.0), float2(-67.5, -46.2), float2(-65.8, -47.9), float2(-68.8, -50.2), float2(-68.4, -52.4), float2(-65.4, -54.7),
    float2(-69.0, -55.4), float2(-73.6, -52.6), float2(-75.4, -47.5), float2(-73.6, -41.5), float2(-73.2, -37.2), float2(-71.5, -31.0), float2(-70.3, -20.0), float2(-76.2, -14.0), float2(-81.0, -5.2), float2(-78.8, 2.0) };
#ifdef LOGO
constant float SEAT = -.05;
#else
constant float SEAT = -.16;
#endif
constant float S = FORM == 0 ? .0268 : .0245;
constant float2 AT = FORM == 0 ? float2(0, SEAT) : float2(.70, 0);
constant int A = 13;
constant float2 ANDES[A] = { float2(-72.4, 9.4), float2(-74.8, 5.6), float2(-77.4, 1.0), float2(-78.8, -3.0), float2(-77.6, -8.5), float2(-74.6, -13.0), float2(-69.6, -17.0), float2(-67.4, -22.0), float2(-69.0, -28.5), float2(-70.0, -34.0), float2(-71.4, -40.0), float2(-73.0, -47.5), float2(-71.0, -53.2) };
float2 place(float2 q) { // where on Earth, with the south up: half a turn. The coast is made as rough as coasts are.
    q = (q - AT) / S; q = float2(-q.x * 1.04 - 59., -q.y - 22.); float2 w = 0; float a = 1.7, f = .30;
    for (int i = 0; i < 3; i++) { w += a * (float2(noise(q * f + 7.), noise(q * f + 31.)) - .5); a *= .42; f *= 2.0; } return q + w;
}
float land(float2 q) {
    float d = 1e9, s = 1.;
    for (int i = 0, j = K - 1; i < K; j = i++) {
        float2 e = LAND[j] - LAND[i], w = q - LAND[i], b = w - e * saturate(dot(w, e) / dot(e, e)); d = min(d, dot(b, b));
        bool a = q.y >= LAND[i].y, c = q.y < LAND[j].y, f = e.x * w.y > e.y * w.x; if ((a && c && f) || (!a && !c && !f)) s = -s;
    }
    return s * sqrt(d);
}
constant float SEA[6] = {13., 9.6, 6.8, 4.5, 2.7, 1.3}, HIGH[5] = {4.4, 3.1, 2.1, 1.25, .55};
float solid(float3 p, thread int& m) {
    float2 q = place(p.xy); float l = land(q) - .25, d = p.z + .30; m = 100;
    for (int i = 0; i < 6; i++) PUT((l - SEA[i]) * S * .75, -.27 + .034 * i, .020, .007, i) // the sea goes down in steps
    PUT((l - .34) * S * .75, -.055, .020, .007, 6)
    PUT((l + .10) * S * .75, -.030, .020, .007, 7)
    float a = 1e9; for (int i = 0; i < A - 1; i++) a = min(a, seg(q, ANDES[i], ANDES[i + 1]));
    a += 1.9 * (noise(q * .55 + 3.) - .5) + .9 * (noise(q * 1.3 + 9.) - .5); float t = 1. - .45 * smoothstep(-32., -46., q.y);
    float g = length((q - float2(-45.5, -17.5)) * float2(1., .62)) + 2.6 * (noise(q * .4 + 5.) - .5), h = length((q - float2(-61., 4.6)) * float2(.5, 1.)) + 1.6 * (noise(q * .5 + 15.) - .5);
    PUT(max(min(g - 5.2, h - 1.9), l + .9) * S * .6, -.008, .018, .007, 8) // the old highlands in the east and the north
    PUT(max(g - 3.0, l + 1.8) * S * .6, .012, .018, .007, 9)
    for (int i = 0; i < 5; i++) PUT(max(a - HIGH[i] * t, l + .5) * S * .6, -.004 + .026 * i, .020, .007, 8 + i)
#ifdef LOGO
    float2 at = FORM == 0 ? float2(0, -1.385) : float2(-.90, 0); float z = FORM == 0 ? .56 : 1.; int k = 0;
    float c = mark(p - float3(at + float2(-.44, -.004) * z, -.30), .165 * z, k); if (c < d) { d = c; m = 60 + k; }
    PUT(word(p.xy - at - float2(.13, -.012) * z, .84 * z), -.30, .030 * z, .006, 60)
#endif
    return d * .8;
}
Mat mat(int m, float3 p) {
    Mat M; M.em = 0; M.metal = 1; M.rough = .36; M.alb = 0; M.f0 = rgb(0x323c47);
    if (m < 6) M.f0 = mix(rgb(0x36424e), rgb(0x5a6a7a), float(m) / 5.);
    if (m == 6) { M.f0 = rgb(0xffa125); M.rough = .28; }
    if (m >= 60 && m < 65) { M.f0 = m == 63 ? rgb(0xffa125) : rgb(0xe6eef6); M.rough = .30; }
    if (m > 6 && m < 13) M.f0 = mix(rgb(0x7d8b99), rgb(0xe6eef6), float(m - 7) / 5.);
    return M;
}
#elif SCENE == 5 // rocio: the mark in drops of water, over a dawn
#define GLASS
#define IOR 1.36
#define FROST .0
#define BOUNCES 10
constant float S = FORM == 0 ? .98 : .88;
constant float2 AT = FORM == 0 ? float2(0, -.10) : float2(.60, 0);
float solid(float3 p, thread int& m) { m = 1; return p.z; }
float glass(float3 p) {
    float3 q = float3((p.xy - AT) / S, p.z / S); float d = 1e9;
    for (int i = 0; i < 5; i++) { float r = STARS[i].z * 1.06; float3 e = float3(q.xy - STARS[i].xy, (q.z - r * .06) * 1.7); d = min(d, (length(e) - r) * .58); }
    return d * S;
}
float3 tint(float3 p) { return float3(.92, .97, 1.); }
Mat mat(int m, float3 p) {
    Mat M; M.em = 0; M.metal = 0; M.rough = .42; M.f0 = .04; float2 t = ro(p.xy, -24.); float v = t.y * (FORM == 0 ? .30 : .42) + .5 + .05 * sin(t.x * 1.6);
    float3 a = rgb(0xffc05a), b = rgb(0xec6a3c), c = rgb(0x3c4f78), e = rgb(0x111a28);
    M.alb = v < .32 ? mix(a, b, smoothstep(-.05, .32, v)) : v < .62 ? mix(b, c, smoothstep(.32, .62, v)) : mix(c, e, smoothstep(.62, 1., v));
    return M;
}
#elif SCENE == 6 // estelas: the night turning around the south
constant float2 AT = FORM == 0 ? float2(-.22, -.62) : float2(.74, -.36);
constant float GAP = .062;
#ifdef LOGO
constant float FIRST = 7.;
#else
constant float FIRST = 1.;
#endif
float solid(float3 p, thread int& m) {
    float2 q = p.xy - AT; float l = length(q), a = atan2(q.y, q.x) / 6.2831853 + .5, d = p.z; m = 100; float g = floor(l / GAP);
    for (int k = -1; k < 2; k++) {
        float i = g + k; if (i < FIRST) continue; float r = (i + .5) * GAP, h = hash(float2(i, 3.)), from = hash(float2(i, 7.)), len = .16 + .30 * hash(float2(i, 11.)), thick = .006 + .015 * h * h;
        for (int half_ = 0; half_ < 2; half_++) { // two on every ring
            float mid = fract(from + .5 * half_), x = a - mid; x -= round(x); float over = max(abs(x) - len * .42, 0.) * 6.2831853 * r;
            float c = length(float3(l - r, over, p.z - thick * .35)) - thick; if (c < d) { d = c; m = hash(float2(i, 19. + half_)) > .86 ? 51 : 50; }
        }
    }
#ifdef LOGO
    int k = 0; float b = mark(p - float3(AT - float2(.01, .012), 0), .38, k); if (b < d) { d = b; m = k == 3 ? 52 : 50; }
#else
    float b = length(float3(q, p.z - .012)) - .030; if (b < d) { d = b; m = 52; }
#endif
    return d * .8;
}
Mat mat(int m, float3 p) {
    Mat M; M.em = 0; M.metal = 1; M.rough = .22; M.alb = 0; M.f0 = rgb(0xc4d0dc);
    if (m == 51 || m == 52) M.f0 = rgb(0xffa52a);
    if (m == 100) { M.metal = 0; M.rough = .38; M.f0 = .05; M.alb = rgb(0x161b21); }
    return M;
}
#endif

#if SCENE == 2 // mostly the light in the wells
constant float3 LC = float3(-4.0, 2.7, 3.0), LU = float3(.35, 1.25, 0), LV = float3(.55, 0, .85), LE = float3(1) * .9;
#else
constant float3 LC = float3(-4.0, 2.7, 3.0), LU = float3(.35, 1.25, 0), LV = float3(.55, 0, .85), LE = float3(1) * 5.6;
#endif
float3 env(float3 d) {
    float s = smoothstep(.30, .98, dot(d, normalize(float3(-.70, .55, .45)))), b = smoothstep(.70, .98, dot(d, normalize(float3(.62, .62, .48))));
#if SCENE == 2
    return float3(.03 + .015 * d.y + .16 * s + .03 * b) * float3(.90, .98, 1.08);
#endif
    return float3(.10 + .06 * d.y + .85 * s + .14 * b) * float3(.95, 1., 1.06);
}
