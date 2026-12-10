// Scene SDK entry. Prepend setup containing the four archived resources.
const fields = ["handle", "parent", "name", "componentTypes"];
const v = (x, y, z) => ({ x, y, z });

async function query(filter) {
  const items = [];
  let cursor;
  do {
    const page = await scene.nodes.query(filter, { fields, limit: 150, ...(cursor ? { cursor } : {}) });
    items.push(...page.items);
    cursor = page.nextCursor;
    if (page.truncated && !cursor) throw new Error("Could not enumerate the scene nodes");
  } while (cursor);
  return items;
}

function only(items, name) {
  const matches = items.filter(item => item.name === name);
  if (matches.length !== 1) throw new Error(`Expected one ${name} node`);
  return matches[0];
}

const pose = (node, position, yaw = 0) => scene.transforms.set({
  nodes: [node], space: "world", scope: "subtree",
  value: { position, rotation: { x: 0, y: Math.sin(yaw / 2), z: 0, w: Math.cos(yaw / 2) } },
});

async function mount(resource, parent, name, position, yaw) {
  const result = await scene.assets.instantiateModel({ resource, parent, name, enableCollision: false });
  await pose(result.root, position, yaw);
  return result.root;
}

const roots = await query({ depth: 0 });
if (roots.length !== 1) throw new Error("Select the five-island prefab");
const root = roots[0].handle;
const direct = (await query({ subtree: root })).filter(item => item.parent === root);
const anchors = only(direct, "world_anchors").handle;
const scenery = only(direct, "island_scenery").handle;
if (direct.some(item => item.name === "stargazing_altar")) throw new Error("The observatory is already mounted");
const oldNorth = only((await query({ subtree: scenery })).filter(item => item.parent === scenery), setup.oldNorth || "north_landmarks");
const markers = await query({ subtree: anchors });
const altarAnchor = only(markers, "altar").handle;
const whaleAnchor = only(markers, "sleeping_whale_stage").handle;
const poses = await scene.transforms.get({ nodes: [altarAnchor, whaleAnchor], space: "world" });
const anchor = handle => poses.find(row => row.node === handle).transform.position;
const center = anchor(altarAnchor);
if (Math.hypot(center.x - 19, center.y - 32, center.z + 147) > .05) {
  throw new Error("The selected project does not have the expected observatory location");
}

const altar = await mount(setup.altar, root, "stargazing_altar", center, -Math.PI * .31);
const whale = await mount(setup.whale, root, "star_cloud_whale", anchor(whaleAnchor), 0);
const kite = await mount(setup.kite, root, "StarlightKite", v(center.x, -220, center.z), 0);
const art = await query({ subtree: altar });
only(art, "Armillary");
const steps = [1, 2, 3].map(i => only(art, `Step_${i}`));
const feet = [1, 2, 3, 4, 5].map(i => only(art, `GlazedPedestal_0${i}`));
const colliders = [...steps, ...feet].map(item => {
  if (!item.componentTypes.includes("physicsColliderData")) throw new Error(`${item.name} is missing its collider`);
  return item.handle;
});
await scene.components.set({ nodes: colliders, type: "physicsColliderData",
  values: { enableCollision: true, enableRigidBody: false } });
const slots = [1, 2, 3, 4, 5].map(i => {
  only(art, `Lit_0${i}`);
  return only(art, `Slot_0${i}`).handle;
});
const worldSlots = await scene.transforms.get({ nodes: slots, space: "world" });
const slotPoints = [];
for (const [index, handle] of slots.entries()) {
  const point = worldSlots.find(row => row.node === handle).transform.position;
  if (Math.abs(point.y - center.y - .84) > .03 || Math.abs(Math.hypot(point.x - center.x, point.z - center.z) - 5.04) > .04) {
    throw new Error(`Slot ${index + 1} is off the top terrace`);
  }
  await pose(only(markers, `altar_slot_0${index + 1}`).handle, point);
  slotPoints.push(point);
}

// The whitebox altar shares material batches with the other northern scenery.
// Swap the batch for the matching export with only the placeholder altar omitted.
const replacement = await mount(setup.northScenery, scenery, "north_scenery", v(0, 0, 0), Math.PI);
await scene.nodes.remove({ nodes: [oldNorth.handle] });
return { altar, whale, kite, replacement, colliders, slotPoints };
