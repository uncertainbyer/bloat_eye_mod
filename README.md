# bloat_eye_mod

## 一句话简介
一个娱乐向《以撒的结合》mod，为 Bloat 战斗增加眼球激光环和扫掠攻击，面向想体验新机制、不追求平衡的玩家。

## 项目状态
已完成并可游玩（当前版本 v10b）。本 mod 为娱乐向，未做平衡性调整。

## 安装或获取
1. 将 `mod/main.lua` 和 `mod/metadata.xml` 复制到游戏的 `mods` 目录；
2. 完整重启游戏后生效。

当前未发布 Steam 创意工坊版本。如需从源码运行，请参考下方“开发与发布”。

## 使用说明
进入 Bloat 战斗后：
- 玩家靠近眼睛会触发激光环；
- Bloat 空闲 8 秒会触发扫掠攻击。

可配置项见 `mod/main.lua` 中的 `CFG`：
- `CFG.halfHpOnly`：是否仅在半血后触发；
- `CFG.triggerMode`：触发模式。

## 项目结构与依赖
- `mod/`：mod 主体，含 `main.lua` 和 `metadata.xml`；
- `dist/workshop-candidates/`：创意工坊候选发布文件；
- `tools/`：开发与发布辅助脚本。

运行 mod 本身不需要额外依赖。`tools/` 中的发布脚本依赖外部路径 `game-modding-toolkit` 和 PowerShell 7，仅开发/发布时使用，普通玩家无需安装。

## 如何贡献
欢迎通过本仓库的 Issue 反馈问题，请说明你遇到的是机制问题、安装问题还是平衡建议，并尽量附上复现步骤。

## 许可证
本项目采用 MIT License。选择理由：希望这个娱乐向 mod 能被自由使用、修改和二次开发，允许衍生作品以不同许可证发布，只要求保留版权与许可声明。详见 `LICENSE` 和 `compliance-analysis.md`。

当前版本未引入第三方代码、图片、字体或数据；实现基于游戏原版实体与 API。
