# 星潮萌岛 · 奇幻浮空大世界

《星潮萌岛》的源码与资源。主要工程在 `star_tide_cute_islands/`，仓库根目录保留早期实现和产品需求文档。

| 路径 | 内容 |
| --- | --- |
| `star_tide_cute_islands/runtime/`、`modules/`、`ui/` | Lua 玩法、场景脚本和界面 |
| `star_tide_cute_islands/config/`、`core/` | 世界配置、资源清单和存档结构 |
| `star_tide_cute_islands/scenes/`、`art/` | 场景布局、编辑器预制体、模型、美术和音效 |
| `star_tide_cute_islands/tools/`、`tests/` | 资源生成工具和回归测试 |

编辑器与脚本挂载方式见[造世界编辑器接口与场景说明](star_tide_cute_islands/docs/phase0_api_mapping.md)。继续编辑已保存的原生主场景时，使用换机 ZIP 内的 `editor-project/` 工程。
