# 《星潮萌岛：奇幻浮空大世界》真实 API 映射简报

Phase 0 以 macOS arm64 本机安装的造世界编辑器和 CLI（命令行工具）为准。命令行实际版本为 `2.0.1`，SDK（开发接口）以该安装包随附的文档、Lua 类型声明和 Scene SDK 实际返回的接口签名为准。编辑器项目名为「星潮萌岛奇幻浮空大世界」，作品名在源码中保留标点。

只读探测覆盖原工作区的 Lua 配置、存档、玩法模块、场景资产、构建工具，以及新项目的默认地形和出生点。CLI 的公共资产检索返回了 3 项「方块」名称匹配，并复核了白盒所用「星空」天空盒的资产记录。新项目的地形采用本轮生成的独立模型。

## 核心接口

| 能力 | 本机可用签名与入口 | 本阶段实现及后续边界 |
| --- | --- | --- |
| 模型生成、铺设、碰撞 | `authoring resource model check`、`authoring resource archive --kind model`、`scene.assets.instantiateModel({resource, parent, name?, enableCollision?})`、`scene.transforms.set(...)`、`scene.components.set({nodes,type,values})` | 本轮由 Three.js（3D 几何库）生成 GLB（3D 模型文件），通过已归档资源 URI 装配。按实际导入坐标转换了模型分组，并只给 20 个步行网格开静态碰撞。 |
| 主场景与出生点 | `scene import --uri`、`scene spawn set --position x,y,z --yaw`、`scene environment get/set`、`scene save` | 已将白盒作为一个预制体接入主场景。主岛出生点的编辑器坐标为 `(0, 0.22, -34)`，星空和远雾参数随场景保存。 |
| 脚本与事件 | `scene.scripts.create({path})`、`scene.scripts.bind({nodes,script,params?})`、`Start()`、`Update()`、`RuntimeScope.from(self)`、`scope:GetScript(referenceName)` | 传送在本地角色脚本执行。可用 `GetScript` 调用同一作用域的已登记脚本，跨实例协调走官方 Runtime Host（共享运行作用域）。部署工具保留 SDK 注册头，源配置与传送脚本各自可独立编辑。 |
| 角色传送、冲量与控制 | `CS.DouyinActorService.GetLocalActor()`、`actor:Teleport(Vector3)`、`actor:IsGrounded()`、`actor:CanMove()`、`actor:StopMove()`、`actor:Jump()`、`actor:Immobilize(bool)`、`Rigidbody:AddForce(force, ForceMode.Impulse)` | 已在本地预览实测落地后传送。后续角色弹跳优先验证 `Jump()` 配合 `actor.velocity` 的接法。对已挂刚体的道具使用 `AddForce`，默认角色的刚体可写性需逐项验证。 |
| 横屏 UI 与 Tween 动效 | `authoring resource ui check`、`1920x1080.html`、`Button.onClick`、`Animation.create(tag)`、`Anim.tick(dt)`、`Anim.pop(...)`、`Anim.clearAll()` | 可构建横屏面板及果冻弹跳动效。任务条、寻路、快捷地图面板和移动端控件触区随 Phase 2 验收。 |
| 服务端时钟与排行榜 | `DouyinUtility.GetServerUnixTime()`、`DouyinUtility.GetServerTime()` | 本地预览已经取到 Unix 时间戳（以秒表示的服务器时间）。跑酷和赛车需要由房间权威端确认起终点、顺序和结果，再写入榜单。专服或联网房的校验在对应阶段完成。 |
| 持久化存档 | `DouyinDataService.GetDataStore(name, scope, all_scope)`、`store:GetData(key)`、`store:SetData(key,value[,options])`、`store:UpdateData(key,callback)` | 数据层使用 `star_cute_player`，玩家标识用作独立作用域，固定键为 `profile`。首次建立记录需要指定单一写入方。已存在记录在更新回调中检查版本。实际联网读写由调用方置于 `DATASTORE(...)`，专服模式由服务端执行。本轮校验本地默认、异常存档和模拟读写。 |
| 载具与生命周期 | 官方四轮载具模板的刚体速度、Box Trigger（盒形触发器）、`Seat`、`Stand`，以及 `official.core.spawn` 的 `Spawn.spawn(context, sourcePath, options, onSpawn?)` 和 `destroy(go)` | 四轮模板采用速度驱动。三车差异要落实到加速、转向、抓地、刹车响应和车重参数，试车时验证实际速度曲线。共享生成的实体按所选房间同步模式登记与回收。 |
| 粒子、声音、动作及镜头 | `ParticleSystem:Play(...)`、`AudioSource:PlayOneShot(...)`、`official.effect.playback`、`official.anim.playback`、`DouyinCameraService.GetCamera()`、`SetYaw(yaw)`、`SetPitch(pitch)`、`SetOffset(offset)` | 奇观、留影及载具表现可使用已有播放入口。运镜接管时保存原视角和玩家权限，结束、中断及跳过都归还给默认相机与角色。 |

接口出处为随包 `kit/guides/prefab.md`、`kit/references/skills/prefab-edit/scripting/`、`kit/references/skills/hamlet-skill/references/`，以及 `lua-support/Meta/DouyinWorldSdkApi/Global.d.lua` 和 `UnityEngine.d.lua`。可复查 [CLI 预制体指南](/Applications/造世界编辑器.app/Contents/Resources/addon/awc-cli/kit/guides/prefab.md)、[UI 动效](/Applications/造世界编辑器.app/Contents/Resources/addon/awc-cli/kit/references/skills/prefab-edit/scripting/references/official-api/ui/animation.md)、[载具模板](/Applications/造世界编辑器.app/Contents/Resources/addon/awc-cli/kit/references/skills/prefab-edit/resources/model/interaction/template-guides/four-wheel-vehicle.md)、[云存档 Lua 指南](/Applications/造世界编辑器.app/Contents/Resources/addon/awc-cli/kit/references/skills/hamlet-skill/references/best-practice/database/data-store-lua.md)。

## Phase 1 场景坐标

| 岛屿 | 地表中心（X、Y、Z，米） | 白盒地标 |
| --- | --- | --- |
| 糖云萌灯市 | `(0, 0, 0)` | 棉花云牌坊、编号传送碑、星猫广场、炼灯坊、星猫抓娃娃机和祈愿台 |
| 彩虹弹跳云谷 | `(140, 10, 0)` | 12 处跑酷落台、4 面存档旗和滑索起点 |
| 听风猫铃谜境 | `(-140, 5, 0)` | 五音猫铃、月洞门、星球与双压板、秘密云桥位置 |
| 星海垂钓与萌宠湾 | `(0, -12, 145)` | 垂钓码头、4 个钓位、水族馆和萌宠草坪 |
| 观星游乐云顶 | `(0, 32, -155)` | 摩天轮、五槽祭坛和 `Y = 41` 的星轨环道。环道宽 9 米，通过 7.5 米宽坡道及平接段进入。 |

地图两轴跨度为 385 × 396 米，登记 31 个统一资产 ID 和 98 个锚点。主岛从左到右五座传送台为 1 西、2 南、3 主、4 北、5 东，四座副岛均有 3 号返程台。踩上彩圈约 1 秒即可到达，起点与落点留有间隔。六处留影机位已有坐标，摩天轮顶厢和星鲸舞台是预留空中锚点。

布局复建以 [world_registry.lua](../config/world_registry.lua) 为坐标源，[phase1_layout.json](../scenes/phase1_layout.json) 记录 GLB 锚点和碰撞网格。用 Lua 5.3 和 Three.js 0.183.0 生成或核对产物。

```sh
node tools/build_whitebox.mjs --lua /path/to/lua --three-root /path/to/node_modules/three --check
luac -p config/world_registry.lua core/player_state.lua runtime/phase1_portals.lua
```

## 本地验证结果

- GLB 校验 0 错误、0 警告。造世界预制体校验和构建通过，归档记录为 91,452 个三角面。
- 本地预览逐一核对了 98 个锚点坐标，确认 96 个地面锚点可落地，并通过 4 段环道、7 处坡道采样和坡顶实走。四个岛间间隙均为空。
- 实走触发 9 座传送台，采样耗时约 1.05–1.16 秒，全部落在对应到达点，角色保持可移动。提前离开传送圈可取消，抵达后无自动返跳。
- Lua 5.3 语法检查通过。数据层完成 75 项离线断言，覆盖默认存档、字段校正、玩家隔离、日期、写入中断和版本冲突。造世界绑定脚本作用域通过了原生 `dkjson` 序列化往返测试，默认存档为 3,090 字节。
- 造世界保存回执为 `committed`，`hasUnsavedChanges=false`。

正式玩法、云存档联测、横屏触控、成品资源预算和多闪真机帧率分别随对应阶段核验。
