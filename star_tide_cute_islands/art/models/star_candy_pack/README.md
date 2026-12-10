# 星潮萌岛 · 星轨糖果 3D 资产包

27 件独立 GLB（可导入的 3D 模型文件）。[Blender 源文件](star_candy_assets.blend)包含 27 个可编辑模型场景和过山车组合场景。

[过山车组合](preview_coaster.png) · [游乐设施与广场](preview_rides.png) · [农场与洞窟](preview_farm_cave.png) · [市集与角色](preview_market_npcs.png)

GLB 使用米制，`+Y` 向上，模型正面朝 `+Z`。发光部分使用自发光材质，水流、水晶及玻璃窗使用半透明材质。薄荷青统一采用冰蓝偏青色。预览中的柔光光晕来自布光与后期。

站台和星门共用 1.30 米轨距，轨顶高 0.88 米。通过各自的轨道进出端点拼装，车组的 `TrainRailContact` 对齐轨顶。钢琴含 9 个白键和 5 个蓝紫黑键，音位对应 E3–F4，14 个琴键各有 `Key_` 前缀的按压转轴。甜品屋门框内可通过约 1.9 米宽、2.3 米高的矩形截面，门扇默认打开，`DessertDoorHinge` 可调整开合。

## 面数验收

面数为导出后的三角面计数，即渲染时使用的三角形数量。坐标、包围尺寸和挂点说明见 [manifest.json](manifest.json)。

| 资产 | 三角面数 | 预算 |
| --- | ---: | ---: |
| [星轨糖果过山车站台](startrack_coaster_station.glb) | 14,684 | ≤ 15,000 |
| [三节星轨糖果过山车](startrack_coaster_train.glb) | 5,406 | ≤ 6,000 |
| [星轨糖果五角星穿越拱门](startrack_coaster_star_gate.glb) | 5,484 | ≤ 6,000 |
| [星光大钢琴](starlight_floor_piano.glb) | 8,884 | ≤ 10,000 |
| [云朵碰碰车](cloud_bumper_car.glb) | 3,956 | ≤ 4,000 |
| [圆形糖果碰碰车围栏](candy_bumper_arena_fence.glb) | 7,020 | ≤ 8,000 |
| [星梦热气球](star_dream_hot_air_balloon.glb) | 11,652 | ≤ 12,000 |
| [星猫广场喷泉](star_cat_plaza_fountain.glb) | 9,146 | ≤ 10,000 |
| [街景挂灯串](street_lamp_garland.glb) | 1,992 | ≤ 2,000 |
| [星光种植田格](starlight_farm_plot.glb) | 1,892 | ≤ 2,500 |
| [星莓簇](glowing_starberry_cluster.glb) | 2,146 | ≤ 2,500 |
| [云朵星南瓜](cloud_star_pumpkin.glb) | 1,944 | ≤ 2,500 |
| [黄金向日葵](smiling_golden_sunflower.glb) | 2,460 | ≤ 2,500 |
| [萌宠星光小窝](pet_starlight_nest.glb) | 1,976 | ≤ 2,500 |
| [星海洞窟拱门](star_sea_cave_arch.glb) | 7,004 | ≤ 15,000 |
| [星水晶簇](star_crystal_cluster.glb) | 1,096 | ≤ 3,000 |
| [洞窟跳跳大蘑菇](cave_bounce_mushroom.glb) | 2,402 | ≤ 3,000 |
| [猫猫甜品屋](cat_dessert_house.glb) | 23,516 | 15,000–24,000 |
| [星云奶茶铺](star_cloud_milk_tea_stand.glb) | 6,640 | ≤ 8,000 |
| [糖画小摊](star_sugar_art_stand.glb) | 6,804 | ≤ 8,000 |
| [幸运星扭蛋机](lucky_star_capsule_machine.glb) | 7,732 | ≤ 8,000 |
| [千愿荧光大树](thousand_wish_glow_tree.glb) | 16,166 | ≤ 18,000 |
| [炼灯猫店长](npc_lamp_chef_cat.glb) | 4,344 | ≤ 4,500 |
| [农场云兔](npc_farm_cloud_rabbit.glb) | 4,446 | ≤ 4,500 |
| [码头海豹船长](npc_harbor_seal_captain.glb) | 3,730 | ≤ 4,500 |
| [游乐园狐狸园长](npc_amusement_fox_director.glb) | 4,238 | ≤ 4,500 |
| [观星猫头鹰祭司](npc_stargazing_owl_priest.glb) | 4,404 | ≤ 4,500 |

## 重建

从工作区根目录运行以下命令。渲染总览需要带 Pillow 的 `python3`。

```zsh
blender --factory-startup -b -t 8 --python-exit-code 1 \
  --python star_tide_cute_islands/tools/build_star_candy_pack.py
```
