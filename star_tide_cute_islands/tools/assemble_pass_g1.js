// Execute in Creator Scene SDK with the G1 layout and archived GLB supplied in setup.
const { layout, resource } = setup;
const options = { fields: ["handle", "name", "componentTypes"], limit: 100 };
const roots = (await scene.nodes.query({ depth: 0 }, options)).items;
if (roots.length > 1) throw new Error("Expected one G1 authoring root");
const root = roots[0]?.handle ?? await scene.nodes.create({ parent: null, name: layout.name });
if ((await scene.nodes.query({ subtree: root }, options)).items.length !== 1) {
    throw new Error("G1 prefab is already assembled");
}
await scene.nodes.update([root], { name: layout.name });
const { root: model } = await scene.assets.instantiateModel({
    parent: root, resource, name: "七岛云岩岸线、台地与底云", enableCollision: false,
});
const page = await scene.nodes.query({ subtree: model }, options);
if (page.truncated || page.nextCursor) throw new Error("Incomplete G1 hierarchy");
const meshes = page.items.filter(node => node.componentTypes.includes("physicsColliderData"));
const collision = layout.terraces.map(entry => {
    const name = "g1_walk_" + entry.id;
    const matches = meshes.filter(node => node.name === name);
    if (matches.length !== 1) throw new Error("Expected one terrace collision surface " + name);
    return matches[0].handle;
});
await scene.components.set({ nodes: collision, type: "physicsColliderData", values: {
    enableCollision: true, enableRigidBody: false,
} });

const decor = meshes.filter(node => !collision.includes(node.handle));
for (const method of ["add", "set"]) {
    const targets = decor.filter(node => node.componentTypes.includes("appearanceData") === (method === "set"));
    if (targets.length) await scene.components[method]({ nodes: targets.map(node => node.handle),
        type: "appearanceData", values: { castShadows: false } });
}

const lights = [];
for (const [i, [x, y, z]] of layout.amber_lamps.entries()) {
    const lamp = await scene.nodes.create({ parent: root, name: "北岛暖琥珀点灯 " + (i + 1) });
    await scene.transforms.set({ nodes: [lamp], space: "world", value: { position: { x, y, z } } });
    await scene.components.add({ nodes: [lamp], type: "lightData", values: {
        type: 2, color: { r: 1, g: .68, b: .37, a: 1 }, intensity: 1.65, range: 9.5,
        innerSpotAngle: 0, outerSpotAngle: 0,
    } });
    lights.push(lamp);
}

return { root, walkfaces: collision, decor: decor.length, lights };
