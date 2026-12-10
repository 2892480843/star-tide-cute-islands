# 星潮萌岛场景资产

[模型预览](preview.jpg) · [Blender 源文件](starlight_scenery.blend)

GLB 是可导入的 3D 模型文件，贴图和发光材质随文件打包。Blender 源文件内有八个同名场景，可切换场景分别编辑和渲染。面数按导出文件的三角形统计。

| 模型 | 三角面 | 摆放与接入 |
| --- | ---: | --- |
| [星门传送碑](star_gate_portal.glb) | 5,723 | 底部中心为原点。将 `CrystalOrbit_12s` 设为循环播放，晶球每 12 秒转一圈。星河薄幕 `GalaxyVeil_Mesh` 关闭碰撞。 |
| [糖云灯笼廊桥](sugar_cloud_lantern_bridge.glb) | 13,246 | 桥段长 10 米、宽 6 米，走面中心为原点。沿 GLB 的 Z 轴以 10 米间距拼接，可按两端 `Snap_Z_*` 节点对齐。 |
| [星月魔法阵](star_moon_floor_rune.glb) | 730 | 底部中心对准地面。发光层比地面高 2 至 4.7 毫米。交互由独立触发区处理，模型关闭碰撞。 |
| [奇幻星光树](starlight_tree.glb) | 1,762 | 树根贴地，树高约 4.59 米。 |
| [星星花草丛](starflower_cluster.glb) | 1,152 | 底部贴地，簇高约 1.12 米。 |
| [棉花糖云朵簇](marshmallow_cloud_cluster.glb) | 1,420 | 底部为摆放原点。云簇宽约 3.37 米，由融合后的单一网格构成。 |
| [星月猫灯路灯](cat_moon_streetlamp.glb) | 1,032 | 底部贴地，灯柱高约 3.28 米。 |
| [圆角双人长椅](caramel_loveseat.glb) | 844 | 底部贴地，座椅宽约 1.91 米。 |

廊桥的桥面网格 `BridgeDeck_Mesh` 可作为静态碰撞体，侧栏可绑定 `SideRails_Mesh`。中央 4.2 米宽的通行区采样最低净高约 3.55 米，两端走面同高。

8 个 GLB 均通过 glTF Validator 格式校验和 Blender 重新导入。造世界命令行已读取文件结构。场景中的触发、碰撞及晶球循环播放需在实例上绑定。
