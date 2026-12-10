# 《星潮灯市：浮空奇物岛》真实 API 映射简报

## 造世界编辑器 2.0.1 原生交付

原生仔仔世界已在用户的「最近编辑」登记为《星潮灯市浮空奇物岛》。编辑器项目名的字符规则要求省略冒号。通过随包 `douyin-world 2.0.1` 创建项目，使用 `authoring resource model import` 恢复白盒模型，经 `authoring prefab validate/build` 和 `authoring result archive` 进入 `scene import`，最终 `scene save` 回执为 `committed` 且 `hasUnsavedChanges=false`。归档是供当前项目引用的开发资源。 [本机编辑器项目](</Users/a111/Library/Application Support/AI World Creator/projects/project-d551284d-5da7-4a78-aea1-0574817d513e/project.json>)

| 校验项 | 2.0.1 实测 |
| --- | --- |
| 坐标与碰撞 | 当前模型导入链路镜像 X 轴，白盒生成时采用 Z 轴镜像。作者实例绕 Y 轴旋转 180°对齐。主场景读回 46 个锚点的位置与清单一致，可走面的 18 个静态碰撞体在预览中均可承托。46 条垂直射线全部命中，岛外抽查到 `Y=-9` 无碰撞。 |
| 出生与移动 | 原生出生点为 `(0, 0.25, -33)`、朝向 `0°`，比白盒定位标记抬高 `0.25m` 供角色落地。键盘 `W` 测得跟随镜头向北移动 `9.49m`，高度基本稳定。 [本地预览截图](../scenes/phase1_preview.png) |
| Lua | 两份源码已放入原生项目 `scripts/client/config/` 与 `scripts/client/core/`。通过运行时客户端入口验证真实 `require` 加载、18 个采集点、10 格图鉴、任务初值和星砂 `99` 上限。临时验证入口已逐字节恢复，运行检查无临时挂钩。 |
| 环境与容量 | 已应用编辑器官方「黄昏」预设并调整靛蓝雾色，最终本地预览确认天空已生效。场景容量面板读数为 `23 / 5000`（`0.46%`）。 |
| 预览边界 | 已验证可行走的三岛白盒和数据层。精模、多闪真机、云存档写入和 Phase 2 玩法尚待相应阶段验收。 |

## Phase 0 首次探测结果

本机为 macOS 26.6.2、Apple Silicon（`arm64`）、`zsh`。工作区原有一份 [中文产品需求文档](../星潮灯市-浮空奇物岛-产品需求文档-prd.md)，没有工程配置、场景、资产、Lua 脚本或 Git 仓库。实际文件名与指定的 `star_tide_lantern_market_prd.md` 不同。冲突项采用本轮规格，包括所有采集点 30 秒个人冷却、炼造第 5 次触发保底，以及底部两侧 HUD 禁区（HUD 指常驻界面）。

安装包的 `Info.plist` 和 `app.asar` 项目清单均报告 `1.0.82`。从包内执行 `opencode --version` 得到 `1.17.0-internal.06d3101a`，`opencode --help` 列出 `run`、`agent`、`serve`、`session` 等 Agent 命令。工作区、PATH、应用包及更新缓存未找到 `1.0.99` 的独立场景 CLI（命令行工具）。本机编辑器启动后停在抖音登录页，原生场景写入、GLB 导入和「本地预览」尚未验证。[抖音虚拟创作平台](https://vcreate.douyin.com/)

## 核心接口映射

SDK 指编辑器附带的软件开发工具包。「有声明」表示能追溯到本机 `1.0.82` SDK 签名，运行权限和多闪行为仍需实测。

| 能力 | 已找到的入口 | 使用条件或降级方案 |
| --- | --- | --- |
| 场景编排与 MIX（多资源组合归档） | 内置 Agent 工具 `archive({ target = "resource", targetId = mapId })`、`archive({ target = "mix", targetId = mixId })`。Placement 分支依赖编辑器渲染与导出宿主，输出标准为米制、Y 轴向上、`x,y,-z` 转换。 [内置 Tools README](</Applications/造世界编辑器.app/Contents/Resources/addon/agent-runtime/tools/README.md:47>) | Phase 1 用随包 Three.js 导出器生成 GLB（带场景节点的 3D 模型），另附锚点清单。导入后需要配置编辑器的出生点、静态网格碰撞和对应组件。 |
| 资产生成与检查 | 内置 `aigc_generate_topology` 生成 Module 网格，`geometry_asset_library` 提供几何库，`inspect_glb_model` 读取模型节点和包围盒。 [内置 Tools README](</Applications/造世界编辑器.app/Contents/Resources/addon/agent-runtime/tools/README.md:88>) | Phase 1 用可重建的基础几何体占位。建筑精模和编辑器容量读数留待目标环境验证。 |
| 横屏 UI | 随包模板用 `root:AddComponent(typeof(Canvas))` 添加画布并设 `RenderMode.ScreenSpaceOverlay`，SDK 声明 `Button.onClick` 与 `DouyinUIService.onScreenResolutionChanged`。 [画布模板](</Applications/造世界编辑器.app/Contents/Resources/addon/agent-runtime/templates/module-interaction/assets/pickup-raycast-rifle/pi-rifle-controls.lua:174>) [按钮声明](</Applications/造世界编辑器.app/Contents/Resources/addon/lua-support/Meta/UnityApi/UnityEngine.UI.d.lua:310>) [分辨率事件](</Applications/造世界编辑器.app/Contents/Resources/addon/lua-support/Meta/DouyinWorldSdkApi/Global.d.lua:8215>) | 自定义面板使用独立画布。纯净留影可隐藏项目自有图层，系统操作区保留。横屏位置、56 像素热区和 300 毫秒节流需实机核验。 |
| 事件通信 | `DouyinScript:SendMessageToOwner(method, ...)`、`:SendMessageToTarget(method, target, ...)`、`:SendMessageToAll(method, ...)`。`DouyinNetService.OnNetworkSettled(callback)` 通知房间同步就绪。 [消息声明及示例](</Applications/造世界编辑器.app/Contents/Resources/addon/lua-support/Meta/DouyinWorldSdkApi/Global.d.lua:6997>) [房间就绪接口](</Applications/造世界编辑器.app/Contents/Resources/addon/lua-support/Meta/DouyinWorldSdkApi/Global.d.lua:6033>) | 优先验证同房事件和可信结算端。客户端广播可以驱动表现，计数、去重和 Buff（限时增益）结算需要另行验证执行权限。 |
| 服务端时间 | `DouyinUtility.GetServerUnixTime()` 返回服务器 Unix 秒级时间戳。`DouyinUtility.GetServerTime()` 返回默认 UTC 的 `System.DateTime`。 [时间声明](</Applications/造世界编辑器.app/Contents/Resources/addon/lua-support/Meta/DouyinWorldSdkApi/Global.d.lua:8372>) | 每日礼物、烟花、采集增益使用可信时间，日期转换统一放在运行层。网络未就绪时暂缓结算。 |
| 物理、传送与控制 | `Rigidbody:AddForce(force, mode)` 声明 `ForceMode.Impulse`。在仔仔侧可查到 `DouyinActor:Jump()`、`jumpHeight`、`:Teleport(pos[, rot])`、`:Immobilize(immobile)`、`:GetStateEnabled(type)`、`:SetStateEnabled(type, enable)`。 [刚体声明](</Applications/造世界编辑器.app/Contents/Resources/addon/lua-support/Meta/UnityApi/UnityEngine.d.lua:29880>) [跳跃与状态](</Applications/造世界编辑器.app/Contents/Resources/addon/lua-support/Meta/DouyinWorldSdkApi/Global.d.lua:4148>) [锁摇杆](</Applications/造世界编辑器.app/Contents/Resources/addon/lua-support/Meta/DouyinWorldSdkApi/Global.d.lua:4890>) [传送](</Applications/造世界编辑器.app/Contents/Resources/addon/lua-support/Meta/DouyinWorldSdkApi/Global.d.lua:5457>) | 默认仔仔刚体可用性未验证。若冲量不可用，可用有落点容错的受控跃迁，保留起跳、抛物线观感和落台。`Immobilize` 的声明只覆盖摇杆，跳跃锁需要独立验证。临时接管在正常、退出、超时、异常四条路径统一恢复。 |
| 运镜与留影 | `DouyinCameraService.GetCamera()`、`GetYaw()`、`SetYaw(yaw)`、`GetPitch()`、`SetPitch(pitch)`、`StartPhotograph()`、`StopPhotograph()`。 [相机声明](</Applications/造世界编辑器.app/Contents/Resources/addon/lua-support/Meta/DouyinWorldSdkApi/Global.d.lua:5510>) | 目标端若只支持跟随镜头，可用可跳过的 8 秒偏航及俯仰变化，起始角度可恢复。自由轨道运镜、独立相机权限和多闪留影入口都需要实机验证。 |
| 玩家存档 | 随包样例调用 `DouyinDataService.GetDataStore(name, scope, all_scope)`，再用 `store:GetData(key)`、`:SetData(key, value[, options])`、`:UpdateData(key, fn)`。网络操作放在 `DATASTORE(function() ... end)` 内。SDK 的读取和更新样例返回状态码、值和元数据。 [存储域声明](</Applications/造世界编辑器.app/Contents/Resources/addon/lua-support/Meta/DouyinWorldSdkApi/Global.d.lua:623>) [更新示例](</Applications/造世界编辑器.app/Contents/Resources/addon/lua-support/Meta/DouyinWorldSdkApi/Global.d.lua:2114>) | 用 `playerOpenID` 隔离存档域，固定键 `profile`。旧版本与空字段在读取时补齐，读失败的默认数据无写回权限。更新校验存档版本号。SDK 的首次建档使用独立 `SetData`，联调时需要按玩家建立唯一写入方。 |

SDK 的 `DouyinWorldSDK-2.20.1.unitypackage` 示例中另有 `DouyinPlayerDataStore.lua`，能交叉确认玩家存储读取、设置、更新的范式。其示例封装与桌面包声明分属不同层，Phase 1 使用桌面 Lua 示例证实的底层签名。云存档只通过了本地模拟接口的往返、旧表修复、失败重试与过期写入保护测试。

## 白盒产物与验证

- [Lua 配置](../config/world_registry.lua) 是物品、任务、签文、白盒坐标的来源。Q1 采用拾取三颗，Q2 采用炼成一盏 R 或 SR 天灯。天灯堆叠 `50`、祭坛信物 `5` 是本阶段采用的配置值。图鉴十项为三材料、四天灯、三信物。
- [数据层](../core/player_state.lua) 维护版本化玩家存档和游戏内背包，不依赖 UI 或场景，留有服务端日键字段。`PlayerState.new()` 可独立创建默认数据，`load()` 和 `save()` 由运行层在房间就绪后的 `DATASTORE` 上下文调用。运行层仍需验证资源归档后的自定义 Lua 模块加载路径。
- [场景 GLB](../scenes/phase1_whitebox.glb) 和 [锚点清单](../scenes/phase1_anchors.json) 由同一份坐标生成。包含 18 个可走面、13 处接缝、46 个命名锚点、4,028 个三角面。自出生点到最远可走面边角为 `119.60m`。主街 `Y=0`、祭坛 `Y=18`，东岛四级落台为 `Y=2/4/6/8`，西岛二层为 `Y=4.5`。锚点按 `0.5m` 水平网格贴地。
- 以 `1.65m` 作为白盒角色身高估值。标准门框净高 `4.5m`，月洞门内径 `4.74m`、门槛 `0.36m`。现有三角面统计覆盖白盒，最终精模面数、碰撞和容量 `≤75%` 仍需编辑器读数。
- 两个模块通过随包 Lua 5.3 编译器与 Lua `5.3.6` 的 `luac -p`。随包 GLB 读取器能读取场景，几何射线在所有 46 个锚点处命中对应的上表面。官方 GLB 格式检查为 `0` 错误、`0` 警告。 [Lua 下载及校验值](https://www.lua.org/ftp/) [Khronos GLB 验证器](https://github.com/KhronosGroup/glTF-Validator)

## 本地复现

从工作区根目录运行。`--lua` 可指定 Lua 5.3 可执行文件。`--editor-app` 可指定仍随包提供旧 Three.js 导出器的编辑器路径。编辑器升级至 `2.0.1` 后，可用 `--three-root` 指向固定版本的原版 Three.js 包。`--check` 只读比较现有产物，已验证 `three@0.183.0` 可逐字节复现。 [Three.js r183](https://github.com/mrdoob/three.js/releases/tag/r183)

```zsh
luac -p config/world_registry.lua core/player_state.lua
node --check tools/build_phase1_whitebox.mjs
whitebox_tools=$(mktemp -d)
npm --prefix "$whitebox_tools" install --ignore-scripts three@0.183.0
node tools/build_phase1_whitebox.mjs --lua lua \
  --three-root "$whitebox_tools/node_modules/three" --check
```

若需重建白盒，去掉 `--check`。目标版本导入后，GLB 根节点用原点和单位缩放。`walk_surfaces` 下各可走面使用静态网格碰撞，`world_anchors` 是无碰撞的定位标记，`whitebox_structure` 是白盒建筑和桥栏占位。编辑器字段以清单内 `editor_position_m` 为准，`gltf_position_m` 供解析二进制资产时对照。

## 「本地预览」三个检查点

1. **出生与主街**。将原生出生点设在 `spawn` 并朝北。走过渡云牌坊、灯笼廊桥，分别到灯坊与祈愿台，检查出生朝向、门框通行、桥接缝和主岛六处星砂贴地。
2. **东西岛高差**。确认东西桥可连续步行。用预览起点或编辑器定位依次核对东岛四个起跳点及 `Y=2/4/6/8` 落台、顶层流云羽和滑索起终点。西岛顺坡上二层，核对三色风铃、光幕门、宝箱、月洞门及其脚下地面。
3. **北侧祭坛与留影**。从主街沿坡走到 `Y=18`，检查坡顶接缝、三个供奉槽、四个 `spot_01` 至 `spot_04` 的站位和朝向，核对岛外 `Y=-8` 下方没有阻挡坠落的地面碰撞。莲台冲量、滑索回程、光幕开门和坠落回传属于后续脚本验收。
