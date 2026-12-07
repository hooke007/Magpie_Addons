# Magpie_Effects

给 [Magpie](https://github.com/Blinue/Magpie) 用的一些正经或娱乐的效果。

# 手动导入示例

1. 将 `xxx.hlsl` 复制到 Magpie 目录下的 `effects` 文件夹。
2. 重新启动 Magpie 即可自动扫描新导入的效果。
3. 在缩放模式的效果列表中添加 `xxx`，并按需要调整参数。

# 文件说明

## Clarity

增强画面中间调的局部对比度（清晰度）。

| Param | 说明 |
| --- | --- |
| Radius | 效果作用半径，可选 0、1、2、3、4 |
| Offset | 对模糊半径的附加调整 |
| Blend Mode | 清晰度遮罩叠加回原图时使用的混合模式：0 Soft Light 1 Overlay 2 Hard Light 3 Multiply 4 Vivid Light 5 Linear Light 6 Addition |
| Blend If Dark | 低于该亮度的像素将被排除在效果之外；设为 50 可只作用于中间调。 |
| Blend If Light | 高于该亮度的像素将被排除在效果之外；设为 205 可只作用于中间调。 |
| View BlendIf Mask | 是否显示 BlendIf 所用的遮罩；黑色区域不会被应用效果。 |
| Strength | 效果的整体强度 |
| Dark Intensity | 暗部光晕的强度 |
| Light Intensity | 亮部光晕的强度 |
| View Mask | 是否显示生成效果所用的遮罩 |

## Crosshair

在画面中心绘制一个可配置的准心。

| Param | 说明 |
| --- | --- |
| Red / Green / Blue | 准心的红、绿、蓝分量，均为 0 到 255 的整数。 |
| Opacity | 不透明度，0 到 255 的整数；0 为完全透明，255 为完全不透明。 |
| Size | 尺寸，单位为输出像素。十字和斜叉表示从中心到末端的长度；圆和圆环表示半径；方框表示半边长。 |
| Thickness | 线条粗细，单位为输出像素。实心圆不使用此项。 |
| Center Gap | 十字或斜叉中心留空的长度，单位为输出像素；其他形状不使用此项。 |
| Shape | 形状编号：0 十字 1 斜叉 2 实心圆 3 圆环 4 方框 |

## Edge

缩放与锐化

| Param | 说明 |
| --- | --- |
| Sharpness | 锐化强度，0 到 1 的浮点数；为 0 时关闭。 |
| Mode | 放大模式：0 Quality 1 Perf 2 Nearest 3 Competitive |
| Beautify | 是否启用色彩美化 |

## HEQ

高级EQ

| Param | 说明 |
| --- | --- |
| Brightness | 调整感知亮度，正值变亮，负值变暗。 |
| Contrast | 调整对比度。 |
| Saturation | 调整饱和度；-100 为灰度。 |
| Hue | 调整色相。 |
| Gamma | 调整输出伽马曲线；负值提亮中间调，正值压暗中间调。 |
| Temperature | 调整色温；负值偏冷，正值偏暖。 |
| Channel Red | 调整红色通道强度。 |
| Channel Green | 调整绿色通道强度。 |
| Channel Blue | 调整蓝色通道强度。 |
| Invert | 开启反色。 |

## kSSIM_dscale

缩小到目标分辨率
