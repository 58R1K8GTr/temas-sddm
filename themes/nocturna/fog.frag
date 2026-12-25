#version 440

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float uTime;
    vec2 uResolution;
};

layout(binding = 1) uniform sampler2D uWallpaper;

float hash(vec2 p) {
    p = fract(p * vec2(123.34, 456.21));
    p += dot(p, p + 45.32);
    return fract(p.x * p.y);
}

float valueNoise(vec2 p) {
    vec2 i = floor(p);
    vec2 f = fract(p);
    vec2 u = f * f * (3.0 - 2.0 * f);

    float a = hash(i);
    float b = hash(i + vec2(1.0, 0.0));
    float c = hash(i + vec2(0.0, 1.0));
    float d = hash(i + vec2(1.0, 1.0));

    return mix(mix(a, b, u.x), mix(c, d, u.x), u.y);
}

float fbm(vec2 p) {
    float value = 0.0;
    float amp = 0.5;
    mat2 rot = mat2(0.80, 0.60, -0.60, 0.80);
    for (int i = 0; i < 5; i++) {
        value += amp * valueNoise(p);
        p = rot * p * 2.03 + vec2(17.1, 31.7);
        amp *= 0.5;
    }
    return value;
}

void main() {
    vec2 uv = qt_TexCoord0;
    vec2 aspect = vec2(max(uResolution.x / max(uResolution.y, 1.0), 1.0), 1.0);
    vec2 p = uv * aspect;

    // Noticeable drifting speed so the mist visibly rolls across the cathedral
    float t = uTime * 0.16;

    // Domain-warped FBM for organic swirling storm fog banks
    vec2 warp = vec2(
        fbm(p * 1.45 + vec2(t * 0.85, -t * 0.28)),
        fbm(p * 1.35 + vec2(-t * 0.65, t * 0.35) + vec2(4.2, 1.9))
    );

    float n1 = fbm(p * 2.0 + warp * 1.45 + vec2(t * 1.10, -t * 0.16));
    float n2 = fbm(p * 3.1 - warp * 0.95 + vec2(-t * 0.82, t * 0.24) + vec2(7.3, 2.8));

    // Combine opposing layers so clear windows open and close dynamically
    float density = n1 * 0.62 + n2 * 0.38;

    // Sharp contrast: clear gaps reveal the cathedral; thick banks veil it completely
    float fogMask = smoothstep(0.36, 0.68, density);

    // Stronger lower mist while sweeping banks drift across upper sky too
    float verticalBias = mix(0.85, 1.18, smoothstep(0.0, 1.0, uv.y));
    fogMask = clamp(fogMask * verticalBias, 0.0, 1.0);

    vec3 bg = texture(uWallpaper, uv).rgb;

    // Moonlit cold blue-grey storm mist so it clearly contrasts against the dark cathedral
    vec3 mistShadow = vec3(0.09, 0.13, 0.22);
    vec3 mistHighlight = vec3(0.36, 0.45, 0.64);
    vec3 fogColor = mix(mistShadow, mistHighlight, smoothstep(0.28, 0.78, n2));

    // Blend wallpaper with rolling mist clouds
    vec3 composed = mix(bg, fogColor, fogMask * 0.90);

    fragColor = vec4(composed, 1.0) * qt_Opacity;
}
