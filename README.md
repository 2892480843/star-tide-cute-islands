# 星潮萌岛 · 奇幻浮空大世界

《星潮萌岛》的源码与资源。主要工程在 `star_tide_cute_islands/`，仓库根目录保留早期实现和产品需求文档。

| 路径 | 内容 |
| --- | --- |
| `star_tide_cute_islands/runtime/`、`modules/`、`ui/` | Lua 玩法、场景脚本和界面 |
| `star_tide_cute_islands/config/`、`core/` | 世界配置、资源清单和存档结构 |
| `star_tide_cute_islands/scenes/`、`art/` | 场景布局、编辑器预制体、模型、美术和音效 |
| `star_tide_cute_islands/tools/`、`tests/` | 资源生成工具和回归测试 |

## 在造世界编辑器中打开

`editor-project/project-7be2fa50-10e9-49c1-b3ba-478e936c31c6/` 保存了《星潮萌岛奇幻浮空大世界》的主场景、已挂载脚本和工程设定。装好造世界编辑器后，在仓库根目录用随附的命令行工具打开这个目录。

```sh
douyin-world instance start --project "editor-project/project-7be2fa50-10e9-49c1-b3ba-478e936c31c6" --mode foreground
```

本机验证使用造世界编辑器 `2.0.1`。线上素材和发布沿用原作者账号。换机 ZIP 另含完整作者工作区与历史预制体。脚本与场景配置见[造世界编辑器接口与场景说明](star_tide_cute_islands/docs/phase0_api_mapping.md)。
