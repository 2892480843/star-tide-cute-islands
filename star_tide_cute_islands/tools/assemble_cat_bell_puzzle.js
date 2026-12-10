// Scene SDK entry. Prepend setup with puzzle and westScenery fixed resource URIs.
const fields = ["handle", "parent", "name", "componentTypes"];
const nodes = async (filter) => {
  const page = await scene.nodes.query(filter, { fields, limit: 180 });
  if (page.truncated) throw new Error("The puzzle node query exceeded its expected size");
  return page.items;
};
const unique = (items, name) => {
  const matches = items.filter((item) => item.name === name);
  if (matches.length !== 1) throw new Error("Expected one node named " + name);
  return matches[0];
};
const point = (x, y, z) => ({ x, y, z });
const position = (node, p, yaw = 0) => scene.transforms.set({
  nodes: [node],
  space: "world",
  scope: "subtree",
  value: { position: p, rotation: { x: 0, y: Math.sin(yaw / 2), z: 0, w: Math.cos(yaw / 2) } },
});
const mount = async (resource, parent, name, p) => {
  const { root } = await scene.assets.instantiateModel({ resource, parent, name, enableCollision: false });
  await position(root, p, Math.PI);
  return root;
};

const roots = await nodes({ depth: 0 });
if (roots.length !== 1) throw new Error("Select the five-island world prefab");
const root = roots[0].handle;
const anchors = unique(await nodes({ name: { equals: "world_anchors" } }), "world_anchors");
if (anchors.parent !== root) throw new Error("Unexpected anchor parent");
const west = unique(await nodes({ name: { equals: "west_landmarks" } }), "west_landmarks");
const scenery = unique(await nodes({ name: { equals: "east_west_scenery" } }), "east_west_scenery");
if (west.parent !== scenery.handle) throw new Error("The west island scenery was already changed");
if ((await nodes({ name: { equals: "west_cat_bell" } })).length > 0) {
  throw new Error("The west puzzle is already attached");
}

const puzzle = await mount(setup.puzzle, root, "west_cat_bell", point(-145, 5, -7));
const parts = await nodes({ subtree: puzzle });
const walk = unique(parts, "TerraceWalk_Mesh");
await scene.components.set({
  nodes: [walk.handle], type: "physicsColliderData",
  values: { enableCollision: true, enableRigidBody: false },
});
const mapping = [
  ["chime_order_marker", "OrderStele"], ["chime_gate", "Gate"], ["star_ball", "Ball_1", -1.04, 0],
  ["pressure_plate_left", "Plate_1"], ["pressure_plate_right", "Plate_2"],
  ["secret_bridge", "Bridge", 0, 7.10], ["west_chest", "Treasure"],
];
const expected = {
  Bell_1: point(-161, 5, -7), Gate: point(-163, 5, 13.5),
  Treasure: point(-163, 5, 47), Plate_1: point(-165.75, 5, 25.30),
};
const names = new Set([...mapping.map((row) => row[1]), ...Object.keys(expected)]);
const partsByHandle = new Map([...names].map((name) => [unique(parts, name).handle, name]));
const transforms = await scene.transforms.get({ nodes: [...partsByHandle.keys()], space: "world" });
const points = Object.fromEntries(transforms.map((row) => [partsByHandle.get(row.node), row.transform.position]));
for (const [name, p] of Object.entries(expected)) {
  const actual = points[name];
  if (!actual || Math.hypot(actual.x - p.x, actual.y - p.y, actual.z - p.z) > .04) {
    throw new Error(name + " world position mismatch: " + JSON.stringify(actual));
  }
}
for (const [marker, part, dy = 0, dz = 0] of mapping) {
  const target = unique(await nodes({ subtree: anchors.handle, name: { equals: marker } }), marker);
  const p = points[part];
  await position(target.handle, point(p.x, p.y + dy, p.z + dz));
}
const cleanWest = await mount(setup.westScenery, scenery.handle, "west_scenery", point(0, 0, 0));
await scene.nodes.remove({ nodes: [west.handle] });
return { puzzle, cleanWest, terraceCollider: walk.handle, points, movedMarkers: mapping.length };
