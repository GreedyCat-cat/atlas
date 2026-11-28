#version 460 core
precision highp float;

#include <flutter/runtime_effect.glsl>

// 液态玻璃焦点层：指尖水波扩散 + 陀螺仪斜向镜面扫光。
//
// Uniform 顺序（Flutter FragmentShader.setFloat 的下标，vec2 占两个槽位）：
//   0,1   uSize      画布尺寸（px）
//   2     uTime      秒，驱动水波与呼吸
//   3,4   uTouch     手指位置（归一化 0..1）
//   5,6   uTilt      重力倾角（-1..1）
//   7,8,9 uTint      环境色（线性 RGB 0..1）
//   10    uIntensity 0..1，聚焦淡入淡出
uniform vec2 uSize;
uniform float uTime;
uniform vec2 uTouch;
uniform vec2 uTilt;
uniform vec3 uTint;
uniform float uIntensity;

out vec4 fragColor;

void main() {
    vec2 fragCoord = FlutterFragCoord().xy;
    vec2 size = max(uSize, vec2(1.0));
    vec2 uv = fragCoord / size;

    // 以较短边为基准保持水波为圆形，避免卡片宽高比拉伸。
    vec2 aspect = vec2(size.x / size.y, 1.0);

    // 1) 指尖水波：同心环 + 快速衰减，只影响手指附近的表面
    vec2 touchDelta = (uv - uTouch) * aspect;
    float touchDist = length(touchDelta);
    float wave = sin(touchDist * 18.0 - uTime * 2.4) * 0.5 + 0.5;
    float ring = smoothstep(0.55, 0.98, wave);
    float ripple = ring * exp(-touchDist * 5.5) * uIntensity;

    // 2) 陀螺仪斜向扫光：沿固定对角线滑动的高斯光带
    vec2 sweepDir = normalize(vec2(0.62, 1.0));
    float sweepAxis = dot(uv - 0.5, sweepDir) + uTilt.x * 0.16 + uTilt.y * 0.10;
    float sweep = exp(-pow(sweepAxis * 3.0, 2.0));

    // 3) 顶部高光脊线（模拟玻璃折射受光面）
    float ridge = smoothstep(0.0, 0.10, uv.y) * (1.0 - smoothstep(0.10, 0.30, uv.y));

    // 4) 细颗粒，抵消大面积渐变的色带
    float grain = fract(sin(dot(fragCoord, vec2(12.9898, 78.233))) * 43758.5453) - 0.5;

    float highlight = clamp(ripple * 0.95 + sweep * 0.42 + ridge * 0.30, 0.0, 1.0);

    // 仅在「手指水波」与「陀螺仪光带」处叠加冷调折射，其余表面完全透明，
    // 保持卡片本身的白色玻璃观感。
    float band = clamp(ripple + sweep * 0.22, 0.0, 1.0);
    vec3 refraction = mix(uTint, vec3(0.66, 0.84, 0.98), 0.55);
    vec3 color = mix(refraction, vec3(1.0), 0.55 + 0.35 * highlight) + grain * 0.02;

    float alpha = clamp(band * 0.32, 0.0, 0.36) * uIntensity;
    fragColor = vec4(color * alpha, alpha);
}
