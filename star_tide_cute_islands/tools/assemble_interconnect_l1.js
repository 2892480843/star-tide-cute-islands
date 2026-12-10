// Scene SDK input: setup = { resource, origin, colliders, transport?, scriptSource? }.
const children = await scene.nodes.query({ depth: 0 }, { fields: ["handle", "name"] });
if (children.items.length > 1) throw new Error("Expected one authoring root");
const root = children.items[0]?.handle ?? await scene.nodes.create({ parent: null, name: "island_bridges" });
const previous = await scene.nodes.query({ subtree: root }, { fields: ["handle"], limit: 2 });
if (previous.items.length !== 1) throw new Error("Assembly already contains scene content");

const { root: model } = await scene.assets.instantiateModel({
    parent: root, name: "bridge_geometry", resource: setup.resource, enableCollision: false,
});
const modelTree = await scene.nodes.query({ subtree: model }, {
    fields: ["handle", "name", "componentTypes"], limit: 250,
});
if (modelTree.truncated) throw new Error("Bridge model query was truncated");
const renderers = modelTree.items.filter(node => node.componentTypes.includes("physicsColliderData"));
const collision = setup.colliders.map(name => {
    const matches = renderers.filter(node => node.name === name);
    if (matches.length !== 1) throw new Error(`Expected one static collision mesh for ${name}`);
    return matches[0].handle;
});
await scene.components.set({ nodes: collision, type: "physicsColliderData", values: {
    enableCollision: true, enableRigidBody: false,
} });
for (const operation of ["set", "add"]) {
    const targets = renderers.filter(node => node.componentTypes.includes("appearanceData") === (operation === "set"));
    if (targets.length === 0) continue;
    await scene.components[operation]({ nodes: targets.map(node => node.handle),
        type: "appearanceData", values: { castShadows: false } });
}

if (setup.transport) {
    const controller = await scene.nodes.create({ parent: root, name: "island_travel" });
    for (const ride of setup.transport) {
        const group = await scene.nodes.create({ parent: controller, name: ride.id });
        const points = { Board: ride.from, CurveA: ride.control[0], CurveB: ride.control[1], Land: ride.to };
        for (const [name, position] of Object.entries(points)) {
            const node = await scene.nodes.create({ parent: group, name });
            const [x, y, z] = position.map((v, i) => v - setup.origin[i]);
            await scene.transforms.set({ nodes: [node], space: "local", value: { position: { x, y, z } } });
        }
    }
    const { handle: script } = await scene.scripts.create({
        path: setup.scriptPath, content: setup.scriptSource,
    });
    await scene.scripts.bind({ nodes: [controller], script, params: {
        TravelDefinitions: JSON.stringify(setup.transport.map(({ id, seconds }) => ({ id, seconds }))),
    } });
}
return { renderers: renderers.length, colliders: collision.length, rides: setup.transport?.length ?? 0 };
