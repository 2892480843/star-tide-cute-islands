# 星潮萌岛 · 星轨赛车场与飞行资产

[Blender 源文件](starlight_assets.blend) · [赛车场预览](preview_race.png) · [云鲸预览](preview_whale.png) · [飞鸢预览](preview_kite.png)

每个 GLB（可导入的 3D 模型文件）独立包含网格、材质和所需贴图。Blender 源文件包含五个模型场景和三个布光预览场景。模型使用米制，GLB 中的 `Y` 轴向上。冰蓝青、蜜桃粉、奶油白与暖琥珀金构成统一配色。

| 模型 | 三角面 / 上限 | 摆放与接入 |
| --- | ---: | --- |
| [星轨起点／终点拱门](startrail_start_finish_arch.glb) | 10,484 / 12,000 | 双面字牌，两组三灯。`RaceLine` 是地面中央锚点，底座之间净宽约 9.08 米，中心灯箱下缘约 4.37 米。基座落在赛道两侧的承托区。 |
| [星光圈速排行榜大屏](starlight_lap_board.glb) | 3,274 / 4,000 | 正面朝 GLB 的 `+Z`。`LapTimesDisplay` 带示例圈速贴图，`ScreenTopLeft` 和 `ScreenBottomRight` 界定可替换显示区。 |
| [星轨加速光带与护栏](startrail_boost_lane.glb) | 3,676 / 4,000 | 含两侧护栏。段长 8.4 米，按 `SnapIn`、`SnapOut` 对接，箭头指向 `TravelForward`（GLB 的 `-Z`）。`BoostSurface` 和两侧 `CandyRail` 为独立节点。 |
| [星光云鲸](star_cloud_whale.glb) | 7,964 / 8,000 | 星夜蓝紫至冰蓝青的半透明躯体，背部有暖金星座。`Tail`、`Fin_L`、`Fin_R` 为独立转轴。 |
| [星光飞鸢](starlight_kite.glb) | 5,964 / 6,000 | `RiderStand` 位于双脚踏上方，`KiteNose` 标示前向。两条金色丝带各自保留转轴和星尘挂点。 |

拱门两侧的灯分别位于 `Countdown_Front_1` 至 `Countdown_Front_3` 和 `Countdown_Rear_1` 至 `Countdown_Rear_3`。发光由材质提供，预览画面叠加了柔光。模型节点可供场景接入倒计时、实时榜单、加速触发及载具逻辑。

## 重建

在项目根目录运行以下命令。贴图生成使用含 Pillow 的系统 Python 和 macOS 自带字体。

```zsh
blender --factory-startup -b -t 8 --python-exit-code 1 \
  --python star_tide_cute_islands/tools/build_starlight_assets.py
```

构建会检查每个 GLB 的三角面上限，实际结果写入 [manifest.json](manifest.json)。
