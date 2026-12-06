# 本地签名与发行文件保存说明

2026-10-21 核对。下列本地目录均由 Git 忽略，不会随源码提交；备份项目时需另行包含这些目录。

## 签名材料

- `.local/signing/developerID_application.cer`：从 Downloads 保存的 Apple Developer ID 公共证书，已核对复制内容一致。
- `.local/signing/YouJustSay.certSigningRequest`：证书申请文件副本，其公钥与上述证书一致；原件暂保留在 `dist/.signing/`。
- Apple 签名私钥仍由 macOS 钥匙串管理。本次只读确认存在一个有效 Developer ID Application 签名身份，没有导出私钥。
- Sparkle 更新私钥按现有发布流程保存在登录钥匙串，account 为 `app.youjustsay.native`；本次没有导出或重新验证该私钥。
- 公证认证按实际使用的 Xcode 已登录账号或钥匙串 profile 管理，不在项目文件中保存密码。

`.cer` 和 CSR 都不是私钥备份。更换或重装电脑前，应另行安全备份 Apple 签名身份（证书及私钥）和 Sparkle 私钥；仅复制项目不能恢复签名能力。

## 发行产物

目前集中保存在 `dist/`，本次保留原路径，以兼容已有发布脚本：

- `YouJustSay-1.0.8-macOS-arm64.dmg`、`appcast.xml`、`SHA256SUMS.txt`：当前发行包及更新清单。
- `YouJustSay-1.0.8-notarization.json`：本地公证、验证记录。
- `YouJustSay-1.0.8-approved-original.xcarchive`、`YouJustSay-1.0.8-approved-original.app`：已批准版本的原始归档及应用，建议保留。
- `YouJustSay.app`：打包脚本使用的应用，后续构建可能覆盖。
- 旧版 DMG、归档、公证记录：历史发行资料，暂保留。
- `*before-*`、`test-*`、测试 ZIP：中间产物，有完整发行资料后可以按需清理，本次没有删除。

本次在正常系统权限下通过当前 `YouJustSay.app` 的深度严格签名验证、stapler 验证和 Gatekeeper 检查（Notarized Developer ID）。1.0.6、1.0.7、1.0.8 的 DMG SHA-256 均与各自本地公证记录一致。DMG 本身是否单独公证，应以记录及发布流程为准，不能由应用已公证推断。

`dist/` 当前包含有价值的发行存档，不能将整个目录当作缓存清空；需清空时先把上述发行资料另行备份。

## Downloads 清理与宣传片保留规则

经用户授权，Downloads 中已核对重复的 `developerID_application.cer`、`YouJustSay宣传片/` 和 `YouJustSay宣传片-新版/` 可删除；清理时再次核对证书归档和新版素材一致。论文文件夹及会议 PDF 保留不动。

项目宣传片只保留 `media/promo-v2/`，旧版 `media/promo-20261020/` 已按用户要求删除。整个 `media/` 已加入 Git 忽略规则，不随常规源码提交上传；`.local/` 和 `dist/` 也由 Git 忽略。本次核对这些目录没有被 Git 跟踪的文件。
