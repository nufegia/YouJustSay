# YouJustSay · 你就说 1.0.14

- 修复部分 Chromium/Electron 应用及富文本编辑器无法识别选中文字的问题：优先读取辅助功能选区并自动激活 `AXManualAccessibility`，在应用未暴露选区时通过临时 `Cmd+C` 无损读取并完整还原原有剪贴板内容（含文本、图片、文件引用等所有格式）。
- 全面重绘应用图标：采用统一 `1024 × 1024` 矢量 SVG 源图，新增支持 macOS Light / Dark / Tinted 三套外观，优化双环线条平滑度与青色声波衔接边缘，并同步更新官网图标资源。

适用于 Apple 芯片 Mac，macOS 14 或更新版本。应用使用 Apple Developer ID 签名并经过苹果公证，支持应用内检查更新。
