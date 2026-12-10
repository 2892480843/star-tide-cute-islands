// Read the imported G2 group and the physical surfaces at its elevated connections.
const U = CS.UnityEngine;
const root = U.GameObject.Find("星潮萌岛 · G2 七岛拼花与步道");
if (!root) throw new Error("The G2 scene group is unavailable");

function childrenOf(type) {
    const array = root.GetComponentsInChildren(puer.$typeof(type), true);
    return Array.from({ length: array.Length }, (_, i) => array.GetValue(i));
}

const liveColliders = childrenOf(U.Collider).filter(collider => collider.enabled &&
    collider.gameObject.activeInHierarchy).map(collider => collider.gameObject.name);
const renderers = childrenOf(U.MeshRenderer).map(component => ({
    name: component.gameObject.name,
    visible: component.enabled && component.gameObject.activeInHierarchy,
}));
const rounded = value => Number(value.toFixed(4));
function surfaces(x, y, z) {
    const ray = U.Physics.RaycastAll(new U.Vector3(x,y+1.6,z), U.Vector3.down, 4.5,
        -1, U.QueryTriggerInteraction.Ignore);
    return Array.from({ length: ray.Length }, (_, index) => {
        const hit = ray.GetValue(index);
        return { name: hit.collider.gameObject.name, y: rounded(hit.point.y) };
    }).sort((a,b) => b.y-a.y);
}

const atlases = [
    {name:"main_gate", x:0,y:0,z:-32.5},
    {name:"farm_steps", x:-135,y:-4,z:149.5},
    {name:"carnival_arena", x:152,y:24,z:-129.2},
    {name:"carnival_coaster", x:147.8,y:24,z:-154.6},
    {name:"east_parkour_start", x:110,y:10,z:5.4},
    {name:"east_parkour_finish", x:176.3,y:37,z:-14.1},
    {name:"west_puzzle", x:-163,y:5,z:25},
    {name:"south_dock_approach", x:-9,y:-12,z:193.2},
    {name:"south_dock_overlap", x:-9,y:-12,z:195},
    {name:"south_dock_center", x:-9,y:-12,z:197.2},
    {name:"south_aquarium", x:-3.95,y:-12,z:195.27},
    {name:"north_altar_approach", x:19,y:32,z:-136.6},
    {name:"north_race_garage", x:11.6,y:32,z:-170},
];
return {
    liveColliders, renderers,
    holdouts: ["piano_plaza","bumper_arena_paving","welcome_paving","farm_welcome_paving",
        "farm_dessert_paving","farm_burrow_paving","farm_garden_paving"]
        .filter(name => U.GameObject.Find(name)),
    terrain: Object.fromEntries(atlases.map(sample=>[sample.name, surfaces(sample.x,sample.y,sample.z)])),
};
