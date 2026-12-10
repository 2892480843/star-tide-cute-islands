// Supply the terrain kit layout and model archive URI in setup before executing in Scene SDK.
const { layout, resource } = setup;
const fields = ["handle", "name", "componentTypes"];

async function query(filter) {
    const page = await scene.nodes.query(filter, { fields, limit: 180 });
    if (page.truncated || page.nextCursor) throw new Error("Terrain kit node query did not fit one page");
    return page.items;
}

const roots = await query({ depth: 0 });
if (roots.length > 1) throw new Error("Expected at most one root in the terrain kit prefab");
const root = roots[0]?.handle ?? await scene.nodes.create({ parent: null, name: layout.name });
if ((await query({ subtree: root })).length !== 1) throw new Error("Terrain kit prefab is already assembled");
await scene.nodes.update([root], { name: layout.name });

const { root: model } = await scene.assets.instantiateModel({
    resource, parent: root, name: "星潮地形素材", enableCollision: false,
});
const nodes = await query({ subtree: model });
const placements = [];
for (const entry of layout.placements) {
    const groups = nodes.filter(node => node.name === entry.name);
    if (groups.length !== 1) throw new Error("Expected one editable model group for " + entry.name);
    const meshes = (await query({ subtree: groups[0].handle }))
        .filter(node => node.componentTypes.includes("physicsColliderData"));
    if (!meshes.length) throw new Error("No meshes in " + entry.name);
    const names = entry.walkSurfaces ?? [];
    const surfaces = names.map(name => {
        const matches = meshes.filter(node => node.name === name);
        if (matches.length !== 1) throw new Error("Expected one walk surface: " + entry.name + " / " + name);
        return matches[0].handle;
    });
    if (surfaces.length) {
        await scene.components.set({ nodes: surfaces, type: "physicsColliderData", values: {
            enableCollision: true, enableRigidBody: false,
        } });
    } else {
        for (const method of ["add", "set"]) {
            const targets = meshes.filter(node => node.componentTypes.includes("appearanceData") === (method === "set"));
            if (targets.length) await scene.components[method]({ nodes: targets.map(node => node.handle),
                type: "appearanceData", values: { castShadows: false } });
        }
    }
    placements.push({ asset: entry.asset, name: entry.name, surfaceNames: names, surfaces });
}

return { root, placements };
