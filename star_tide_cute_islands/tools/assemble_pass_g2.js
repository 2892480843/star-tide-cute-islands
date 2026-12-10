// Execute in Creator Scene SDK with the archived paving model supplied in setup.
const { name, resource, meshNames } = setup;
const fields = ["handle", "name", "componentTypes"];
const roots = (await scene.nodes.query({ depth: 0 }, { fields, limit: 2 })).items;
if (roots.length !== 0) throw new Error("The G2 authoring target already has scene nodes");

const root = await scene.nodes.create({ parent: null, name });
const { root: model } = await scene.assets.instantiateModel({
    parent: root, resource, name: "七岛拼花、步道与点景", enableCollision: false,
});
const page = await scene.nodes.query({ subtree: model }, { fields, limit: 100 });
if (page.truncated || page.nextCursor) throw new Error("Incomplete paving hierarchy");
const meshes = page.items.filter(node => node.componentTypes.includes("physicsColliderData"));
const names = new Set(meshes.filter(node => node.handle !== model).map(node => node.name));
const missing = meshNames.filter(name => !names.has(name));
if (missing.length || names.size !== meshNames.length) {
    throw new Error("Unexpected paving slices: missing " + missing.join(", ") + " with " + names.size + " found");
}
await scene.components.set({
    nodes: meshes.map(node => node.handle),
    type: "physicsColliderData",
    values: { enableCollision: false, enableRigidBody: false },
});
for (const method of ["add", "set"]) {
    const targets = meshes.filter(node => node.componentTypes.includes("appearanceData") === (method === "set"));
    if (targets.length) {
        await scene.components[method]({
            nodes: targets.map(node => node.handle),
            type: "appearanceData",
            values: { castShadows: false },
        });
    }
}
return { root, meshes: names.size, walkColliders: 0 };
