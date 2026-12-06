# YouJustSay 图标

当前版本使用统一重绘的纯矢量 SVG 源图（基于原 Y 形流动线条与青色声波点缀设计优化）：

- **统一矢量源图**保存在 `docs/icon-source/vector/` 与 `Resources/AppIcon.icon/Assets/`，所有外观变体共享完全一致的 `1024 × 1024` 立方贝塞尔曲线几何路径：
  - **亮色前景**（`VoiceYLight.svg`）：透明底，炭黑主体 `#18191B` + 青色声波 `#00C9E2`，搭配底板 `#FAF8F4`（`srgb:0.9804,0.9725,0.9569,1`）。
  - **暗色前景**（`VoiceYDark.svg`）：透明底，暖米白主体 `#F6F4EE` + 亮青声波 `#05D3EC`，搭配底板 `#17181A`（`srgb:0.0902,0.0941,0.1020,1`）。
  - **着色 / 单色前景**（`VoiceYTinted.svg`）：透明底，纯白主体 `#FFFFFF` + 68% 不透明度波浪点缀，适配 macOS Tinted / Clear 图标外观。
- **线条与几何优化**：
  - 消除原位图生成方案中双环折角、笔画粗细不均、连接处凹口以及青色过渡边缘模糊等问题。
  - 采用连续内镂空与圆润中舌、平滑均匀的双环笔宽，以及主干与青色声波处严格 $G^1$ 切线连续的无缝衔接。
  - 透明背景前景层与 `icon.json` 底板颜色完全统一，消除原位图缩放在底板上造成的边缘色差。
- **工程输出**：
  - macOS 应用通过 `Resources/AppIcon.icon`（`scale: 0.86`，关闭 `glass`、`specular`、`translucency`、`shadow`）直接由 `xcrun actool` 从 SVG 编译为 `Assets.car`（含 Light / Dark / Tinted 三套外观）与 `AppIcon.icns`。
  - 官网与文档使用的 `website/assets/app-icon.png`（亮色）与 `website/assets/app-icon-dark.png`（暗色）由对应全底色 SVG 源图直接光栅化为 1024 × 1024 PNG；`Resources/AppIcon.icon/Assets/VoiceYLight.png` 与 `VoiceYDark.png` 同步更新为字节一致的副本。
  - `docs/icon-source/selection.json` 记录全部矢量与 PNG 文件的路径、色值、尺寸与 SHA-256。原位图草稿仍保留于 `docs/icon-source/high-resolution-draft/` 作历史归档。
