<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="website/assets/app-icon-dark.png" />
    <img src="website/assets/app-icon.png" alt="你就说应用图标" width="96" height="96" />
  </picture>
</p>

<h1 align="center">你就说 · YouJustSay</h1>

<p align="center"><strong>想说的，直接变成写好的。</strong></p>

<p align="center">
  原生 macOS 语音输入与选中润色工具。<br />
  按 <code>Fn</code> 开口说话，文字落到光标处；选中文字按 <code>Fn + 空格</code>，直接整理已有表达。
</p>

<p align="center">
  <a href="https://github.com/nufegia/YouJustSay/releases/latest"><strong>下载 Mac 版 (1.0.14) →</strong></a>
  &nbsp; · &nbsp;
  <a href="https://nufegia.github.io/YouJustSay/">产品官网</a>
  &nbsp; · &nbsp;
  <a href="docs/INSTALL.zh-CN.md">安装指南</a>
  &nbsp; · &nbsp;
  <a href="#界面预览">界面预览</a>
</p>

<p align="center"><sub>macOS 14+ · Apple 芯片 · 开源免费（MIT）· Apple Developer ID 签名公证 · 自备 API 密钥</sub></p>

---

> **你说：**“周六想去海边，早上八点出发吧，哦不，九点，太早起不来。带上相机，还有那个充电宝。要是下雨就不去了，改在家看电影。”<br />
> **整理后：**“周六想去海边，早上九点出发，带上相机和充电宝。如果下雨，就改在家看电影。”

<sub>停止录音后转写并按需整理，不提供边说边出字的实时识别；也可关闭整理，直接输出原文。</sub>

## 1.0.14 更新亮点

- **选中润色全面兼容更多应用**：优先通过辅助功能读取并自动激活 Chromium/Electron 应用的 `AXManualAccessibility`；在富文本或自研编辑器未暴露选区时，自动通过临时 `Cmd+C` 兜底获取选区，并**无损备份和还原原有剪贴板**（保留文本、图片、文件引用等所有格式）。
- **应用图标全面矢量重绘**：采用统一 `1024 × 1024` SVG 路径重绘，新增支持 macOS **Light / Dark / Tinted** 三套外观，优化线条平滑度与青色声波边缘，并同步更新官网图标资源。

[下载 1.0.14](https://github.com/nufegia/YouJustSay/releases/tag/v1.0.14) · [完整更新说明](docs/RELEASE-1.0.14.zh-CN.md)

## 核心特性

| 特性 | 说明 |
| --- | --- |
| **保留原有输入法** | 无需替换五笔、RIME 或拼音，按 `Fn` 随时唤起语音输入；支持自动粘贴、模拟键入、仅复制三种上屏方式。 |
| **选中文字一键润色** | 选中已有文本后按 `Fn + 空格` 即可按所选风格改写，兼容原生输入框、Chromium/Electron 桌面应用与网页富文本编辑器，不破坏原有剪贴板。 |
| **三种文字整理风格** | 基础整理（去口水词）、轻度润色（修语病）、高度结构化（分段列点），也可关闭整理直接输入原文。 |
| **免费开源，无应用订阅** | 无需注册账号，不收应用月租；接入自己的 API Key，费用由所选服务商按实际用量收取。 |
| **原生 macOS 体验** | 轻量浅色/深色浮条，支持按住说话或单击切换，`Esc` 取消后 5 秒内可恢复，内置 Sparkle 应用内更新。 |

## 支持的服务商

语音识别与文字整理可独立选择、自由混搭：

| 用途 | 服务商 | 模型与说明 |
| --- | --- | --- |
| **语音识别** | **OpenAI** | `gpt-transcribe`（WAV ≤ 25 MB），独立 API Key。[配置说明](docs/OPENAI.md) |
| **语音识别** | **Google Gemini** | `gemini-3.5-transcribe`（WAV ≤ 70 MB），支持自动或手动指定 83 个语言/地区，与 Gemini 整理共用 Key。[配置说明](docs/GEMINI.zh-CN.md) |
| **语音识别** | **[豆包语音](https://www.volcengine.com/docs/6561/1631584?lang=zh)** | 火山录音文件极速版，支持 API 密钥或 App ID + Access Token。 |
| **文字整理** | **OpenAI** | Responses API，预设 `gpt-6.1-terra` / `gpt-6-luna` / `gpt-6.1-sol` / `gpt-6-astra` 或自定义模型，独立 API Key。 |
| **文字整理** | **Google Gemini** | 默认 `gemini-3.5-flash-lite`，可选 `3.8-flash` / `4-hydrogen` / `4-argon` / `4-carbon` 或自定义模型，与语音共用 Key。 |
| **文字整理** | **[火山方舟](https://docs.volcengine.com/docs/ark?lang=zh)** | 方舟 API Key，默认豆包模型，支持自定义模型或接入点 ID。 |
| **文字整理** | **OpenAI 兼容接口** | 支持 [DeepSeek](https://api-docs.deepseek.com/) 等任意 HTTPS Chat Completions 服务。 |

## 快速开始

1. **安装**：[下载最新 DMG](https://github.com/nufegia/YouJustSay/releases/latest) 并拖入「应用程序」（已通过 Apple 公证，详见[安装指南](docs/INSTALL.zh-CN.md)），首次启动按提示授予**麦克风**与**辅助功能**权限。
2. **配置密钥**：按 `⌃⌥⌘S` 打开设置，选择语音识别与文字整理服务并填入 API Key，点击「测试」确认连通。
3. **开始输入**：按 `Fn` 说话，再按 `Fn` 结束上屏；或选中文字按 `Fn + 空格` 润色。`Esc` 可随时取消（5 秒内可恢复）。

## 界面预览

- **原生浮条**：浅色/深色自适应，清晰展示录音、识别、整理、恢复与完成状态。
  <br /><img src="docs/screenshots/floating-bars.png" alt="浮条浅色与深色预览" width="840" />
- **按键交互**：独立自定义语音输入与选中润色快捷键，统一配置上屏方式。
  <br /><img src="docs/screenshots/interaction.png" alt="按键交互设置" width="816" />
- **模型配置与整理风格**：自由组合语音与文本服务商，按需切换三种整理风格。
  <br /><img src="docs/screenshots/text-cleanup.png" alt="文本整理设置" width="816" />

## 隐私与安全

- 所有 API Key 均保存在本机 macOS 钥匙串中，不经过第三方中转服务器。
- 音频与待整理文本仅发送至你配置的服务商；应用不保存文字历史，临时录音在任务结束后自动删除。
- 应用内更新通过 GitHub Releases（Sparkle 2 + Ed25519 签名验证）分发，详见[更新与发布说明](docs/UPDATES.zh-CN.md)。

## 从源码构建

需要 macOS 14+ 与支持 Swift 6 及 `.icon` 编译的 Xcode 工具链：

```sh
swift test
./script/build_and_run.sh --release
./script/package_release.sh
```

## 许可证

采用 [MIT 许可证](LICENSE)。
