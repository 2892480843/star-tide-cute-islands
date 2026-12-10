"""Place expansion models and named gameplay anchors in the original world's coordinates."""

import argparse
from collections import Counter
import json
from math import atan2, cos, degrees, hypot, pi, sin
from pathlib import Path
from random import Random


ROOT = Path(__file__).resolve().parents[1]
CENTERS = {
    "main": [0, 0, 0], "east": [140, 10, 0], "west": [-140, 5, 0],
    "south": [0, -12, 145], "north": [0, 32, -155],
    "carnival": [135, 24, -135], "pet_farm": [-135, -4, 135],
}
RADII = {"main": (65, 60), "east": (54, 39), "west": (51, 38), "south": (41, 50),
         "north": (49, 46), "carnival": (43, 41), "pet_farm": (45, 41)}

# Old routes and the main circulation lanes of the new attractions.
LANES = {
    "main": [((0, -43), (0, 39), 6), ((-30, -12), (28, -12), 3.4), ((12, 13), (31, 23), 4.5)],
    "east": [((-34, -15), (-29, 7), 4.2), ((-26, 6), (33, 12), 5)],
    "west": [((29, -16), (29, 1), 4.5), ((-23, -14), (-23, 30), 10), ((-22, 5), (26, 5), 4.5)],
    "south": [((0, -29), (-9, 56), 6.5), ((22, 30), (37, 59), 6)],
    "north": [((0, -32), (16, 8), 6), ((-32, -20), (-18, -20), 5)],
    "carnival": [((-11, 0), (26, 0), 5), ((0, -9), (0, 26), 4.8), ((15, -27), (15, -11), 5)],
    "pet_farm": [((-11, 0), (28, 0), 4.3), ((0, -25), (0, 26), 5.4)],
}


def distance_to_segment(p, a, b):
    dx, dz = b[0] - a[0], b[1] - a[1]
    t = max(0, min(1, ((p[0] - a[0])*dx + (p[1] - a[1])*dz) / (dx*dx + dz*dz)))
    return hypot(p[0] - a[0] - t*dx, p[1] - a[1] - t*dz)


def split_assemblies(layout):
    origins = {name: point for name, point in CENTERS.items() if name != "main"}
    origins.update({"main_market": [29, 0, 17], "main_dock": [43, 0, -14],
                    "main_garden_west": [-36, 0, 27], "main_garden_east": [34, 0, 31]})
    sections = {key: {"origin": origin, "placements": [], "anchors": []} for key, origin in origins.items()}
    for kind in ("placements", "anchors"):
        for entry in layout[kind]:
            group = entry["island"]
            if group == "main":
                name = entry["name"]
                if entry.get("dressing"):
                    group = "main_garden_west" if entry["position"][0] < 0 else "main_garden_east"
                elif "balloon" in name:
                    group = "main_dock"
                else:
                    group = "main_market"
            sections[group][kind].append(entry["name"])
    return sections


def build(waypoints, density):
    layout = {"origins": CENTERS, "placements": [], "anchors": [], "coaster_waypoints": waypoints}
    plan = layout["placements"]
    reservations = {group: [] for group in CENTERS}
    old_layout = json.loads((ROOT / "scenes/phase1_layout.json").read_text())
    old_scenery = json.loads((ROOT / "scenes/phase2_layout.json").read_text())
    old_names = {entry["name"] for entry in old_scenery["placements"]}
    for point in old_layout["anchors"].values():
        x, y, z = point["editor_position_m"]
        island = point["island"]
        if island in reservations and abs(y - CENTERS[island][1]) < 3.5:
            reservations[island].append((x, z, 2.4))
    for point in old_scenery["placements"]:
        x, y, z = point["position"]
        island = point["island"]
        if abs(y - CENTERS[island][1]) < 3.5:
            reservations[island].append((x, z, 3.2))

    def place(island, asset, name, local, *, yaw=0, scale=1, collision=False, reserve=0, dressing=False):
        world = [round(a+b, 4) for a, b in zip(CENTERS[island], local)]
        plan.append({"island": island, "asset": asset, "name": name, "position": world,
                     "yaw": round(yaw, 3), "scale": scale, "collision": collision, "dressing": dressing})
        if reserve:
            reservations[island].append((world[0], world[2], reserve))

    def anchor(island, name, local):
        layout["anchors"].append({"island": island, "name": name,
                                  "position": [round(a+b, 4) for a, b in zip(CENTERS[island], local)]})

    place("carnival", "carnival_ground", "carnival_terrain", [0, 0, 0], collision=["walk_carnival"])
    place("pet_farm", "farm_ground", "pet_farm_terrain", [0, 0, 0], collision=["walk_pet_farm"])
    place("south", "south_cavern", "star_sea_cavern", [0, 0, 0], collision=["walk_cave_descent", "walk_cave_floor"])
    for island, deck, direction in [("main", [44, 3.2, -14], 90), ("north", [-21, 3.2, -20], 90)]:
        place(island, island + "_balloon_platform", island + "_balloon_platform", [0, 0, 0],
              collision=["walk_boarding_ramp", "walk_boarding_deck"])
        place(island, "star_moon_floor_rune", island + "_balloon_platform_rune", [deck[0], deck[1]+.02, deck[2]], yaw=direction)
        anchor(island, island + "_balloon_boarding", deck)
        reservations[island].append((deck[0]+CENTERS[island][0], deck[2]+CENTERS[island][2], 5.6))

    for island, name, pos in [
        ("main", "gate_to_carnival", [24, 0, -12]), ("main", "gate_to_pet_farm", [-24, 0, -12]),
        ("carnival", "return_from_carnival", [-8, 0, 0]), ("pet_farm", "return_from_pet_farm", [8, 0, 0]),
    ]:
        place(island, "star_gate_portal", name + "_stele", pos, scale=.84, reserve=3.4)
        anchor(island, name, pos)
    anchor("carnival", "arrival_carnival", [0, 0, 0])
    anchor("pet_farm", "arrival_pet_farm", [0, 0, 0])

    place("carnival", "startrack_coaster_station", "carnival_coaster_station", [15, 0, -20], reserve=8)
    place("carnival", "startrack_coaster_train", "carnival_coaster_train", [15, .88, -20], yaw=180)
    place("carnival", "startrack_coaster_star_gate", "carnival_coaster_gate", [-28, 4.2, 8], yaw=5, scale=.78)
    place("carnival", "starlight_floor_piano", "carnival_floor_piano", [-17, 0, 11], scale=[1, .72, 1], reserve=7)
    place("carnival", "candy_bumper_arena_fence", "carnival_bumper_arena", [17, 0, 14], scale=[1.57, 1, 1.57], yaw=180, reserve=10)
    for i, (x, z) in enumerate([(13.4, 10), (20.6, 10), (13.4, 18), (20.6, 18)], 1):
        place("carnival", "cloud_bumper_car", f"carnival_bumper_car_{i:02}", [x, .020, z], yaw=180 if z > 14 else 0)
    place("carnival", "npc_amusement_fox_director", "carnival_fox_director", [5.4, 0, 8.2], yaw=180, scale=.76, reserve=2)
    for i, point in enumerate(waypoints, 1):
        anchor("carnival", f"coaster_waypoint_{i:02}", point)

    for i, (x, z) in enumerate([(x, z) for z in (-4.6, 2.2) for x in (-24, -18, -12)], 1):
        place("pet_farm", "starlight_farm_plot", f"farm_plot_{i:02}", [x, .018, z], reserve=2.25)
    for i, (x, z) in enumerate([(15, 10), (21, 10), (15, 17), (21, 17)], 1):
        place("pet_farm", "pet_starlight_nest", f"farm_nest_{i:02}", [x, .018, z], yaw=180, reserve=2)
    place("pet_farm", "cat_dessert_house", "farm_dessert_house", [0, .02, 21], yaw=180, reserve=7.5)
    place("pet_farm", "npc_farm_cloud_rabbit", "farm_cloud_rabbit", [-7.1, 0, -6], yaw=135, scale=.76, reserve=2)
    for i, asset in enumerate(["glowing_starberry_cluster", "cloud_star_pumpkin", "smiling_golden_sunflower"]):
        place("pet_farm", asset, "farm_crop_display_" + str(i+1), [-25 + 4*i, 0, 9.3], scale=.91, reserve=1.1)

    place("south", "star_sea_cave_arch", "cave_hidden_arch", [34, -4.35, 45], yaw=180, scale=.82)
    for i, point in enumerate([(33, -4.35, 49), (37, -4.35, 53), (38, -4.35, 57)], 1):
        place("south", "cave_bounce_mushroom", f"cave_mushroom_{i:02}", point, yaw=i*65, reserve=1.6)
    for i, point in enumerate([(30, -4.35, 53), (33, -4.35, 59), (41, -4.35, 57),
                               (43, -4.35, 52), (40, -4.35, 46), (29.5, -4.35, 49)], 1):
        place("south", "star_crystal_cluster", f"cave_crystal_{i:02}", point, yaw=i*62, scale=.8+.13*(i%3))
    place("south", "sleeping_starlight_kitten", "cave_diamond_sleeping_star_cat", [38.5,-4.35,60], yaw=185, scale=.65)
    place("south", "star_moon_floor_rune", "cave_photo_rune", [39, -4.33, 50.5], scale=.90)
    anchor("south", "spot_07", [39, -4.35, 50.5])
    anchor("south", "cave_entry", [33,-4.35,44])
    anchor("south", "cave_diamond_cat_reward", [38.5,-4.35,60])
    place("south", "npc_harbor_seal_captain", "south_harbor_captain", [-9,-11.94+12,194-145], yaw=170, scale=.74, reserve=1.5)

    for asset, name, pos, yaw in [
        ("star_cloud_milk_tea_stand", "plaza_milk_tea", [15, 0, 5], 180),
        ("star_sugar_art_stand", "plaza_sugar_art", [25, 0, 4.2], 180),
        ("lucky_star_capsule_machine", "plaza_capsule_machine", [32, 0, 5.5], 180),
        ("thousand_wish_glow_tree", "plaza_thousand_wish_tree", [26, 0, 38], 180),
        ("star_cat_plaza_fountain", "plaza_star_cat_fountain", [10, 0, 27], 180),
        ("npc_lamp_chef_cat", "plaza_lamp_chef", [-17, 0, 15], 120),
    ]:
        place("main", asset, name, pos, yaw=yaw, scale=.77 if asset.startswith("npc_") else 1, reserve=4.3)
    place("main", "star_moon_floor_rune", "plaza_wish_tree_photo_rune", [26, .02, 32], reserve=2.4)
    anchor("main", "spot_08", [26, 0, 32])
    place("north", "npc_stargazing_owl_priest", "north_stargazing_owl", [14, 0, 11], yaw=165, scale=.78, reserve=1.9)

    place("main", "star_dream_hot_air_balloon", "star_dream_balloon_01", [37, 21, -31], yaw=15)
    place("north", "star_dream_hot_air_balloon", "star_dream_balloon_02", [24, 25, 5], yaw=165)
    for i, (island, point) in enumerate([
        ("main", [44, 9, -14]), ("carnival", [0, 34, -7]), ("east", [4, 48, 6]),
        ("south", [-6, 56, 11]), ("pet_farm", [-1, 53, 7]), ("west", [-6, 44, 5]),
        ("north", [-21, 8.5, -20]),
    ], 1):
        anchor(island, f"balloon_waypoint_{i:02}", point)

    random = Random(1207)
    for island, (cx, _, cz) in CENTERS.items():
        rx, rz = RADII[island]
        placed = Counter()

        def scatter(asset, count, radius, inner, outer, min_scale, max_scale):
            target = round(count*density)
            for _ in range(60*target):
                if placed[asset] >= target:
                    break
                theta = random.uniform(0, 2*pi)
                distance = random.uniform(inner*inner, outer*outer)**.5
                x, z = rx*distance*cos(theta), rz*distance*sin(theta)
                if any(distance_to_segment((x, z), a, b) < lane + radius for a, b, lane in LANES[island]):
                    continue
                if any(hypot(cx+x-u, cz+z-v) < radius+clear for u, v, clear in reservations[island]):
                    continue
                placed[asset] += 1
                place(island, asset, f"{island}_{asset}_{placed[asset]:02}", [x, 0, z],
                      yaw=random.uniform(-180,180), scale=round(random.uniform(min_scale,max_scale), 3),
                      reserve=radius, dressing=True)

        scatter("starlight_tree", 17, 1.7, .54, .86, .72, 1.18)
        scatter("street_lamp_garland", 5, 3.2, .34, .79, .71, .92)
        scatter("cat_moon_streetlamp", 12, .8, .29, .84, .80, 1.03)
        scatter("caramel_loveseat", 7, 1.15, .41, .83, .85, 1.09)
        scatter("cave_bounce_mushroom", 12, 1.16, .69, .87, .33, .68)
        scatter("starflower_cluster", 54, .65, .38, .89, .68, 1.21)
        for index in range(round(13*density)):
            angle = (index + random.uniform(-.23, .23)) * (2*pi/max(1,round(13*density)))
            dist = random.uniform(1.10,1.55)
            xx, zz = dist*rx*cos(angle), dist*rz*sin(angle)
            name = f"{island}_distant_cloud_{index+1:02}"
            if name in old_names:
                name = "expansion_" + name
            place(island,"marshmallow_cloud_cluster", name,
                  [xx, random.uniform(-8,12) if island != "south" else random.uniform(1,12), zz],
                  yaw=degrees(atan2(xx,zz)), scale=round(random.uniform(.55,1.22),3), dressing=True)

    names = [entry["name"] for entry in plan+layout["anchors"]]
    assert len(names) == len(set(names)), "Expansion node names must be unique"
    layout["assemblies"] = split_assemblies(layout)
    return layout


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--waypoints", type=Path, required=True)
    parser.add_argument("--out", type=Path, required=True)
    parser.add_argument("--density", type=float, default=.76)
    args = parser.parse_args()
    if not .3 <= args.density <= 1.5:
        parser.error("--density must be between .3 and 1.5")
    layout = build(json.loads(args.waypoints.read_text()), args.density)
    args.out.write_text(json.dumps(layout, ensure_ascii=False, indent=2)+"\n", encoding="utf-8")
    for island in CENTERS:
        group = [entry for entry in layout["placements"] if entry["island"] == island]
        print(island, len(group), "models", sum(entry["dressing"] for entry in group), "dressing")


if __name__ == "__main__":
    main()
