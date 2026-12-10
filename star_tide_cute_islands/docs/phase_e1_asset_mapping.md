# 星潮萌岛 · E1 增量资产映射简报

2026-12-10，正式项目「星潮萌岛奇幻浮空大世界」，世界 ID `12815278255874`。

**星轨糖果扩展包共 27 件。** 五岛工程原有的 96 条 GLB（三维模型文件）路径已包含这批资源。本次沿用原 ID，在 Lua 清单中补入 27 组用途绑定，并逐一核对 67 个挂点（脚本用来定位座位、琴键或道具部位的模型内节点）。每份模型均与交付压缩包中的同名文件逐字节一致。[资产清单](../config/asset_manifest.lua) · [原始模型图录](../art/models/star_candy_pack/README.md)

**正式编辑器当前容量为 1,085 / 5,000（21.7%）。** 与需求中的 538 相差 547 单位。按实测基线，扩建可增加 **2,215–2,715** 单位。世界配置采用 **3,300–3,800** 的目标区间，通用容量上限同步由 78% 收紧至 76%，达到上限时剩余 1,200 单位。[现场容量读数](phase_e1_capacity.png) · [上次正式场景验收](phase2_acceptance.md)

## 27 件模型与挂点

下表的模型 ID 对应 `art/models/star_candy_pack/<模型 ID>.glb`。正式作者工作区的 110 条模型资源记录、288 份 GLB 中均未匹配到这批文件的内容指纹。已保存场景的 1,641 个节点以及编辑器个人库的中英文名称查询也未给出可核实的新资源 ID。当前登记为本地模型已核验，编辑器绑定状态为 `unverified`。[导出目录与完整挂点](../art/models/star_candy_pack/manifest.json)

| 区域 | 模型 ID | 用途与绑定 |
| --- | --- | --- |
| 6 号岛 | `startrack_coaster_station` | 过山车站台。登车点 `PlatformBoarding`，轨道端点 `StationTrackIn`、`StationTrackOut` |
| 6 号岛 | `startrack_coaster_train` | 三节车厢各有独立座位，另有车头方向 `TrainForward` 与轨顶接触点 `TrainRailContact` |
| 6 号岛 | `startrack_coaster_star_gate` | 穿越星门，含中心与进出轨道端点 |
| 6 号岛 | `starlight_floor_piano` | 14 个独立琴键，按模型横坐标从左到右绑定 C4–B5 的 14 个自然音 |
| 6 号岛 | `cloud_bumper_car` | 驾驶位 `BumperDriverSeat`，供 4 辆车复用 |
| 6 号岛 | `candy_bumper_arena_fence` | 碰碰车围栏，含场地中心 `ArenaCenter` 和入口 `ArenaEntry` |
| 7 号岛 | `starlight_farm_plot` | 6 块田复用同一模型，作物对齐 `PlantCenter` |
| 7 号岛 | `glowing_starberry_cluster` | 星莓，按模型原点摆放 |
| 7 号岛 | `cloud_star_pumpkin` | 云朵南瓜，按模型原点摆放 |
| 7 号岛 | `smiling_golden_sunflower` | 黄金向日葵，按模型原点摆放 |
| 7 号岛 | `pet_starlight_nest` | 4 个小窝复用同一模型，宠物对齐 `NestCushion` |
| 7 号岛 | `cat_dessert_house` | 甜品屋，含入口、门轴和室内定位点 |
| 空中 | `star_dream_hot_air_balloon` | 两只气球共用模型，吊篮乘客位为 `BasketPassenger` |
| 南岛洞窟 | `star_sea_cave_arch` | 隐藏洞口，门槛位置为 `CaveThreshold` |
| 南岛洞窟 | `star_crystal_cluster` | 水晶簇，作为 Spot 07 的取景主体 |
| 南岛洞窟 | `cave_bounce_mushroom` | 3 个弹跳平台复用伞盖顶部挂点 `MushroomBounceTop` |
| 主岛市集 | `star_cloud_milk_tea_stand` | 奶茶柜台 `MilkTeaCounter` |
| 主岛市集 | `star_sugar_art_stand` | 糖画柜台 `SugarCounter` |
| 主岛市集 | `lucky_star_capsule_machine` | 扭蛋机摇柄 `CapsuleCrank` |
| 主岛市集 | `thousand_wish_glow_tree` | 千愿树，含接近点 `WishTreeApproach`，对应 Spot 08 |
| 广场与道路 | `star_cat_plaza_fountain` | 星猫喷泉，含喷泉中心与星饰挂点 |
| 广场与道路 | `street_lamp_garland` | 灯串两端为 `GarlandPostLeft`、`GarlandPostRight` |
| 主岛灯坊 | `npc_lamp_chef_cat` | 炼灯猫店长，头部和双臂可独立定位 |
| 7 号岛农场 | `npc_farm_cloud_rabbit` | 农场云兔，另有草帽和收获篮挂点 |
| 南岛码头 | `npc_harbor_seal_captain` | 海豹船长，另有船长帽挂点 |
| 6 号岛游乐场 | `npc_amusement_fox_director` | 狐狸园长，另有星星礼帽挂点 |
| 北岛祭坛 | `npc_stargazing_owl_priest` | 猫头鹰祭司，头部和双臂可独立定位 |

钢琴原模是 9 白键、5 黑键，节点原名覆盖 E3–F4。清单逐键保存“原节点 → 演奏音名”，例如最左 `Key_E3 → C4`、最右 `Key_F4 → B5`。素材包尚缺专用钢琴音色，发声与多人合奏在 E3 实现。

全岛造景已登记旧传送碑、留影光阵、星光树、花丛、远景云朵、路灯、长椅和蘑菇 8 个复用源。其中星光树每份 1,762 个三角面，花丛 1,152 面，远景云朵 1,420 面，新增灯串 1,992 面。远景云朵已有关闭碰撞的配置。E2 可用这些模型做旋转、缩放和贴地实例摆放，再按编辑器读数核算容量。

## 传送、留影与商店

坐标采用编辑器的 `(X, Y, Z)`，单位为米。两岛落点取指定岛中心，回程碑与落点相距 8 米。表中坐标在 `Registry.expansion.anchors` 标记为 `planned`，留待 E2 验证地表和镜头净空。[世界配置](../config/world_registry.lua)

| 入口 | E1 登记 |
| --- | --- |
| 6 号糖果星光游乐场 | 主岛 `gate_to_carnival` 位于 `(24, 0, -12)`，前往 `arrival_carnival (135, 24, -135)`。岛上 `return_from_carnival (127, 24, -135)` 指向原主岛落点 |
| 7 号萌宠星光小农场 | 主岛 `gate_to_pet_farm` 位于 `(-24, 0, -12)`，前往 `arrival_pet_farm (-135, -4, 135)`。岛上 `return_from_pet_farm (-127, -4, 135)` 指向原主岛落点 |
| Spot 07 星洞水晶泉 | 南岛候选机位 `(8, -16, 174)`，看向 `(13, -14, 177)`。正式场景按名称尚未定位到瀑布节点，洞内站位待结合入口几何体复核 |
| Spot 08 千愿荧光大树 | 主岛候选机位 `(26, 0, 32)`，看向树冠 `(26, 5, 40)` |

| 用途 | 预留物品 ID |
| --- | --- |
| 兑换材料 | 原有 `coin_star`，新增 `fruit_starberry`、`fruit_cloud_pumpkin`、`fruit_golden_sunflower` |
| 三款头饰 | 猫耳发箍 `headwear_cat_ears`、星光皇冠 `headwear_star_crown`、小云朵帽 `headwear_cloud_hat` |
| 两款商店拖尾 | 飞鸢 `trail_kite_prism` 对应原飞鸢，赛车 `trail_kart_prism` 对应原三款赛车 |
| 全岛成就 | `skin_kite_rainbow` 对应原坐骑 `mount_star_kite`，单列为成就奖励 |

星果暂按每种堆叠 99 份，装扮每种收藏 1 件。E1 预留 ID、装备部位和支付材料，兑换价格及存档写入由 E3 接入。三款头饰、两款拖尾、终极飞鸢皮肤以及钻石星猫外观均登记为待配资源。钻石星猫可复用现有打盹星猫，终极皮肤可复用原飞鸢，两者仍需制作对应外观。

## 兼容性复核

| 检查 | 本次结果 |
| --- | --- |
| 既有标识与绑定 | 与修改前逐项比对，33 个物品 ID、5 座旧岛、98 个原锚点、92 个摆场绑定和 58 个编辑器模型 ID 均一致 |
| 岛间路由 | 原配置与扩展配置共可解析 7 个目的地、13 个传送台和 8 个机位。现有脚本继续读取原 9 座传送台，新端点在 E2 核验落脚面后，由 E3 接入快捷地图 |
| 存档 | 用同一组数据分别调用改动前后的 `PlayerState.new/restore`。默认档、缺省字段旧档、含货币、宠物、鱼类图鉴、祭坛、坐骑和待结算祈愿的旧档逐字段一致 |
| 回归与场景 | 8 套既有 Lua 测试共 955 项断言通过。原五岛白盒按字节复建校验通过。源工程的玩法与场景、正式工程的脚本与场景存档共 103 份文件通过修改前后内容指纹比对 |

在五岛工程根目录可复查模型、交付压缩包、导出清单和钢琴音序。以下命令使用本机本次核验的 Lua 5.3 解释器。[映射校验脚本](../tests/expansion_asset_bindings.py)

```zsh
python3 tests/expansion_asset_bindings.py --lua /tmp/star-tide-lua.JoZG7Y/lua-5.3.6/src/lua
```

当前五岛源码的传送入口是 `runtime/phase1_portals.lua`。按文件名检索五岛源码及正式工程，均未找到需求所列的 `navigation_and_hud.lua`。七岛快捷地图接入在 E3 验收。[现有传送入口](../runtime/phase1_portals.lua)
