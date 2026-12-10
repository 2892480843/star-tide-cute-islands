# 星潮萌岛道具集

这套资产包含 13 个独立的 GLB（可导入游戏引擎的 3D 模型文件）。文件名沿用项目中的物品标识，资产显示名按本次需求标注。

| 分类 | 显示名 | 模型 | 三角面 | 上限 |
| --- | --- | --- | ---: | ---: |
| 游戏货币 | 星光币 | [coin_star.glb](coin_star.glb) | 784 | 800 |
| 采集道具 | 流光星砂 | [mat_starsand.glb](mat_starsand.glb) | 1,384 | 1,500 |
| 采集道具 | 棉花糖云晶 | [mat_cloud_sugar.glb](mat_cloud_sugar.glb) | 1,476 | 1,500 |
| 采集道具 | 琉璃星片 | [mat_celadon_star.glb](mat_celadon_star.glb) | 664 | 1,500 |
| 发光天灯 | 暖玉包灯 | [lnt_warm_bun.glb](lnt_warm_bun.glb) | 1,504 | 2,500 |
| 发光天灯 | 蜜桃猫灯 | [lnt_peach_cat.glb](lnt_peach_cat.glb) | 2,344 | 2,500 |
| 发光天灯 | 果冻水母灯 | [lnt_jelly_fish.glb](lnt_jelly_fish.glb) | 1,938 | 2,500 |
| 发光天灯 | 星宫琉璃灯 | [lnt_star_palace.glb](lnt_star_palace.glb) | 2,482 | 2,500 |
| 收藏摆件 | 百工星灯 | [badge_craft_lantern.glb](badge_craft_lantern.glb) | 3,058 | 4,000 |
| 收藏摆件 | 弹跳星章 | [badge_parkour_wing.glb](badge_parkour_wing.glb) | 3,130 | 4,000 |
| 收藏摆件 | 灵韵星章 | [badge_puzzle_bell.glb](badge_puzzle_bell.glb) | 2,974 | 4,000 |
| 收藏摆件 | 汐光星章 | [badge_fishing_pearl.glb](badge_fishing_pearl.glb) | 3,792 | 4,000 |
| 收藏摆件 | 极速星章 | [badge_race_trophy.glb](badge_race_trophy.glb) | 3,984 | 4,000 |

## 使用说明

- Blender 源文件按物品拆分为独立集合，保留可编辑的浮雕、灯身和装饰部件。模型导出使用 Y 轴朝上。
- 棉花糖云晶的 Hover 片段为上下浮动。琉璃星片的 Hover_Spin 片段为上下浮动与整周旋转。两个片段均为 4 秒，首尾姿态一致。
- 所有模型含自发光材质。果冻水母灯的触须含半透明混合材质。游戏内的柔光范围由引擎的泛光设置决定。
- 三角面数取自导出文件，含浮雕、环饰、铃铛及透明部件。资产尺寸、材质和动画信息见 [模型清单](manifest.json)。
