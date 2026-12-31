#version 440
// Liquid glass digits: `mask` is the rendered text, `src` the wallpaper behind the whole screen.
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec2 itemSize;
    vec2 itemPos;
    vec2 screenSize;
    float rim;
};
layout(binding = 1) uniform sampler2D mask;
layout(binding = 2) uniform sampler2D src;

void main() {
    vec2 uv = qt_TexCoord0, px = uv * itemSize;
    float a = texture(mask, uv).a;
    // Two rings of samples give coverage (how deep inside) and the outward normal.
    float cover = 0.0;
    vec2 n = vec2(0.0);
    for (int i = 0; i < 48; i++) {
        float t = float(i) * 0.1308997;
        vec2 d = vec2(cos(t), sin(t));
        for (int j = 1; j <= 5; j++) {
            float v = texture(mask, uv + d * rim * (float(j) * 0.2) / itemSize).a;
            cover += v;
            n -= d * v;
        }
    }
    cover /= 240.0;
    float edge = a * clamp((1.0 - cover) * 2.2, 0.0, 1.0);
    float len = length(n);
    n = n / max(len, 12.0);
    vec2 at = itemPos + px + n * edge * rim * 2.0;
    vec3 col = vec3(texture(src, (at + n * edge * 4.0) / screenSize).r,
                    texture(src, at / screenSize).g,
                    texture(src, (at - n * edge * 4.0) / screenSize).b);
    col = mix(col * 1.15, vec3(1.0), 0.34);                      // milky body
    float lit = pow(abs(dot(n, normalize(vec2(-0.6, -0.8)))), 3.0);
    col = mix(col, vec3(1.0), edge * edge * (0.25 + 0.7 * lit));  // bright rim, lit from top-left
    float alpha = a * 0.95;
    fragColor = vec4(col * alpha, alpha) * qt_Opacity;
}
