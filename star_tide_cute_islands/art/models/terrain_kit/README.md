# 星潮萌岛 · 岛屿地形素材套件

[Blender 源文件](star_tide_terrain_kit.blend)包含八个模型场景及各自的布光预览。GLB 是独立的三维模型文件。

[查看八款模型总览](preview.png)

GLB 使用米制，`+Y` 向上，正面或临崖外侧朝 `+Z`。发光来自自发光材质，预览的柔和光晕由后期渲染生成。
铺装、平台的表面和坡沿为可见几何，实际通行效果取决于场景实例的碰撞体设置。

## 模型与面数

按导出后的三角面统计。三角面是渲染使用的三角形。完整尺寸和挂点坐标见 [manifest.json](manifest.json)。

| 模型 | 三角面数 / 上限 | 摆放说明 |
| --- | ---: | --- |
| [星月奶油拼花广场地台](star_moon_cream_plaza.glb) | 1,474 / 1,500 | 底部中心贴地，主走面高约 0.063 米，琥珀镶边向外降至约 0.012 米。 |
| [童话卵石步道砖](fairytale_pebble_tiles.glb) | 1,218 / 1,500 | 底部贴地，三块可分别调整，石砖走面高约 0.058–0.067 米。 |
| [糖果悬崖云岩包边](candy_cliff_cloud_edging.glb) | 2,212 / 2,500 | 将 `CliffRim` 对准悬崖顶缘，`+Z` 朝向落差侧。参考圆弧半径为 4.60 米。 |
| [星星花坛围栏](star_flowerbed_fence.glb) | 1,908 / 2,500 | 按 `FenceLeft`、`FenceRight` 对齐两端立柱中心，参考圆弧半径为 3.43 米。 |
| [童话双层蛋糕圆台](fairytale_cake_terrace.glb) | 2,552 / 3,000 | 底部中心贴地，下层蜜桃粉面高 0.149 米，上层薄荷青面高 0.299 米。 |
| [星草双灌木组合簇](starlight_shrub_cluster.glb) | 1,646 / 1,800 | 根部中心贴地，适合靠树根、墙角与路肩旋转摆放。 |
| [星海瀑布浪花潭](star_sea_waterfall_pool.glb) | 2,858 / 3,000 | 底部中心为原点，将瀑布落点对准 `FallImpact`。水体使用半透明自发光材质。 |
| [星河棉花糖云毯](galaxy_marshmallow_cloud_bed.glb) | 3,418 / 3,500 | 原点与 `CloudTop` 对应云顶最高标高，云体向下延伸。 |

## 重建

从工作区根目录运行以下命令。总览排版使用装有 Pillow 的系统 `python3`。

```zsh
blender --factory-startup -b -t 8 --python-exit-code 1 \
  --python star_tide_cute_islands/tools/build_terrain_kit.py
```
