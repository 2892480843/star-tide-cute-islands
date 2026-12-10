// Scene SDK input: setup = { resources, layout, visualSource, scriptPath }.
const roots = await scene.nodes.query({ depth: 0 }, { fields: ["handle"] });
if (roots.items.length > 1) throw new Error("Expected a single prefab root");
const root = roots.items[0]?.handle ?? await scene.nodes.create({ parent: null, name: "l2_world_dressing" });
const existing = await scene.nodes.query({ subtree: root }, { fields: ["handle"], limit: 2 });
if (existing.items.length !== 1) throw new Error("L2 dressing is already assembled");
const parent = await scene.nodes.create({ parent: root, name: "InterconnectL2" });

async function tree(handle) {
    const page = await scene.nodes.query({ subtree: handle }, {
        fields: ["handle", "name", "componentTypes"], limit: 250,
    });
    if (page.truncated) throw new Error("Incomplete model node list");
    return page.items;
}

async function skipShadows(nodes) {
    for (const operation of ["set", "add"]) {
        const targets = nodes.filter(item => item.componentTypes.includes("physicsColliderData")
            && item.componentTypes.includes("appearanceData") === (operation === "set"));
        if (targets.length === 0) continue;
        await scene.components[operation]({ nodes: targets.map(item => item.handle),
            type: "appearanceData", values: { castShadows: false } });
    }
}

const { root: dressing } = await scene.assets.instantiateModel({
    resource: setup.resources.dressing, parent, name: "bridge_visuals", enableCollision: false,
});
const { root: energy } = await scene.assets.instantiateModel({
    resource: setup.resources.sky, parent, name: "island_sky", enableCollision: false,
});
const decor = [...await tree(dressing), ...await tree(energy)];
await skipShadows(decor);
for (const beam of [...setup.layout.beams.map(row => "beam_"+row.island), "altar_convergence_crown"]) {
    const matches = decor.filter(n => n.name === beam);
    if (matches.length !== 1) throw new Error(`Missing visual group ${beam}`);
    await scene.nodes.update([matches[0].handle], { active: false });
}

for (const lift of setup.layout.lifts) {
    const { root: model } = await scene.assets.instantiateModel({
        resource: setup.resources.lift, parent, name: lift.name, enableCollision: false,
    });
    const [x, y, z] = lift.position;
    const [sx, sy, sz] = lift.scale;
    await scene.transforms.set({
        nodes: [model], space: "world", scope: "subtree",
        value: { position: { x,y,z }, scale: { x:sx,y:sy,z:sz } },
    });
    const liftTree = await tree(model);
    await skipShadows(liftTree);
    const floor = liftTree.find(n => n.name.includes("cloudstone plinth")
        && n.componentTypes.includes("physicsColliderData"));
    if (!floor) throw new Error("Lift has no standing surface: "
        + JSON.stringify(liftTree.map(n => [n.name, n.componentTypes])));
    await scene.components.set({ nodes: [floor.handle], type: "physicsColliderData",
        values: { enableCollision: true, enableRigidBody: false } });
}

const { handle: script, referenceName } = await scene.scripts.create({
    path: setup.scriptPath, content: setup.visualSource,
});
await scene.scripts.bind({ nodes: [parent], script, params: {
    TravelDefinitions: "[]",
    VisualDefinitions: JSON.stringify({ edges: setup.layout.edges, beams: setup.layout.beams }),
} });
return {
    root, referenceName,
    signs: decor.filter(item => item.name.startsWith("sign_")).length,
    garlands: decor.filter(item => item.name.startsWith("lamp_")).length,
    reefs: decor.filter(item => item.name.startsWith("reef_")).length,
};
