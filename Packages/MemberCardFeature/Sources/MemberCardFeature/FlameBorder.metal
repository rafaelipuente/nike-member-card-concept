#include <metal_stdlib>
#include <SwiftUI/SwiftUI.h>
using namespace metal;

static float flameHash(float2 p) {
    return fract(sin(dot(p, float2(127.1, 311.7))) * 43758.5453);
}

static float flameNoise(float2 p) {
    float2 i = floor(p);
    float2 f = fract(p);
    float a = flameHash(i);
    float b = flameHash(i + float2(1.0, 0.0));
    float c = flameHash(i + float2(0.0, 1.0));
    float d = flameHash(i + float2(1.0, 1.0));
    float2 u = f * f * (3.0 - 2.0 * f);
    return mix(mix(a, b, u.x), mix(c, d, u.x), u.y);
}

static float flameFbm(float2 p) {
    float value = 0.0;
    float weight = 0.5;
    for (int octave = 0; octave < 4; octave++) {
        value += weight * flameNoise(p);
        p = p * 2.03 + float2(1.7, 9.2);
        weight *= 0.5;
    }
    return value;
}

static float roundedBox(float2 p, float2 halfSize, float radius) {
    float2 q = abs(p) - halfSize + radius;
    return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - radius;
}

[[ stitchable ]] half4 flameBorder(float2 position, SwiftUI::Layer layer, float2 size, float time, float flare) {
    float2 halfSize = size * 0.5;
    float radius = min(size.x, size.y) * 0.095;
    float dist = roundedBox(position - halfSize, halfSize, radius);
    float rim = smoothstep(4.0, -1.0, dist) * smoothstep(-22.0, -5.0, dist);
    float2 drift = float2(0.0, -time * 0.42);
    float field = flameFbm(position * 0.04 + drift);
    float ember = smoothstep(0.48, 0.84, field);
    float heat = rim * (0.55 + 0.45 * ember) * (0.75 + flare * 0.85);

    float2 sample = position;
    sample.x += (field - 0.5) * rim * (1.0 + 2.4 * flare);
    sample.y += (flameNoise(position * 0.05 + drift) - 0.5) * rim * (0.8 + 1.8 * flare);
    half4 base = layer.sample(sample);

    half3 coal = half3(0.42, 0.10, 0.04);
    half3 glow = half3(1.0, 0.58, 0.22);
    half3 fire = mix(coal, glow, half(ember));
    half3 rgb = base.rgb + fire * half(heat);
    half alpha = max(base.a, half(heat * 0.9));
    return half4(rgb, alpha);
}
