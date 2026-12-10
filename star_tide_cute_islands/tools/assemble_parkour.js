// Loaded by the Scene SDK with a preceding const setup containing the archived resources.
const fields = ["handle", "parent", "name", "componentTypes"];
const query = async (filter, limit = 180) => {
  const items = [];
  let cursor;
  do {
    const answer = await scene.nodes.query(filter, {limit, fields, ...(cursor ? {cursor} : {})});
    items.push(...answer.items);
    cursor = answer.nextCursor;
    if (answer.truncated && !cursor) throw new Error("Node query was truncated");
  } while (cursor);
  return items;
};
const unique = (items, name) => {
  const found = items.filter(item => item.name === name);
  if (found.length !== 1) throw new Error("Expected exactly one node named " + name);
  return found[0].handle;
};
const children = async parent => (await query({subtree: parent})).filter(item => item.parent === parent);
const quat = yaw => ({x:0, y:Math.sin(yaw / 2), z:0, w:Math.cos(yaw / 2)});
const pose = (node, position, yaw = 0, scale) => scene.transforms.set({
  nodes:[node], space:"world", scope:"subtree",
  value:{position, rotation:quat(yaw), ...(scale ? {scale} : {})},
});
const v = (x, y, z) => ({x,y,z});
const from = (p, x, y, z) => v(p.x+x, p.y+y, p.z+z);
const diff = (a, b) => {
  const d = Math.hypot(b.x-a.x, b.z-a.z);
  return v((b.x-a.x)/d, 0, (b.z-a.z)/d);
};
function id(index) {
  return String(index + 1).padStart(2,"0");
}
async function mount(resource, parent, name, p, yaw, scale) {
  const h = await scene.assets.instantiateModel({
    resource:setup.resources[resource], parent, name, enableCollision:false,
  });
  await pose(h.root, p, yaw, scale);
  return h.root;
}
async function solids(parent, names) {
  const items = await query({subtree:parent});
  const targets = names.map(name => {
    const h = unique(items,name);
    if (!items.find(item => item.handle === h).componentTypes.includes("physicsColliderData")) {
      throw new Error("Missing physics component for " + name);
    }
    return h;
  });
  await scene.components.set({nodes:targets, type:"physicsColliderData",
    values:{enableCollision:true,enableRigidBody:false}});
  return targets;
}

const roots = await query({depth:0},20);
if (roots.length !== 1) throw new Error("Expected one current five-island content root");
const root = roots[0].handle;
const direct = await children(root);
const anchors = unique(direct,"world_anchors");
const scenery = unique(direct,"island_scenery");
const walk = unique(direct,"walk_geometry");
const markers = await children(anchors);
const walkNodes = await children(walk);
const sceneryNodes = await children(scenery);
const oldScenery = ["east_landmarks","west_landmarks"].map(name => unique(sceneryNodes,name));
const stages = setup.stages;
const replaced = stages.filter(s => s.kind === "bounce" || s.kind === "moving");
const oldLandings = replaced.map(s => unique(walkNodes,"walk_"+s.id));
const markerHandles = stages.map(s => unique(markers,s.id));
const existing = await scene.transforms.get({nodes:markerHandles,space:"world"});
existing.forEach(row => {
  const p = stages[markerHandles.indexOf(row.node)].point;
  if (Math.hypot(p.x-row.transform.position.x,p.y-row.transform.position.y,p.z-row.transform.position.z)>.03) {
    throw new Error("Current course does not match the approved layout");
  }
});

const art = await scene.nodes.create({name:"parkour_art",parent:root});
const structural = await mount("parkour-scenery", art, "east_west_scenery", v(0,0,0), Math.PI);
const landings = await solids(structural, replaced.map(s => "land_"+s.id));
const placements = [];
for (let i=0; i<stages.length; i++) {
  const {kind,point:p} = stages[i];
  const next = stages[Math.min(i+1,stages.length-1)].point;
  const direction = i === stages.length-1 ? diff(stages[i-1].point,p) : diff(p,next);
  const yaw = Math.atan2(direction.x,direction.z);
  const name = kind+"_"+id(i);
  let model;
  if (kind === "bounce") {
    model = await mount("parkour-cloud",art,name,from(p,0,-1.175,0),yaw,v(1.12,1,1.14));
  } else if (kind === "moving") {
    model = await mount("parkour-donut",art,name,from(p,0,-1.10,0),0,v(1.10,1,1.10));
  } else if (kind === "ring") {
    model = await mount("parkour-boost",art,name,from(p,direction.x*3.35,4.15,direction.z*3.35),yaw);
  } else if (kind === "wind") {
    model = await mount("parkour-lamp",art,name,from(p,-direction.z*2.22,0,direction.x*2.22),yaw,v(.79,.79,.79));
    await solids(model,["CaramelTower_Mesh"]);
  }
  if (model) placements.push({name,node:model});
  if ((i+1)%3 === 0) {
    const flag = await mount("parkour-flag",art,"flag_"+id((i+1)/3-1),
      from(p,-direction.z*1.92,.02,direction.x*1.92),yaw+Math.PI,v(.74,.74,.74));
    placements.push({name:"flag_"+id((i+1)/3-1),node:flag});
  }
}

const west = setup.west;
const pavilion = await mount("wind-cat-pavilion",art,"听风猫猫阁楼",from(west,0,0,-1.5),Math.PI);
const building = await solids(pavilion,[
  "GroundFloor_Mesh","UpperDeck_Mesh","Staircase_Mesh","BalconyRails_Mesh","SecondFloorMoonGate_Mesh",
]);
const photo = unique(markers,"spot_03");
await pose(photo,from(west,0,3.90,-3.34),Math.PI);
for (const [name,offset] of [["cat_photo_left",-.85],["cat_photo_right",.85]]) {
  const seat = await scene.nodes.create({name,parent:art});
  await pose(seat,from(west,offset,3.90,-3.34),Math.PI);
}
await scene.scripts.bind({nodes:[root], script:setup.script});
await scene.nodes.remove({nodes:[...oldScenery,...oldLandings]});
return {root, art, placements, floorColliders:landings.length, pavilion, pavilionColliders:building.length};
