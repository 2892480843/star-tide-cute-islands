local Market = { tea_seconds = 60, sugar_seconds = 8, npc_radius = 3 }

-- Positions let the host limit queries to the part of the streamed world the player has reached.
Market.sites = {
    { id="E4MilkTea", root="plaza_milk_tea", model="star_cloud_milk_tea_stand", anchor="counter",
        position={15,0,3.13}, text="免费领奶茶", color="mint" },
    { id="E4SugarArt", root="plaza_sugar_art", model="star_sugar_art_stand", anchor="counter",
        position={25,0,2.84}, text="来一份糖画", color="peach" },
    { id="E4Capsule", root="plaza_capsule_machine", model="lucky_star_capsule_machine", anchor="crank",
        position={32,1.098,4.561}, text="扭蛋 · 5 星光币", color="gold" },
    { id="E4WishLeaves", root="plaza_thousand_wish_tree", model="thousand_wish_glow_tree", anchor="approach",
        position={26,0,36.15}, text="摇落星叶", color="peach" },
    { id="E4Spot08", root="spot_08", position={26,0,32}, text="Spot 08 · 拍照", color="gold" },
    { id="E4Talk", root="plaza_lamp_chef", model="npc_lamp_chef_cat", position={-17,0,15},
        name="灯厨猫", tip="带上棉花糖云晶和琉璃星片来炼灯。", head_clearance=.99 },
    { id="E4Talk", root="farm_cloud_rabbit", model="npc_farm_cloud_rabbit", position={-142.1,-4,129},
        name="农场云兔", tip="播种后记得浇水，45 秒后就能摘星果。", head_clearance=.84 },
    { id="E4Talk", root="south_harbor_captain", model="npc_harbor_seal_captain", position={-9,-11.94,194},
        name="海豹船长", tip="码头可以钓鱼，沿岸往东就是水晶洞。", head_clearance=.82 },
    { id="E4Talk", root="carnival_fox_director", model="npc_amusement_fox_director", position={140.4,24,-126.8},
        name="狐狸园长", tip="去踩踩星光钢琴，脚下每格都有一个音。", head_clearance=.99 },
    { id="E4Talk", root="north_stargazing_owl", model="npc_stargazing_owl_priest", position={14,32,-144},
        name="观星猫头鹰祭司", tip="点亮观星祭坛的印记，就能唤出星空表演。", head_clearance=.86 },
}

-- Traces for the pulled-sugar animal silhouettes, in a 32-by-32 square.
Market.sugar_animals = {
    { name="星猫", outline={16,8, 8,9, 4,14, 4,28, 11,23, 21,23, 28,28, 28,14, 24,9, 16,8} },
    { name="云兔", outline={16,8, 9,9, 5,13, 5,17, 9,22, 8,29, 10,31, 13,30, 14,23,
        18,23, 19,30, 22,31, 24,29, 23,22, 27,17, 27,13, 23,9, 16,8} },
    { name="铃狐", outline={16,8, 4,14, 4,27, 13,21, 19,21, 28,27, 28,14, 16,8} },
    { name="海豹", outline={16,8, 10,8, 6,11, 4,15, 4,21, 8,25, 12,27, 20,27, 24,25,
        28,21, 28,15, 26,11, 22,8, 16,8} },
    { name="猫头鹰", outline={16,8, 9,9, 5,14, 5,22, 7,26, 11,23, 16,24, 21,23,
        25,26, 27,22, 27,14, 23,9, 16,8} },
}

return Market
