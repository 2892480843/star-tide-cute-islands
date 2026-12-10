# 《星潮萌岛：奇幻浮空大世界》真实 API 与模型资产映射简报

**Phase 1 · 2026-12-10 · 上海时间**

五岛总装登记了 **92 个场景槽位**，其中 **88 个已有模型来源，4 个为核心资产占位锚点**。交付配置位于五岛工程 `star_tide_cute_islands`。造世界编辑器和随包命令行工具实测均为 **`2.0.1`**，需求中列出的版本为 `1.0.99`。 [资产清单](</Users/a111/chen/竞赛/造世界/star_tide_cute_islands/config/asset_manifest.lua>) [世界配置](</Users/a111/chen/竞赛/造世界/star_tide_cute_islands/config/world_registry.lua>)

## CLI 与 SDK 核验

运行环境为 macOS `26.6.2`、Apple Silicon `arm64`。CLI（命令行工具）`douyin-world` 可从编辑器安装包调用，`PATH` 当前没有全局入口。SDK（开发工具包）的证据来自该版本现场查询的 Scene SDK、随包 Lua 类型声明、官方示例和现有工程调用。公开站点用于确认产品入口。 [造世界官方入口](https://vcreate.douyin.com/) [随包 CLI 说明](/Applications/造世界编辑器.app/Contents/Resources/addon/awc-cli/README.md)

`project list` 与 `instance list` 对应到正式项目「星潮萌岛奇幻浮空大世界」，世界 ID 为 `12815278255874`，作者工作区为 `workspace_zzqe8o7t`。`scene list` 确认正式实例包含五岛白盒、星轨云端摩天轮及原生出生点 `(0, 0.22, -34)`。保存场景中有 **991 条节点记录**。深层节点核验使用保存场景数据，主场景 CLI 查询单次较深会截断。 [正式项目保存场景](</Users/a111/Library/Application Support/AI World Creator/projects/project-7be2fa50-10e9-49c1-b3ba-478e936c31c6/scene.data>)

| 能力 | 现场签名或随包声明 | 后续接入与降级 |
| --- | --- | --- |
| 摆放、变换、重命名、贴地 | `assets.instantiateModel({resource, parent, name?, enableCollision?}) → {root}`，`transforms.set({nodes, space, scope?, value})`，`nodes.update(nodes, {name?, active?, layer?, tag?})`。CLI `scene import --uri … --position x,y,z`。 | 模型实例使用固定归档 URI（资源地址）或当前预制体返回的资源句柄。贴地用模型包围盒、脚底定位和 `CS.UnityEngine.Physics.Raycast(origin, direction, maxDistance, layerMask, queryTriggerInteraction)` 检查，水平坐标按网格对齐。再用仔仔实走复核通行和碰撞。 [CLI 与 Scene SDK](/Applications/造世界编辑器.app/Contents/Resources/addon/awc-cli/README.md) [射线声明](/Applications/造世界编辑器.app/Contents/Resources/addon/lua-support/Meta/UnityApi/UnityEngine.d.lua:28491) |
| 碰撞、触发器、角色冲量 | `components.set({nodes, type, values})`，实际 schema 支持 `physicsColliderData` 的 `enableCollision`、`enableRigidBody`、`isKinematic` 和 `triggerData` 的 `box\|sphere\|capsule` 数组。随包声明 `Rigidbody:AddForce(force, mode)`、`actor:Jump()`、`actor:Immobilize(bool)`、`actor:Teleport(pos[, rot])`。 | 道具可用 `ForceMode.Impulse`。仔仔刚体冲量可写性待实测。角色侧可先验证原生跳跃配合短时前向移动，滑索可用采样路径或已验收的移动座位。保留退出和安全点回传。 [平台指南](/Applications/造世界编辑器.app/Contents/Resources/addon/awc-cli/kit/guides/platform.md) [刚体声明](/Applications/造世界编辑器.app/Contents/Resources/addon/lua-support/Meta/UnityApi/UnityEngine.d.lua:29880) [角色声明](/Applications/造世界编辑器.app/Contents/Resources/addon/lua-support/Meta/DouyinWorldSdkApi/Global.d.lua:5457) |
| 载具与摩天轮 | 官方四轮模板以刚体 `velocity` 驱动，依赖真实车轮节点、盒形触发器及 `Seat` 挂点。角色接口含 `actor:SitDown(go)` 和 `actor:StandUp(go)`。 | 转向、抓地和制动力逐车调。现有模板直接写速度，车重手感需落实在加速曲线及响应模型，再以三车实际圈速、制动距离和触屏输入验收。摩天轮已有吊舱几何及作者资源。 [官方四轮模板](/Applications/造世界编辑器.app/Contents/Resources/addon/awc-cli/kit/references/skills/prefab-edit/resources/model/interaction/template-guides/four-wheel-vehicle.md) [坐下声明](/Applications/造世界编辑器.app/Contents/Resources/addon/lua-support/Meta/DouyinWorldSdkApi/Global.d.lua:4513) |
| 2D UI 与 Tween | `assets.instantiateUI({resource, parent, name?}) → {root}`。现有按钮使用 `button.onClick:AddListener(callback)`。随包 `Animation.create(loggerTag)` 返回控制器，提供 `Anim.tick(dt)`、`Anim.scaleIn(go, duration, delay)`、`Anim.pop(go, amount)` 和 `Anim.clearAll()`。 | Tween（在两个状态间连续变化的动效）采用现有控件缩放实现 `0.25s` 三段曲线，内置 `pop` 源码两段合计 `0.28s`。手机端避让、长按连移、连点节流和退出热区需多闪横屏实测。 [UI 动效实现](/Applications/造世界编辑器.app/Contents/Resources/addon/lua-support/Library/official/ui/animation.lua:208) [项目按钮调用](</Users/a111/chen/竞赛/造世界/star_tide_cute_islands/runtime/lantern_workshop_ui.lua:112>) |
| 服务器时间、排行榜 | `DouyinUtility.GetServerTime() → DateTime`，随包说明默认 UTC 并需等待网络就绪。`DouyinUtility.GetServerUnixTime() → integer` 为秒级时间戳。`DouyinDataService.GetOrderedDataStore(name, scope)` 和 `store:GetSortedData(ascending, pageSize, minPage, maxDate)` 已有声明。 | 每日奖励以服务器时间计算日期。计时结算由权威端核对起终点、检查点顺序和用时。秒级接口作为日期与事件依据，毫秒榜精度及联网主权待联测。个人计时可先用于本地预览。 [时钟声明](/Applications/造世界编辑器.app/Contents/Resources/addon/lua-support/Meta/DouyinWorldSdkApi/Global.d.lua:8374) [有序存储指南](/Applications/造世界编辑器.app/Contents/Resources/addon/awc-cli/kit/references/skills/hamlet-skill/references/best-practice/database/ordered-data-store-lua.md) |
| 持久化存档 | `DouyinDataService.GetDataStore(name, scope, all_scope)`，`store:GetData(key)`、`store:SetData(key,value[,options])`、`store:UpdateData(key,updateFunction)`。官方示例通过 `DATASTORE(function() … end)` 执行。 | 按玩家域隔离，经济写入用更新回调和版本检查。独立服务器模式的云端读写由服务端执行。离线迁移和模拟存档已覆盖，真实云读写和多人并发仍待联测。 [云存档指南](/Applications/造世界编辑器.app/Contents/Resources/addon/awc-cli/kit/references/skills/hamlet-skill/references/best-practice/database/data-store-lua.md) |
| 灯光、粒子、音效、动作 | `scene environment get` 返回天空盒、雾、主光、阴影系数和泛光字段。`appearanceData` 实际 schema 有 `emissionColor`、`emissionPower`、`castShadows`。`ParticleSystem:Play([withChildren])`、`AudioSource:PlayOneShot(clip[,volumeScale])`、`Effect.spawn(context,key,position,options)`、`Anim.create(ownerContext,options)` 均有随包依据。 | 自发光可用现有材质预设和局部点缀，环境效果由实测容量与帧率校核。个人库实查仔仔动作资源 ID `12808330747138`，`asset clips` 返回 6 段。资产登记已完成，播放时机与多闪表现随 Phase 6 验收。 [环境命令](/Applications/造世界编辑器.app/Contents/Resources/addon/awc-cli/README.md:216) [特效实现](/Applications/造世界编辑器.app/Contents/Resources/addon/lua-support/Library/official/effect/playback.lua:225) [动作实现](/Applications/造世界编辑器.app/Contents/Resources/addon/lua-support/Library/official/anim/playback.lua:115) |
| 镜头与留影 | `DouyinCameraService.GetCamera()`、`GetYaw()`、`SetYaw(yaw)`、`GetPitch()`、`SetPitch(pitch)`、`SetOffset(offset)`、`StartPhotograph()`、`StopPhotograph()`。 | 8 秒自由环岛运镜的手机权限待验。可用可跳过的偏航、俯仰序列保留观赏入口，结束或中断时恢复玩家镜头和控制。 [相机声明](/Applications/造世界编辑器.app/Contents/Resources/addon/lua-support/Meta/DouyinWorldSdkApi/Global.d.lua:5548) |

## 全量资产盘点

| 范围 | 盘点结果 |
| --- | --- |
| 当前工作区 | **83 个 GLB**（二进制 3D 资源），全部读取包头和模型节点，其中 68 个属于五岛工程，15 个来自外层三岛旧工程。 |
| 五岛工程源资产 | **68 个 GLB**，包括 66 个模型、1 个五岛白盒和 1 个仔仔动作包。另检查了 11 份 Blender 源文件、3 份 WPrefab（造世界预制体包）和 1 份星光道具 ZIP。 |
| 正式编辑器作者工作区 | 8 个 WPrefab 下共 **89 条模型记录、37 个不同资源 ID**。作者目录展开为 246 个 GLB 文件，按 SHA-256（文件内容指纹）归为 71 份不同内容。 |
| 已有归档与主场景引用 | 作者记录包含 **28 个不同的固定归档 URI**，其中 **21 个**在保存主场景中出现。资源 ID 的归属预制体和内容匹配状态可从清单复查。 |

`asset_manifest.lua` 记录每个本地 GLB 的逻辑 ID，并将编辑器真实资源 ID 映射到对应模型和拥有它的预制体。每份归档的固定 URI 可从该预制体的 `assets/models/<资源 ID>/package/resource.json` 取得。同名模型以内容指纹匹配为准，编辑器内的旧版和作者变体也已登记。 [资产清单](</Users/a111/chen/竞赛/造世界/star_tide_cute_islands/config/asset_manifest.lua>)

## 五岛映射与总装待件

| 岛屿与地表中心（米） | 已对齐的资源 | 待补或复用 |
| --- | --- | --- |
| 主岛 `(0, 0, 0)` | 棉花云牌坊、百工炼灯坊与 `furnace_body`、星猫抓娃娃机、祈愿台与 `wish_star_pillar` 已对照本地模型和场景归档。传送碑与灯笼廊桥有本地精模。保留 6 个计划投用的星砂点。 | 独立微笑星猫精模待补，白盒广场的占位为 `(0, 0, 6)`。百工珍藏灯外观复用星宫天灯。 |
| 东岛 `(140, 10, 0)` | 弹跳云、移动星块、甜甜圈旋转台、加速星环、彩虹桥、存档旗与棒棒糖风车均有真实来源。配置引用 12 关站位、4 个中途存档位和主岛祈愿台旁的滑索计划落点。 | 东岛计时牌复用北岛圈速屏外壳。第四面旗计划安在第 11 关，当前白盒的第四旗位于终点侧。 |
| 西岛 `(-140, 5, 0)` | 猫阁楼 GLB 内有 `SecondFloorMoonGate`、二层步道及楼梯。猫铃、色序石碑、光幕门、两颗球、两块压板、彩虹桥与宝箱均为实际模型子节点。糖果蘑菇簇有本地 GLB。 | 西岛机关的总装坐标采用保存场景值，Spot 03 采用现有二层站位。双人门逻辑和台阶净空在对应阶段验收。 |
| 南岛 `(0, -12, 145)` | 码头、4 个发光钓位与透明水族馆都在 `star_sea_fishing_dock.glb` 内。萌宠乐园有云垫、猫爬架、两款毛线球。8 种钓物和 6 种萌宠均有 GLB。 | 正式场景的码头根已在 `(-9, -11.97, 199.5)`，总装采用该坐标和现有 4 个钓位。Spot 04 预留到实际水族馆旁，贴地待预览。 |
| 北岛 `(0, 32, -155)` | 星轨路面及坡道、起终点拱门、圈速屏、加速光带、摩天轮、五槽祭坛、浑天仪、云鲸和飞鸢均有模型。云鲸、浑天仪及云朵簇计划关闭实体碰撞。 | 三款赛车待补，相邻发车锚点为 `(7, 32, -171)`、`(11, 32, -171)`、`(15, 32, -171)`。环道糖果护栏复用廊桥侧栏网格，Phase 2 排布并核对安全碰撞。 |
| 全图 | 五座岛各有一个打盹星猫锚点，共用带 `Zzz` 气泡的现有 GLB。登记 6 处留影机位，复用星月地面光阵。 | 轮转吊舱的 Spot 05 跟随、留影姿势与柔光在对应阶段验收。 |

三个赛车名称和独立雕像在项目文件、作者工作区、已保存场景和个人资产库的定向名称检索中未命中成品。后续导入赛车时需要可识别驾驶座和转动节点。白盒的 385 × 396 米是基线坐标范围。装配后容量上限为 **78%**，门框和踏步分别按 **≥ 2.4H** 与 **≤ 0.35H** 验收，`H` 取目标仔仔实测身高。 [白盒布局](</Users/a111/chen/竞赛/造世界/star_tide_cute_islands/scenes/phase1_layout.json>)

## 配置与验证

- `world_registry.lua` 已登记八条完整签文，并从现有白盒和存档配置生成总装采用的 **10 个采集点 ID**（主岛 6、东岛 2、西岛 2）与 **8 种钓物 ID**。现有白盒仍能按原入口重建，已有的星绒鳐图鉴记录可读取。
- Lua 5.3 语法检查通过，五岛工程 **8 套现有测试、955 项断言**通过。自动逐项验证 **92 个槽位**、**30 个 GLB 子节点绑定**、**89 条作者资源归属记录**以及归档 URI 和保存场景的引用关系。
- `build_whitebox.mjs --check` 通过，复现 20 个步行网格与 98 个白盒锚点。正式 `scene.data`、本地白盒 GLB 与布局文件的 SHA-256 前后一致。容量百分比、创作完成后的实走、真机触控和房间行为留待后续实测。

可用当前已运行的正式编辑器复查公开只读入口。若同时有多个编辑器实例运行，可将 `instance list` 返回的正式实例 ID 传入 `--instance`。

```zsh
world_cli() {
  node "/Applications/造世界编辑器.app/Contents/Resources/addon/awc-cli/bin/douyin-world.mjs" "$@"
}
world_project="$HOME/Library/Application Support/AI World Creator/projects/project-7be2fa50-10e9-49c1-b3ba-478e936c31c6"
world_workspace="$world_project/ai-sessions/workspace_zzqe8o7t"

world_cli --version
world_cli instance list --json
world_cli scene list -w "$world_workspace" --depth 1 --json
world_cli authoring prefab read cute_islands_observatory context.describe \
  --args '["transforms.set"]' -w "$world_workspace" --json
world_cli authoring resource list --prefab cute_islands_observatory -w "$world_workspace" --json
```

## 阶段确认

1. 后续以本机造世界 **`2.0.1`** 和已核验的正式项目为操作目标。
2. 确认独立微笑星猫、星猫滑板车、云朵卡丁车、糖果火箭车的补导安排，以及三项现有模型复用。
3. 确认采用更新后的西岛机关、南岛码头和计划留影站位，批准进入 Phase 2。
