// Prepend `const setup = {dock, southScenery}` with the two archived resource URIs.
const fields = ["handle", "parent", "name"];
const point = (x, y, z) => ({ x, y, z });
const origin = point(-9, -11.97, 199.5);

async function nodes(filter) {
  const result = await scene.nodes.query(filter, { fields, limit: 120 });
  if (result.truncated) throw new Error("Fishing node query exceeded its expected size");
  return result.items;
}

function only(items, name) {
  const matches = items.filter((item) => item.name === name);
  if (matches.length !== 1) throw new Error(`Expected one node named ${name}`);
  return matches[0];
}

async function named(name) {
  return only(await nodes({ name: { equals: name } }), name);
}

function place(node, position, yaw = 0) {
  return scene.transforms.set({
    nodes: [node], space: "world", scope: "subtree",
    value: { position, rotation: { x: 0, y: Math.sin(yaw / 2), z: 0, w: Math.cos(yaw / 2) } },
  });
}

async function positions(handles) {
  const result = await scene.transforms.get({ nodes: handles, space: "world" });
  return new Map(result.map((row) => [row.node, row.transform.position]));
}

const roots = await nodes({ depth: 0 });
if (roots.length !== 1 || roots[0].name !== "五岛白盒") throw new Error("Select the five-island prefab");
const root = roots[0].handle;
const anchors = await named("world_anchors");
const oldScenery = await named("south_landmarks");
const oldDock = await named("walk_south_dock");
if (anchors.parent !== root) throw new Error("The selected world has different anchors");

async function mount(name, resource, parent) {
  const placed = await nodes({ name: { equals: name } });
  if (placed.length) {
    const item = only(placed, name);
    if (item.parent !== parent) throw new Error(`${name} is under the wrong node`);
    return item.handle;
  }
  const instance = await scene.assets.instantiateModel({ resource, parent, name, enableCollision: false });
  return instance.root;
}

const dock = await mount("star_sea_fishing_dock", setup.dock, root);
const parts = await nodes({ subtree: dock });
const bobber = only(parts, "fishing_bobber").handle;
const deck = only(parts, "caramel_deck").handle;
const cabinet = only(parts, "aquarium_fish").handle;
await place(dock, origin);
const bobberAt = (await positions([bobber])).get(bobber);
if (Math.abs(Math.abs(bobberAt.z - origin.z) - 1.15) > .06) {
  throw new Error("The rack bobber does not match the dock scale or axes");
}
if (bobberAt.z > origin.z) await place(dock, origin, Math.PI);
await scene.components.set({
  nodes: [deck], type: "physicsColliderData",
  values: { enableCollision: true, enableRigidBody: false },
});

const seats = [1, 2, 3, 4].map((index) => only(parts, `fishing_pad_0${index}`).handle);
const coordinates = await positions([...seats, cabinet, bobber]);
const spots = seats.map((handle) => coordinates.get(handle)).sort((a, b) => a.x - b.x);
for (const [index, position] of spots.entries()) {
  if (Math.hypot(position.x - (origin.x - 9 + index * 6), position.y - origin.y, position.z - origin.z) > .06) {
    throw new Error(`Fishing pad ${index + 1} does not align with the deck`);
  }
  const marker = await named(`fishing_0${index + 1}`);
  await place(marker.handle, position);
}
const aquarium = await named("aquarium");
await place(aquarium.handle, coordinates.get(cabinet));

const southScenery = await mount("south_shore_scenery", setup.southScenery, oldScenery.parent);
await place(southScenery, point(0, 0, 0), Math.PI);
await scene.nodes.remove({ nodes: [oldScenery.handle, oldDock.handle] });
return { dock, deck, aquarium: coordinates.get(cabinet), southScenery, spots };
