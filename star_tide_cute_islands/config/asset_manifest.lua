-- Local paths are relative to the five-island project root.
local model_paths = {
    cat_bell_puzzle = "art/models/cat_bell_puzzle.glb",
    cotton_cloud_gate = "art/models/cotton_cloud_gate.glb",
    lantern_workshop = "art/models/lantern_workshop.glb",
    star_cloud_whale = "art/models/observatory/star_cloud_whale.glb",
    stargazing_altar = "art/models/observatory/stargazing_altar.glb",
    mount_star_kite = "art/models/observatory/starlight_kite.glb",
    candy_windmill = "art/models/parkour/candy/candy_windmill.glb",
    floating_star_block = "art/models/parkour/candy/floating_star_block.glb",
    starlight_rainbow_bridge = "art/models/parkour/candy/starlight_rainbow_bridge.glb",
    caramel_swallow_lamp = "art/models/parkour/caramel_swallow_lamp.glb",
    marshmallow_bounce_cloud = "art/models/parkour/marshmallow_bounce_cloud.glb",
    peach_mint_donut = "art/models/parkour/peach_mint_donut.glb",
    star_checkpoint_flag = "art/models/parkour/star_checkpoint_flag.glb",
    starlight_boost_ring = "art/models/parkour/starlight_boost_ring.glb",
    wind_cat_pavilion = "art/models/parkour/wind_cat_pavilion.glb",
    cloud_cushion = "art/models/pet_playground/cloud_cushion.glb",
    gold_bell_yarn_01 = "art/models/pet_playground/gold_bell_yarn_01.glb",
    gold_bell_yarn_02 = "art/models/pet_playground/gold_bell_yarn_02.glb",
    pet_playground = "art/models/pet_playground/pet_playground.glb",
    star_cat_tree = "art/models/pet_playground/star_cat_tree.glb",
    sleeping_starlight_kitten = "art/models/sleeping_starlight_kitten.glb",
    star_cat_claw = "art/models/star_cat_claw.glb",
    fish_candy_seahorse = "art/models/star_sea_catches/fish_candy_seahorse.glb",
    fish_galaxy_whale = "art/models/star_sea_catches/fish_galaxy_whale.glb",
    fish_glow_puffer = "art/models/star_sea_catches/fish_glow_puffer.glb",
    fish_moon_koi = "art/models/star_sea_catches/fish_moon_koi.glb",
    fish_peach_jelly = "art/models/star_sea_catches/fish_peach_jelly.glb",
    fish_rainbow_lantern = "art/models/star_sea_catches/fish_rainbow_lantern.glb",
    fish_star = "art/models/star_sea_catches/fish_star.glb",
    fish_sunken_chest = "art/models/star_sea_catches/fish_sunken_chest.glb",
    star_sea_fishing_dock = "art/models/star_sea_fishing_dock.glb",
    star_trail_ferris = "art/models/star_trail_ferris.glb",
    race_guardrail = "art/models/starlight_asset_pack/race_guardrail.glb",
    startrack_coaster_station = "art/models/star_candy_pack/startrack_coaster_station.glb",
    startrack_coaster_train = "art/models/star_candy_pack/startrack_coaster_train.glb",
    startrack_coaster_star_gate = "art/models/star_candy_pack/startrack_coaster_star_gate.glb",
    starlight_floor_piano = "art/models/star_candy_pack/starlight_floor_piano.glb",
    cloud_bumper_car = "art/models/star_candy_pack/cloud_bumper_car.glb",
    candy_bumper_arena_fence = "art/models/star_candy_pack/candy_bumper_arena_fence.glb",
    star_dream_hot_air_balloon = "art/models/star_candy_pack/star_dream_hot_air_balloon.glb",
    star_cat_plaza_fountain = "art/models/star_candy_pack/star_cat_plaza_fountain.glb",
    street_lamp_garland = "art/models/star_candy_pack/street_lamp_garland.glb",
    starlight_farm_plot = "art/models/star_candy_pack/starlight_farm_plot.glb",
    glowing_starberry_cluster = "art/models/star_candy_pack/glowing_starberry_cluster.glb",
    cloud_star_pumpkin = "art/models/star_candy_pack/cloud_star_pumpkin.glb",
    smiling_golden_sunflower = "art/models/star_candy_pack/smiling_golden_sunflower.glb",
    pet_starlight_nest = "art/models/star_candy_pack/pet_starlight_nest.glb",
    star_sea_cave_arch = "art/models/star_candy_pack/star_sea_cave_arch.glb",
    star_crystal_cluster = "art/models/star_candy_pack/star_crystal_cluster.glb",
    cave_bounce_mushroom = "art/models/star_candy_pack/cave_bounce_mushroom.glb",
    cat_dessert_house = "art/models/star_candy_pack/cat_dessert_house.glb",
    star_cloud_milk_tea_stand = "art/models/star_candy_pack/star_cloud_milk_tea_stand.glb",
    star_sugar_art_stand = "art/models/star_candy_pack/star_sugar_art_stand.glb",
    lucky_star_capsule_machine = "art/models/star_candy_pack/lucky_star_capsule_machine.glb",
    thousand_wish_glow_tree = "art/models/star_candy_pack/thousand_wish_glow_tree.glb",
    npc_lamp_chef_cat = "art/models/star_candy_pack/npc_lamp_chef_cat.glb",
    npc_farm_cloud_rabbit = "art/models/star_candy_pack/npc_farm_cloud_rabbit.glb",
    npc_harbor_seal_captain = "art/models/star_candy_pack/npc_harbor_seal_captain.glb",
    npc_amusement_fox_director = "art/models/star_candy_pack/npc_amusement_fox_director.glb",
    npc_stargazing_owl_priest = "art/models/star_candy_pack/npc_stargazing_owl_priest.glb",
    star_cloud_whale_asset_pack = "art/models/starlight_asset_pack/star_cloud_whale.glb",
    starlight_kite_asset_pack = "art/models/starlight_asset_pack/starlight_kite.glb",
    starlight_lap_board = "art/models/starlight_asset_pack/starlight_lap_board.glb",
    startrail_boost_lane = "art/models/starlight_asset_pack/startrail_boost_lane.glb",
    startrail_start_finish_arch = "art/models/starlight_asset_pack/startrail_start_finish_arch.glb",
    starlight_mushroom_cluster = "art/models/starlight_mushroom_cluster.glb",
    pet_lantern_fish = "art/models/starlight_pets/amber_lanternfish.glb",
    pet_bell_fox = "art/models/starlight_pets/bell_scarf_fox.glb",
    pet_jelly_whale = "art/models/starlight_pets/jelly_cloud_whale.glb",
    pet_cloud_bunny = "art/models/starlight_pets/peach_lop_bunny.glb",
    pet_biscuit_turtle = "art/models/starlight_pets/star_cookie_turtle.glb",
    pet_star_cat = "art/models/starlight_pets/stardust_kitten.glb",
    badge_craft_lantern = "art/models/starlight_props/badge_craft_lantern.glb",
    badge_fishing_pearl = "art/models/starlight_props/badge_fishing_pearl.glb",
    badge_parkour_wing = "art/models/starlight_props/badge_parkour_wing.glb",
    badge_puzzle_bell = "art/models/starlight_props/badge_puzzle_bell.glb",
    badge_race_trophy = "art/models/starlight_props/badge_race_trophy.glb",
    coin_star = "art/models/starlight_props/coin_star.glb",
    lnt_jelly_fish = "art/models/starlight_props/lnt_jelly_fish.glb",
    lnt_peach_cat = "art/models/starlight_props/lnt_peach_cat.glb",
    lnt_star_palace = "art/models/starlight_props/lnt_star_palace.glb",
    lnt_warm_bun = "art/models/starlight_props/lnt_warm_bun.glb",
    mat_celadon_star = "art/models/starlight_props/mat_celadon_star.glb",
    mat_cloud_sugar = "art/models/starlight_props/mat_cloud_sugar.glb",
    mat_starsand = "art/models/starlight_props/mat_starsand.glb",
    caramel_loveseat = "art/models/starlight_scenery/caramel_loveseat.glb",
    cat_moon_streetlamp = "art/models/starlight_scenery/cat_moon_streetlamp.glb",
    marshmallow_cloud_cluster = "art/models/starlight_scenery/marshmallow_cloud_cluster.glb",
    star_gate_portal = "art/models/starlight_scenery/star_gate_portal.glb",
    star_moon_floor_rune = "art/models/starlight_scenery/star_moon_floor_rune.glb",
    starflower_cluster = "art/models/starlight_scenery/starflower_cluster.glb",
    starlight_tree = "art/models/starlight_scenery/starlight_tree.glb",
    sugar_cloud_lantern_bridge = "art/models/starlight_scenery/sugar_cloud_lantern_bridge.glb",
    storybook_wood_wayfinder = "art/models/interconnect/storybook_wood_wayfinder.glb",
    starwind_lift_plinth = "art/models/interconnect/starwind_lift_plinth.glb",
    star_moon_cream_plaza = "art/models/terrain_kit/star_moon_cream_plaza.glb",
    fairytale_pebble_tiles = "art/models/terrain_kit/fairytale_pebble_tiles.glb",
    candy_cliff_cloud_edging = "art/models/terrain_kit/candy_cliff_cloud_edging.glb",
    star_flowerbed_fence = "art/models/terrain_kit/star_flowerbed_fence.glb",
    fairytale_cake_terrace = "art/models/terrain_kit/fairytale_cake_terrace.glb",
    starlight_shrub_cluster = "art/models/terrain_kit/starlight_shrub_cluster.glb",
    star_sea_waterfall_pool = "art/models/terrain_kit/star_sea_waterfall_pool.glb",
    galaxy_marshmallow_cloud_bed = "art/models/terrain_kit/galaxy_marshmallow_cloud_bed.glb",
    wish_lantern_stage = "art/models/wish_lantern_stage.glb",
    avatar_actions = "art/player_actions/星潮萌岛-六段仔仔动作.glb",
    five_island_whitebox = "scenes/phase1_whitebox.glb",
}

-- A resource ID is scoped to its owning prefab. The published URI is stored in
-- wprefabs/<prefab>/assets/models/<resource ID>/package/resource.json.
local editor_models = {
    ["model-cat-bell-puzzle"] = {
        model = "cat_bell_puzzle",
        prefabs = { "cute_islands_cat_bell" },
        matches_local_glb = true,
        referenced_in_saved_scene = true,
    },
    ["model-imported-0468ab3b36696adc52947550999ef500ef018b5658b270b02b718dc8ac39a09a"] = {
        model = "parkour_scenery",
        prefabs = { "cute_islands_cat_bell", "cute_islands_observatory_qa", "cute_islands_parkour", "cute_islands_star_sea_fishing", "cute_islands_stargazing_altar" },
        referenced_in_saved_scene = true,
    },
    ["model-imported-134ba20028d87308e3c90d3f492210d5e82bd669fd4b4c34dd3b001fe19aaf5b"] = {
        model = "starlight_boost_ring",
        prefabs = { "cute_islands_cat_bell", "cute_islands_observatory_qa", "cute_islands_parkour", "cute_islands_star_sea_fishing", "cute_islands_stargazing_altar" },
        matches_local_glb = true,
        referenced_in_saved_scene = true,
    },
    ["model-imported-396a07aa8f89d23612145959034eebbc291fb7b42d97f8b198729d301c72e5a9"] = {
        model = "peach_mint_donut",
        prefabs = { "cute_islands_cat_bell", "cute_islands_observatory_qa", "cute_islands_parkour", "cute_islands_star_sea_fishing", "cute_islands_stargazing_altar" },
        matches_local_glb = true,
        referenced_in_saved_scene = true,
    },
    ["model-imported-3e90c487e2a179d94e3d8b97d6b635258676b1de07e5c04324c88f284b597416"] = {
        model = "star_cat_claw",
        prefabs = { "cute_islands_cat_bell", "cute_islands_observatory_qa", "cute_islands_parkour", "cute_islands_star_sea_fishing", "cute_islands_stargazing_altar" },
        matches_local_glb = true,
        referenced_in_saved_scene = true,
    },
    ["model-imported-62af2fda854d7fabf14906b126c4f550f18667d02e2ba88bd7a1517a2a69ddc6"] = {
        model = "wind_cat_pavilion",
        prefabs = { "cute_islands_cat_bell", "cute_islands_observatory_qa", "cute_islands_parkour", "cute_islands_star_sea_fishing", "cute_islands_stargazing_altar" },
        matches_local_glb = true,
        referenced_in_saved_scene = true,
    },
    ["model-imported-887e49a7d3cc80d8cafd15fe9a5020726dec93d2aa4044620fea54ff4f3053ce"] = {
        model = "star_checkpoint_flag",
        prefabs = { "cute_islands_cat_bell", "cute_islands_observatory_qa", "cute_islands_parkour", "cute_islands_star_sea_fishing", "cute_islands_stargazing_altar" },
        matches_local_glb = true,
        referenced_in_saved_scene = true,
    },
    ["model-imported-cb038ce5ca1a7a086600b750ce0eebf5118134bf34c19e3142720f1ac1d8ceb1"] = {
        model = "caramel_swallow_lamp",
        prefabs = { "cute_islands_cat_bell", "cute_islands_observatory_qa", "cute_islands_parkour", "cute_islands_star_sea_fishing", "cute_islands_stargazing_altar" },
        matches_local_glb = true,
        referenced_in_saved_scene = true,
    },
    ["model-imported-d0ad2f4417504d350275d7e4e3f72360edc9f5f5e8abc08b06da76c47d011928"] = {
        model = "five_island_whitebox",
        prefabs = { "cute_islands_cat_bell", "cute_islands_observatory_qa", "cute_islands_parkour", "cute_islands_star_sea_fishing", "cute_islands_stargazing_altar" },
        matches_local_glb = true,
        referenced_in_saved_scene = true,
    },
    ["model-imported-d8c529056594b0ad6e5d056eaf61e983e9775bd14df905f6af8902a6ed5989af"] = {
        model = "cotton_cloud_gate",
        prefabs = { "cute_islands_cat_bell", "cute_islands_observatory_qa", "cute_islands_parkour", "cute_islands_star_sea_fishing", "cute_islands_stargazing_altar" },
        matches_local_glb = true,
        referenced_in_saved_scene = true,
    },
    ["model-imported-ec9c1a713e0c6b77498e36702b3b847512014dfa906ecdd8654d947db1a2b181"] = {
        model = "marshmallow_bounce_cloud",
        prefabs = { "cute_islands_cat_bell", "cute_islands_observatory_qa", "cute_islands_parkour", "cute_islands_star_sea_fishing", "cute_islands_stargazing_altar" },
        matches_local_glb = true,
        referenced_in_saved_scene = true,
    },
    ["model-imported-ecabd92e9ac7e82cc30f490b9fa43f51de5fc3e8ced5d2f59c7ca18684a6c4d5"] = {
        model = "lantern_workshop",
        prefabs = { "cute_islands_cat_bell", "cute_islands_observatory_qa", "cute_islands_parkour", "cute_islands_star_sea_fishing", "cute_islands_stargazing_altar" },
        matches_local_glb = true,
        referenced_in_saved_scene = true,
    },
    ["model-imported-f799644524fc89da360f14cf3920c7e00f2fc3dceb8a93b3285c17a6de2a6b7b"] = {
        model = "wish_lantern_stage",
        prefabs = { "cute_islands_cat_bell", "cute_islands_observatory_qa", "cute_islands_parkour", "cute_islands_star_sea_fishing", "cute_islands_stargazing_altar" },
        matches_local_glb = true,
        referenced_in_saved_scene = true,
    },
    ["model-west-scenery-puzzle"] = {
        model = "west_scenery",
        prefabs = { "cute_islands_cat_bell" },
        referenced_in_saved_scene = true,
    },
    ["model-north-observatory-terrain"] = {
        model = "north_scenery",
        prefabs = { "cute_islands_observatory" },
        referenced_in_saved_scene = true,
    },
    ["model-north-without-placeholders"] = {
        model = "north_scenery",
        prefabs = { "cute_islands_observatory" },
    },
    ["model-observatory-altar"] = {
        model = "stargazing_altar",
        prefabs = { "cute_islands_observatory" },
    },
    ["model-observatory-altar-final"] = {
        model = "stargazing_altar",
        prefabs = { "cute_islands_observatory" },
        referenced_in_saved_scene = true,
    },
    ["model-star-cloud-whale"] = {
        model = "star_cloud_whale",
        prefabs = { "cute_islands_observatory" },
    },
    ["model-star-cloud-whale-final"] = {
        model = "star_cloud_whale",
        prefabs = { "cute_islands_observatory" },
        matches_local_glb = true,
        referenced_in_saved_scene = true,
    },
    ["model-starlight-kite"] = {
        model = "mount_star_kite",
        prefabs = { "cute_islands_observatory" },
    },
    ["model-starlight-kite-final"] = {
        model = "mount_star_kite",
        prefabs = { "cute_islands_observatory" },
        matches_local_glb = true,
        referenced_in_saved_scene = true,
    },
    ["model-imported-62b5a462ffa496afa3d53abc744218c3bc7d40ac869f641f29ad0dcc44d1ae71"] = {
        model = "cat_bell_puzzle",
        prefabs = { "cute_islands_observatory_qa", "cute_islands_star_sea_fishing", "cute_islands_stargazing_altar" },
        matches_local_glb = true,
        referenced_in_saved_scene = true,
    },
    ["model-imported-a4badef7f07694a0c1c48ce3911a62995faedc6e3726b934c2c4cbf71a160dee"] = {
        model = "west_scenery",
        prefabs = { "cute_islands_observatory_qa", "cute_islands_star_sea_fishing", "cute_islands_stargazing_altar" },
        referenced_in_saved_scene = true,
    },
    ["model-cotton-cloud-gate"] = {
        model = "cotton_cloud_gate",
        prefabs = { "cute_islands_phase1" },
        matches_local_glb = true,
        referenced_in_saved_scene = true,
    },
    ["model-five-island-claw-whitebox"] = {
        model = "five_island_whitebox",
        prefabs = { "cute_islands_phase1" },
        matches_local_glb = true,
        referenced_in_saved_scene = true,
    },
    ["model-five-island-whitebox"] = {
        model = "five_island_whitebox",
        prefabs = { "cute_islands_phase1" },
    },
    ["model-lantern-workshop"] = {
        model = "lantern_workshop",
        prefabs = { "cute_islands_phase1" },
        matches_local_glb = true,
        referenced_in_saved_scene = true,
    },
    ["model-star-cat-claw"] = {
        model = "star_cat_claw",
        prefabs = { "cute_islands_phase1" },
    },
    ["model-star-cat-claw-final"] = {
        model = "star_cat_claw",
        prefabs = { "cute_islands_phase1" },
    },
    ["model-star-cat-claw-release"] = {
        model = "star_cat_claw",
        prefabs = { "cute_islands_phase1" },
        matches_local_glb = true,
        referenced_in_saved_scene = true,
    },
    ["model-wish-lantern-stage"] = {
        model = "wish_lantern_stage",
        prefabs = { "cute_islands_phase1" },
        matches_local_glb = true,
        referenced_in_saved_scene = true,
    },
    ["model-south-shore-scenery"] = {
        model = "south_shore_scenery",
        prefabs = { "cute_islands_star_sea_fishing" },
        referenced_in_saved_scene = true,
    },
    ["model-star-sea-fishing-dock"] = {
        model = "star_sea_fishing_dock",
        prefabs = { "cute_islands_star_sea_fishing" },
        matches_local_glb = true,
        referenced_in_saved_scene = true,
    },
    ["model-imported-9674a83c5786e17c386566d7f08a01978b3b21773beb37d67473d4d5bb83032f"] = {
        model = "star_sea_fishing_dock",
        prefabs = { "cute_islands_stargazing_altar" },
        matches_local_glb = true,
        referenced_in_saved_scene = true,
    },
    ["model-imported-bd57b5f54cc088129802418bd06c4e678979f51dceadcf7ee59665b0368707b7"] = {
        model = "south_shore_scenery",
        prefabs = { "cute_islands_stargazing_altar" },
        referenced_in_saved_scene = true,
    },
    ["model-star-trail-ferris"] = {
        model = "star_trail_ferris",
        prefabs = { "star_trail_ferris" },
        matches_local_glb = true,
        referenced_in_saved_scene = true,
    },
}

-- Phase 2 imported these model resources through the shared authoring prefab.
local phase2_models = {
    "candy_windmill", "caramel_loveseat", "cat_moon_streetlamp", "floating_star_block",
    "marshmallow_cloud_cluster", "mat_celadon_star", "mat_cloud_sugar", "mat_starsand",
    "pet_playground", "race_guardrail", "sleeping_starlight_kitten", "star_gate_portal",
    "star_moon_floor_rune", "starflower_cluster", "starlight_lap_board", "starlight_mushroom_cluster",
    "starlight_rainbow_bridge", "starlight_tree", "startrail_boost_lane",
    "startrail_start_finish_arch", "sugar_cloud_lantern_bridge",
}
for _, model in ipairs(phase2_models) do
    local resource_id = "model-phase2-" .. model:gsub("_", "-")
    editor_models[resource_id] = {
        model = model, prefabs = { "star_tide_phase2" },
        matches_local_glb = true, referenced_in_saved_scene = true,
    }
end

local scenery = {
    main = "星潮萌岛主岛总装/",
    east = "星潮萌岛东岛总装/",
    west = "星潮萌岛西岛总装/",
    south = "星潮萌岛南岛总装/",
    north = "星潮萌岛北岛总装/",
}

local whitebox = "星潮萌岛五岛白盒/"
local anchors = whitebox .. "world_anchors/"
local parkour = whitebox .. "parkour_art/"
local pavilion = parkour .. "听风猫猫阁楼"
local puzzle = whitebox .. "west_cat_bell"
local dock = whitebox .. "star_sea_fishing_dock"
local altar = whitebox .. "stargazing_altar"

local function placement(model, anchor, scene_path, source_node)
    return { model = model, anchor = anchor, source_node = source_node, scene_path = scene_path }
end

local function anchor_only(anchor, scene_path)
    return { anchor = anchor, scene_path = scene_path }
end

local function placeholder(anchor, scene_path, missing_asset)
    return { anchor = anchor, scene_path = scene_path, missing_asset = missing_asset }
end

-- Scene paths use the names in the saved project. Anchors can be separate from the model pivot.
local placements = {
    main = {
        plaza_cloud_gate = placement("cotton_cloud_gate", "cloud_gate", anchors .. "cloud_gate/棉花云牌坊"),
        plaza_smiling_star_cat_statue = placeholder(
            "star_cat_square", scenery.main .. "phase2_main_anchors/plaza_smiling_star_cat_statue", "独立微笑星猫精模"
        ),
        plaza_teleport_stele = placement("star_gate_portal", "gate_to_main", scenery.main .. "plaza_teleport_stele"),
        plaza_teleport_to_east = placement("star_gate_portal", "gate_to_east", scenery.main .. "plaza_teleport_to_east"),
        plaza_teleport_to_west = placement("star_gate_portal", "gate_to_west", scenery.main .. "plaza_teleport_to_west"),
        plaza_teleport_to_south = placement("star_gate_portal", "gate_to_south", scenery.main .. "plaza_teleport_to_south"),
        plaza_teleport_to_north = placement("star_gate_portal", "gate_to_north", scenery.main .. "plaza_teleport_to_north"),
        plaza_lantern_bridge = placement("sugar_cloud_lantern_bridge", "plaza_lantern_bridge", scenery.main .. "plaza_lantern_bridge"),
        plaza_lantern_workshop = placement("lantern_workshop", "craft_station", anchors .. "craft_station/百工炼灯坊"),
        plaza_craft_furnace = placement(
            "lantern_workshop", "craft_station", anchors .. "craft_station/百工炼灯坊/furnace_body", "furnace_body"
        ),
        plaza_claw_machine = placement("star_cat_claw", "claw_station", anchors .. "claw_station/星猫抓娃娃机"),
        plaza_wish_stage = placement("wish_lantern_stage", "wish_station", anchors .. "wish_station/祈愿天灯台"),
        plaza_wish_pillar = placement(
            "wish_lantern_stage", "wish_station", anchors .. "wish_station/祈愿天灯台/wish_star_pillar", "wish_star_pillar"
        ),
        plaza_zipline_landing = anchor_only(
            "plaza_zipline_landing", scenery.main .. "phase2_main_anchors/plaza_zipline_landing"
        ),
    },
    east = {
        east_teleport_stele = placement("star_gate_portal", "return_from_east", scenery.east .. "east_teleport_stele"),
        east_parkour_start = anchor_only("parkour_start", anchors .. "parkour_start"),
        east_rainbow_bridge = placement("starlight_rainbow_bridge", "east_rainbow_bridge", scenery.east .. "east_rainbow_bridge"),
        east_parkour_finish = anchor_only("parkour_finish", anchors .. "parkour_finish"),
        east_finish_windmill = placement("candy_windmill", "east_finish_windmill", scenery.east .. "east_finish_windmill"),
        east_parkour_time_board = {
            model = "starlight_lap_board",
            anchor = "east_parkour_time_board",
            scene_path = scenery.east .. "east_parkour_time_board",
            reuse_reason = "复用北岛计时屏外壳",
        },
        east_zipline_start = anchor_only("zip_start", anchors .. "zip_start"),
    },
    west = {
        west_teleport_stele = placement("star_gate_portal", "return_from_west", scenery.west .. "west_teleport_stele"),
        west_cat_pavilion = placement("wind_cat_pavilion", "west_pavilion_model", pavilion),
        west_moon_gate = placement("wind_cat_pavilion", "west_moon_gate", pavilion .. "/SecondFloorMoonGate", "SecondFloorMoonGate"),
        west_cat_bell_puzzle = placement("cat_bell_puzzle", "west_cat_bell_puzzle", puzzle),
        west_bell_stele = placement("cat_bell_puzzle", "west_bell_stele", puzzle .. "/OrderStele", "OrderStele"),
        west_light_gate = placement("cat_bell_puzzle", "west_light_gate", puzzle .. "/Gate", "Gate"),
        west_star_ball_1 = placement("cat_bell_puzzle", "west_star_ball_1", puzzle .. "/Garden/Ball_1", "Ball_1"),
        west_star_ball_2 = placement("cat_bell_puzzle", "west_star_ball_2", puzzle .. "/Garden/Ball_2", "Ball_2"),
        west_plate_1 = placement("cat_bell_puzzle", "west_plate_1", puzzle .. "/Garden/Plate_1", "Plate_1"),
        west_plate_2 = placement("cat_bell_puzzle", "west_plate_2", puzzle .. "/Garden/Plate_2", "Plate_2"),
        west_secret_bridge = placement("cat_bell_puzzle", "west_secret_bridge", puzzle .. "/Bridge", "Bridge"),
        west_treasure = placement("cat_bell_puzzle", "west_treasure", puzzle .. "/ChestIslet/Treasure", "Treasure"),
        west_mushroom_grove = placement("starlight_mushroom_cluster", "west_mushroom_grove", scenery.west .. "west_mushroom_grove_1"),
    },
    south = {
        south_teleport_stele = placement("star_gate_portal", "return_from_south", scenery.south .. "south_teleport_stele"),
        south_fishing_dock = placement("star_sea_fishing_dock", "south_fishing_dock", dock),
        south_aquarium = placement("star_sea_fishing_dock", "south_aquarium", dock .. "/aquarium_glass", "aquarium_glass"),
        south_pet_playground = placement("pet_playground", "pet_lawn", scenery.south .. "south_pet_playground"),
    },
    north = {
        north_teleport_stele = placement("star_gate_portal", "return_from_north", scenery.north .. "north_teleport_stele"),
        north_race_track = placement("five_island_whitebox", "north_race_track", whitebox .. "walk_geometry/walk_sky_ring", "walk_sky_ring"),
        north_race_start_finish = placement("startrail_start_finish_arch", "race_start", scenery.north .. "north_race_start_finish"),
        north_race_time_board = placement("starlight_lap_board", "north_race_time_board", scenery.north .. "north_race_time_board"),
        north_race_boost_lane = placement("startrail_boost_lane", "north_race_boost_lane", scenery.north .. "north_race_boost_lane"),
        north_race_guardrail = {
            model = "race_guardrail",
            anchor = "north_race_track",
            scene_path_prefix = scenery.north .. "north_guardrail_",
            source_node = "CandySideRail",
            reuse_reason = "从廊桥侧栏网格提取，按赛道内外沿排布",
        },
        north_car_cat_scooter = placeholder(
            "north_car_cat_scooter", scenery.north .. "phase2_north_anchors/north_car_cat_scooter", "灵巧星猫滑板车"
        ),
        north_car_cloud_kart = placeholder(
            "north_car_cloud_kart", scenery.north .. "phase2_north_anchors/north_car_cloud_kart", "均衡云朵卡丁车"
        ),
        north_car_candy_rocket = placeholder(
            "north_car_candy_rocket", scenery.north .. "phase2_north_anchors/north_car_candy_rocket", "极速糖果火箭车"
        ),
        north_ferris_wheel = placement("star_trail_ferris", "ferris_wheel", "星轨云端摩天轮"),
        north_stargazing_altar = placement("stargazing_altar", "altar", altar),
        north_armillary = placement("stargazing_altar", "north_armillary", altar .. "/Armillary", "Armillary"),
        north_star_cloud_whale = placement("star_cloud_whale", "sleeping_whale_stage", whitebox .. "star_cloud_whale"),
    },
    shared = {
        spot_01 = placement("star_moon_floor_rune", "spot_01", scenery.main .. "photo_spot_01_rune"),
        spot_02 = placement("star_moon_floor_rune", "spot_02", scenery.main .. "photo_spot_02_rune"),
        spot_03 = placement("star_moon_floor_rune", "west_photo_spot", scenery.west .. "photo_spot_03_rune"),
        spot_04 = placement("star_moon_floor_rune", "south_photo_spot", scenery.south .. "photo_spot_04_rune"),
        spot_05 = placement("star_moon_floor_rune", "ferris_board", scenery.north .. "photo_spot_05_rune"),
        spot_06 = placement("star_moon_floor_rune", "north_photo_spot", scenery.north .. "photo_spot_06_rune"),
    },
}

local parkour_models = {
    { kind = "bounce", model = "marshmallow_bounce_cloud" },
    { kind = "moving", model = "peach_mint_donut" },
    { kind = "ring", model = "starlight_boost_ring" },
    { kind = "wind", model = "caramel_swallow_lamp" },
}
for course_index = 1, 11 do
    local art = parkour_models[(course_index - 1) % #parkour_models + 1]
    local stage = string.format("parkour_%02d", course_index)
    local scene_path = parkour .. string.format("%s_%02d", art.kind, course_index)
    placements.east[string.format("east_parkour_stage_%02d", course_index)] = placement(art.model, stage, scene_path)
end
placements.east.east_parkour_stage_12 = placement(
    "five_island_whitebox", "parkour_12", whitebox .. "walk_geometry/walk_parkour_12", "walk_parkour_12"
)

for index = 1, 4 do
    local checkpoint = string.format("parkour_flag_%02d", index)
    placements.east["east_" .. checkpoint] = placement(
        "star_checkpoint_flag", checkpoint, parkour .. string.format("flag_%02d", index)
    )
    local fishing_anchor = string.format("south_fishing_%02d", index)
    -- The imported dock was placed facing the island, reversing its GLB's pad order.
    local pad = string.format("fishing_pad_%02d", 5 - index)
    placements.south[fishing_anchor] = placement("star_sea_fishing_dock", fishing_anchor, dock .. "/" .. pad, pad)
end

local bell_colors = { "pink", "blue", "celadon", "gold", "purple" }
local islands = { "main", "east", "west", "south", "north" }
for index, island in ipairs(islands) do
    local bell = "Bell_" .. index
    local slot = string.format("Slot_%02d", index)
    local altar_anchor = "north_altar_slot_" .. index
    placements.west["west_bell_" .. index] =
        placement("cat_bell_puzzle", "chime_" .. bell_colors[index], puzzle .. "/" .. bell, bell)
    placements.north[altar_anchor] = placement("stargazing_altar", altar_anchor, altar .. "/" .. slot, slot)
    local cat = string.format("sleeping_cat_%02d", index)
    placements[island][cat] = placement("sleeping_starlight_kitten", cat, scenery[island] .. island .. "_sleeping_star_cat")
end

-- Selectors are relative to the GLB in model_paths. An empty table selects its root.
-- Personal-library IDs and prefab resource IDs require separate editor evidence.
local expansion = {
    catalog = "art/models/star_candy_pack/manifest.json",
    editor_binding = "authoring_archived",
    scene_layout = "scenes/expansion_e2_layout.json",
    model_bindings = {
        startrack_coaster_station = { boarding = "PlatformBoarding", track_in = "StationTrackIn", track_out = "StationTrackOut" },
        startrack_coaster_train = {
            cars = { "Car_Lead", "Car_Middle", "Car_Tail" }, seats = { "Seat_Lead", "Seat_Middle", "Seat_Tail" },
            forward = "TrainForward", rail_contact = "TrainRailContact",
        },
        startrack_coaster_star_gate = { center = "StarGateCenter", track_in = "StarGateTrackIn", track_out = "StarGateTrackOut" },
        starlight_floor_piano = {
            -- Physical keys in increasing local X. The score uses two diatonic octaves.
            keys = {
                { node = "Key_E3", note = "C4" },  { node = "Key_F3", note = "D4" },
                { node = "Key_Fs3", note = "E4" }, { node = "Key_G3", note = "F4" },
                { node = "Key_Gs3", note = "G4" }, { node = "Key_A3", note = "A4" },
                { node = "Key_As3", note = "B4" }, { node = "Key_B3", note = "C5" },
                { node = "Key_C4", note = "D5" },  { node = "Key_Cs4", note = "E5" },
                { node = "Key_D4", note = "F5" },  { node = "Key_Ds4", note = "G5" },
                { node = "Key_E4", note = "A5" },  { node = "Key_F4", note = "B5" },
            },
        },
        cloud_bumper_car = { driver_seat = "BumperDriverSeat" },
        candy_bumper_arena_fence = { center = "ArenaCenter", entrance = "ArenaEntry" },
        starlight_farm_plot = { plant = "PlantCenter" },
        glowing_starberry_cluster = {}, cloud_star_pumpkin = {}, smiling_golden_sunflower = {},
        pet_starlight_nest = { cushion = "NestCushion" },
        cat_dessert_house = { entrance = "DessertEntrance", hinge = "DessertDoorHinge", interior = "DessertInterior" },
        star_dream_hot_air_balloon = { center = "BalloonCenter", passenger = "BasketPassenger" },
        star_sea_cave_arch = { threshold = "CaveThreshold" },
        star_crystal_cluster = {},
        cave_bounce_mushroom = { top = "MushroomBounceTop" },
        star_cat_plaza_fountain = { center = "FountainCenter", star = "FountainCatStar" },
        street_lamp_garland = { left = "GarlandPostLeft", right = "GarlandPostRight" },
        star_cloud_milk_tea_stand = { counter = "MilkTeaCounter" },
        star_sugar_art_stand = { counter = "SugarCounter" },
        lucky_star_capsule_machine = { crank = "CapsuleCrank" },
        thousand_wish_glow_tree = { approach = "WishTreeApproach" },
        npc_lamp_chef_cat = {
            head = "npc_lamp_chef_cat_Head",
            left_arm = "npc_lamp_chef_cat_Arm_L", right_arm = "npc_lamp_chef_cat_Arm_R",
        },
        npc_farm_cloud_rabbit = {
            head = "npc_farm_cloud_rabbit_Head",
            left_arm = "npc_farm_cloud_rabbit_Arm_L", right_arm = "npc_farm_cloud_rabbit_Arm_R",
            hat = "RabbitStrawHat", basket = "RabbitHarvestBasket",
        },
        npc_harbor_seal_captain = {
            head = "npc_harbor_seal_captain_Head",
            left_arm = "npc_harbor_seal_captain_Arm_L", right_arm = "npc_harbor_seal_captain_Arm_R",
            hat = "SailorCap",
        },
        npc_amusement_fox_director = {
            head = "npc_amusement_fox_director_Head",
            left_arm = "npc_amusement_fox_director_Arm_L", right_arm = "npc_amusement_fox_director_Arm_R",
            hat = "FoxStarTopHat",
        },
        npc_stargazing_owl_priest = {
            head = "npc_stargazing_owl_priest_Head",
            left_arm = "npc_stargazing_owl_priest_Arm_L", right_arm = "npc_stargazing_owl_priest_Arm_R",
        },
    },
    reuse = {
        portal = "star_gate_portal", photo_marker = "star_moon_floor_rune", tree = "starlight_tree",
        flowers = "starflower_cluster", distant_cloud = "marshmallow_cloud_cluster",
        lamp = "cat_moon_streetlamp", bench = "caramel_loveseat", mushrooms = "starlight_mushroom_cluster",
    },
    pending_visuals = {
        headwear_cat_ears = { kind = "headwear" }, headwear_star_crown = { kind = "headwear" },
        headwear_cloud_hat = { kind = "headwear" },
        trail_kite_prism = { kind = "trail" }, trail_kart_prism = { kind = "trail" },
        skin_kite_rainbow = { kind = "mount_skin", base_model = "mount_star_kite" },
        diamond_sleeping_star_cat = { kind = "material_variant", base_model = "sleeping_starlight_kitten" },
    },
}

-- Project WAVs are the packaged fallback for optional editor AudioClip bindings.
-- A WAV named after its slot takes precedence over the existing file name.
local skill_audio_paths = {
    sfx_skill_dash_cast = "art/audio/magic_skills/01_magic_dash.wav",
    sfx_skill_cloud_spawn = "art/audio/magic_skills/02_cloud_summon.wav",
    sfx_skill_magnet_wave = "art/audio/magic_skills/03_magic_wave.wav",
    sfx_skill_bubble_cast = "art/audio/magic_skills/04_bubble_cast.wav",
    sfx_skill_dash_air = "art/audio/magic_skills/05_air_double_dash.wav",
    sfx_skill_cloud_bounce = "art/audio/magic_skills/06_spring_pad_bounce.wav",
    sfx_skill_magnet_collect = "art/audio/magic_skills/07_item_pickup.wav",
    sfx_skill_radar_ping = "art/audio/magic_skills/08_treasure_radar.wav",
    sfx_skill_bubble_pop = "art/audio/magic_skills/09_big_bubble_pop.wav",
    sfx_skill_levelup = "art/audio/11_skill_upgrade.wav",
    sfx_skill_cooldown_deny = "art/audio/12_button_cooldown.wav",
    stardust_pickup = "art/audio/02_stardust_pickup.wav",
    cloud_jump_boost = "art/audio/05_cloud_jump_boost.wav",
    claw_prize_cat = "art/audio/04_claw_prize_cat.wav",
    lantern_perfect = "art/audio/03_lantern_perfect.wav",
}

return {
    model_paths = model_paths,
    skill_audio_paths = skill_audio_paths,
    expansion = expansion,
    terrain_kit = {
        catalog = "art/models/terrain_kit/manifest.json",
        scene_layout = "scenes/terrain_kit_layout.json",
        prefab = "cute_islands_terrain_kit",
        resource_id = "model-terrain-kit-scene",
    },
    placements = placements,
    scene_layout = "scenes/phase2_layout.json",
    decorative_reuse = {
        curio_craft_lantern = { model = "lnt_star_palace", reason = "百工珍藏灯缺独立精模，复用星宫天灯外壳" },
    },
    noncolliding_models = {
        marshmallow_cloud_cluster = true,
        star_cloud_whale = true,
        star_moon_cream_plaza = true,
        fairytale_pebble_tiles = true,
        candy_cliff_cloud_edging = true,
        star_flowerbed_fence = true,
        starlight_shrub_cluster = true,
        star_sea_waterfall_pool = true,
        galaxy_marshmallow_cloud_bed = true,
    },
    noncolliding_nodes = { north_armillary = true },
    action_assets = {
        avatar_actions = { personal_asset_id = "12808330747138", clip_count = 6 },
    },
    editor = {
        cli_version = "2.0.1",
        project_name = "星潮萌岛奇幻浮空大世界",
        world_id = "12815278255874",
        workspace_id = "workspace_zzqe8o7t",
        models = editor_models,
    },
    blend_sources = {
        "art/models/parkour/candy/candy_parkour.blend",
        "art/models/parkour/star_tide_parkour.blend",
        "art/models/pet_playground/pet_playground.blend",
        "art/models/sleeping_starlight_kitten.blend",
        "art/models/star_sea_catches/star_sea_catches.blend",
        "art/models/star_sea_fishing_dock.blend",
        "art/models/starlight_asset_pack/starlight_assets.blend",
        "art/models/starlight_mushroom_cluster.blend",
        "art/models/starlight_pets/star_tide_pets.blend",
        "art/models/starlight_props/star_tide_props.blend",
        "art/models/starlight_scenery/starlight_scenery.blend",
        "art/models/star_candy_pack/star_candy_assets.blend",
        "art/models/interconnect/storybook_wood_wayfinder.blend",
        "art/models/interconnect/starwind_lift_plinth.blend",
    },
    prefab_archives = {
        "scenes/pre_parkour_backup.wprefab",
        "scenes/star_trail_ferris.wprefab",
        "scenes/stargazing_altar.wprefab",
        "scenes/phase2_islands/main.wprefab",
        "scenes/phase2_islands/east.wprefab",
        "scenes/phase2_islands/west.wprefab",
        "scenes/phase2_islands/south.wprefab",
        "scenes/phase2_islands/north.wprefab",
    },
    model_bundle = "art/models/starlight_props/starlight_props.zip",
    candy_model_bundle = "art/models/star_candy_pack/star_candy_pack.zip",
}
