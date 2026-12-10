# 星光主题图标提示词

使用内置 ImageGen 逐张生成。PNG 交付尺寸为 512 × 512，文件名对应项目中的道具标识。

## 星光币

```text
Use case: stylized-concept. Asset type: one standalone square mobile game inventory icon, 1:1 canvas, transparent exterior.
Scene/backdrop: one centered face-on rounded-square squircle badge, occupying about 86% of canvas width and height, with a fully visible outline and even transparent margin on every side. Its interior is a dark midnight navy-to-violet starry sky with a sparse sprinkling of tiny stars and a soft purple glow near the lower center. A slim, subtly beveled warm amber-gold rim emits a soft restrained glow, with gently rounded corners and no ornaments. The starry sky is clipped inside the gold frame. Everything outside the rim and its subtle glow is truly transparent.
Subject: a single chunky gold Starlight Coin, circular and thick, tilted slightly in three-quarter view so its round face and a hint of milled edge read clearly. A big raised five-pointed star is the only marking on the coin. Rich honey-gold with a creamy highlight, subtle amber shadow and two tiny gleams. A single centered hero object, with a distinctive clear silhouette, filling about 67% of the frame's interior without touching its rim.
Style: adorable chibi 3D cartoon mobile game icon, soft inflated forms, sophisticated hand-painted impasto shading and soft rounded bevels, bright luminous candy colors, warm top-left key light, readable at 48px. Crisp contour, restrained star dust and bloom. Text: none. No letters, numbers, labels, watermark, UI mockup, extra icons or extra objects.
```

## 其余图标共用提示词

参考图 1 为星光币生成原图。萌宠另用[角色模型预览图](../models/starlight_pets/star_tide_pets_preview.png)作为参考图 2。

```text
Use case: stylized-concept. Produce exactly one square, standalone mobile-game inventory icon for the same set as input Image 1. Treat Image 1 as the badge and rendering reference. Replace the coin in the center with the single subject described below. Match the exact-sized, face-on rounded square badge, same slim glowing warm gold outline, even transparent outer padding, and deep navy-purple sky with subtle sparse stars inside the frame. Keep the entire rim visible and make all area outside the rim's soft glow genuinely transparent. Soft chubby sculpted 3D cartoon forms, hand-painted impasto shading, luminous candy colors, warm upper-left highlight. Clean large silhouette centered within the sky, about 70% of its interior, with a clear gap to the rim. Clear at mobile inventory size. No lettering, numbers, labels, watermarks or UI layout.
```

按下方清单追加对应段落，再以 `Subject: ` 开头追加该图标的主体提示词。

## 材料与星章

| 图标 | PNG 文件 | 主体提示词 |
| --- | --- | --- |
| 流光星砂水晶 | `mat_starsand.png` | One plump translucent honey-gold stardust crystal, a short broad hexagonal point with two smaller attached facets at its base. Amber, lemon and delicate violet refractions, with tiny gold star flecks suspended within. Thick polished glassy bevels and a simple readable gem silhouette. |
| 棉花糖云晶 | `mat_cloud_sugar.png` | One low, round, cloud-shaped candy crystal: three big marshmallow lobes with softly faceted translucent mint-jade and cotton-candy blush, creamy top highlights and a jewel-like mint lower edge. Puffy cotton candy silhouette with luminous translucent facets; a compact material item. |
| 百工星灯 | `badge_craft_lantern.png` | One chunky achievement medal: a round deep coral enamel medallion with a fine gold bevel, holding a prominent raised rounded golden-orange sky lantern with a luminous five-point star aperture in its center, and a tiny hanging tassel. The lantern symbol dominates the entire medal design. |
| 弹跳星章 | `badge_parkour_wing.png` | One chunky achievement medal: round sky-blue enamel medallion with a fine gold bevel, bearing a raised ivory pair of stubby wings curved upward around a plump pale-gold star. Strong upward wing silhouette, clear cyan accents. |
| 灵韵星章 | `badge_puzzle_bell.png` | One chunky achievement medal: round violet enamel medallion with a fine warm-gold bevel, bearing one large raised golden round cat-ear chime bell, a dark bell slit and a small turquoise clapper. Clearly recognizable as a bell at tiny icon size. |
| 汐光星章 | `badge_fishing_pearl.png` | One chunky achievement medal: round turquoise enamel medallion with a fine gold bevel, bearing an open scallop shell in mint turquoise with a large opalescent lavender-white pearl and a single curved cresting wave below. The pearl stays dominant. |
| 极速星章 | `badge_race_trophy.png` | One chunky achievement medal: round carmine/ruby enamel medallion with a fine gold bevel, bearing a raised chunky gold two-handled racing trophy cup marked with a simple tiny pale-gold star, flanked by a single bold cream speed streak. Clear trophy silhouette. |

## 萌宠头像

```text
Image 2 is a character sheet supplied only as a design reference for the one specified species and its signature details. Repaint it as an expressive, head-dominant chibi avatar in Image 1's frame and paint style. Make the cheeks plump, the smile clear, and keep the ears and signature accessory completely inside the badge. Exclude all text, labels, and other pets from Image 2.
```

| 图标 | PNG 文件 | 主体提示词 |
| --- | --- | --- |
| 星光团子猫 | `pet_star_cat.png` | Top left in Image 2. A cream-white dumpling kitten's round face, two short pink-lined triangular ears tipped with golden five-pointed decorations, rosy cheeks, crescent smiling eyes and a small rose nose. Face forward, nearly head only. |
| 棉花云兔 | `pet_cloud_bunny.png` | Top middle in Image 2. One cotton-candy pink baby lop bunny portrait; two floppy long ears curl beside its round face, little cream cloud tuft and one small ivory star clip, strawberry cheeks, friendly crescent eyes. Keep the complete ear silhouette. |
| 胖胖灯笼鱼 | `pet_lantern_fish.png` | Top right in Image 2. Close-up of one spherical tangerine-amber lanternfish pet with a round happy face, glossy amber surface, rosy star freckles, and a gold five-point lamp dangling from its curved forehead stalk. A tiny fin at the cheek and a hint of tail, head dominates. |
| 脆脆星龟 | `pet_biscuit_turtle.png` | Bottom left in Image 2. One sweet mint-green baby turtle's rounded face in close-up, softly flushed cheeks and happy crescent eyes, with the upper part of its signature thick golden shortbread shell shaped like a five-point star visible directly behind the head. No separate biscuits. |
| 果冻小云鲸 | `pet_jelly_whale.png` | Bottom middle in Image 2. Close-up of one smiling blueberry-lavender jelly baby whale, plump round translucent cheeks with star flecks, a tiny three-drop cloud-white spout on top, and a small periwinkle tail just visible above its right side. Face fills the icon. |
| 铃铛耳小狐 | `pet_bell_fox.png` | Bottom right in Image 2. One peach-orange fox's face portrait, large pointed ears and creamy white inner ears and muzzle, happy crescent eyes, a hint of lilac scarf and one round golden bell under its chin. No full body. |

## 鱼获

```text
A collectible catch icon. Show the entire animal from head to tail, including its signature fins, in a compact swimming pose. Give it a clear cheerful expression, distinctive profile and immediate silhouette.
```

| 图标 | PNG 文件 | 主体提示词 |
| --- | --- | --- |
| 小星鱼 | `fish_star.png` | One small chubby butter-yellow fish with a soft golden five-point star silhouette to its main body and one little coral-orange fan tail. Sparkling round eyes, peach cheek, creamy highlight, one tiny golden side fin. Read immediately as a fantasy star-shaped fish. |
| 蜜桃水母 | `fish_peach_jelly.png` | One translucent peach-pink baby jellyfish, peach-shaped bouncy domed bell with a soft coral gradient, three short thick curled jelly tentacles below and two tiny smiling eyes. Soft peach-pink to pale apricot translucency, recognizable mushroom-like jellyfish silhouette. |
| 糖果海马 | `fish_candy_seahorse.png` | One chubby baby seahorse in three-quarter profile, bubblegum pink and lavender curled tail, a short rounded snout, mint-green rounded dorsal fin and soft candy-stripe ridges on its belly. Clearly visible tightly curled tail and rounded seahorse crest. |
| 荧光团子豚 | `fish_glow_puffer.png` | One inflated neon mint-lime baby pufferfish, round as a dumpling with a cream underside, widely spaced short soft yellow puffer spines around its contour, two tiny leaf fins, round puckered lips and playful eyes. Bright lime glow, little speckles and stubby tail. |
| 月光锦鲤 | `fish_moon_koi.png` | One luminous ivory-and-periwinkle fancy koi curving into a crescent, with a restrained gold crescent mark on its forehead, a few irregular lavender scales, tiny koi barbels and a graceful broad translucent blue-white two-lobed tail. Rounded chibi head, pearl sheen, complete curved silhouette. |
| 彩虹灯笼鱼 | `fish_rainbow_lantern.png` | One round turquoise tropical anglerfish with colorful iridescent fan fins in distinct coral, gold and lavender bands and one long curling lure tipped by a glowing rainbow orb. Bright teal body and a rainbow tail with bright candy colors. Wide happy eyes, no teeth. Keep the full lure and tail in frame. |
| 星绒鳐 | `fish_star_ray.png` | One velvety lilac-and-teal chibi manta ray swimming diagonally, with broad triangular rounded manta fins, a pale mint underside, small smiling face, and a tapering curled tail. Pale golden star freckles on its lavender wing tops, and light violet edge highlights. Strong flattened diamond-wing silhouette. |
| 银河胖胖鲸 | `fish_galaxy_whale.png` | One stout chibi galaxy whale, full-body three-quarter profile, periwinkle navy back with a vivid bright magenta/cyan galaxy swirl and miniature star flecks, a plump milky underside, rounded pectoral fins and a strong raised fluke tail. Sweet wide eye, no water spout, readable whole whale silhouette. |

## 赛车

```text
Render the complete, driverless vehicle with its entire wheels and controls, viewed three-quarter front from slightly above. Nose points toward the lower left. A rounded toy-like silhouette that remains clear in a small inventory slot.
```

| 图标 | PNG 文件 | 主体提示词 |
| --- | --- | --- |
| 灵巧星猫滑板车 | `car_cat_scooter.png` | One nimble chubby turquoise-and-cream two-wheel kick scooter, with a short wide standing deck, upright T-shaped handlebars, black rubber wheels with gold star hubs, and a distinctive small rounded cute cat-ear front fairing. No seat. Cat-face fairing is a decorative shape on the scooter. Full two-wheel silhouette. |
| 均衡云朵卡丁车 | `car_cloud_kart.png` | One toy go-kart with a compact cloud-shaped rounded cream body, pastel-blue side scallops, lavender open single-seat cockpit with visible steering wheel, and chunky coal-purple tires with cream rims. A squat four-wheel kart, clean toy racing silhouette with one little cloud motif. |
| 极速糖果火箭车 | `car_candy_rocket.png` | One chubby four-wheeled rocket race car with a candy-red rounded rocket nose, creamy pink candy stripes, a small lilac-blue bubble windshield, two compact orange rocket boosters at the rear and dark plum racing tires. Low aerodynamic candy toy car with a tiny warm booster glow. All components attached. |

## 星光飞鸢

```text
Keep both wings and both ribbons visible within the inner sky, with a generous gap to the rim. No pilot or scene.
```

| 图标 | PNG 文件 | 主体提示词 |
| --- | --- | --- |
| 星光飞鸢 | `mount_star_kite.png` | One swallow-shaped flying kite glider in a lifted near-frontal three-quarter view, with a complete broad spread-wing outline in pale celadon and milky-cream silk paper. Fine glowing gold piping and spars trace its smoothly curved wings, and a prominent raised gold star sits at the center. Two short waving golden ribbon tails accent the forked rear. Compact chubby chibi craft with a bright sky-blue tint at each wingtip, readable as a crafted kite with simple panels and silk sheen. |
