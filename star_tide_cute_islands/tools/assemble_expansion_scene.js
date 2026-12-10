// Submit with a setup object containing the island layout and archived model URIs.
const { island, layout, resources } = setup;
const origin = layout.origins[island];
if (!origin) throw new Error(`Unknown island ${island}`);

async function nodes(filter) {
    const fields = ["handle", "name", "componentTypes"];
    const items = [];
    let cursor;
    do {
        const page = await scene.nodes.query(filter, { fields, limit: 250, ...(cursor ? { cursor } : {}) });
        items.push(...page.items);
        cursor = page.nextCursor;
        if (page.truncated && !cursor) throw new Error("Scene query returned an incomplete page");
    } while (cursor);
    return items;
}

async function pose(handle, position, scale, yaw) {
    const [x, y, z] = position.map((component, index) => component - origin[index]);
    const [sx, sy, sz] = Array.isArray(scale) ? scale : [scale, scale, scale];
    const angle = yaw * Math.PI / 360;
    await scene.transforms.set({ nodes: [handle], space: "world", scope: "subtree", value: {
        position: { x, y, z }, scale: { x: sx, y: sy, z: sz },
        rotation: { x: 0, y: Math.sin(angle), z: 0, w: Math.cos(angle) },
    } });
}

const roots = await nodes({ depth: 0 });
if (roots.length > 1) throw new Error("Expected a single expansion authoring root");
const rootName = `expansion_${island}`;
const root = roots[0]?.handle ?? await scene.nodes.create({ parent: null, name: rootName });
if ((await nodes({ subtree: root })).length !== 1) throw new Error("The expansion prefab is already assembled");
await scene.nodes.update([root], { name: rootName });

const placements = layout.placements.filter(row => row.island === island);
for (const entry of placements) {
    const resource = resources[entry.asset];
    if (!resource) throw new Error(`Missing archived model ${entry.asset}`);
    const { root: model } = await scene.assets.instantiateModel({
        resource, parent: root, name: entry.name, enableCollision: entry.collision === true,
    });
    await pose(model, entry.position, entry.scale, entry.yaw);
    if (Array.isArray(entry.collision)) {
        const children = await nodes({ subtree: model });
        const colliders = entry.collision.map(name => {
            const matches = children.filter(node => node.name === name && node.componentTypes.includes("physicsColliderData"));
            if (matches.length !== 1) throw new Error(`Missing collision surface ${entry.name}/${name}`);
            return matches[0].handle;
        });
        await scene.components.set({ nodes: colliders, type: "physicsColliderData", values: {
            enableCollision: true, enableRigidBody: false,
        } });
    }
}

const anchors = layout.anchors.filter(row => row.island === island);
if (anchors.length > 0) {
    const group = await scene.nodes.create({ name: `${rootName}_anchors`, parent: root });
    for (const marker of anchors) {
        await pose(await scene.nodes.create({ name: marker.name, parent: group }), marker.position, 1, 0);
    }
}

const children = await nodes({ subtree: root });
const renderers = children.filter(node => node.componentTypes.includes("physicsColliderData"));
for (const operation of ["add", "set"]) {
    const targets = renderers.filter(node => node.componentTypes.includes("appearanceData") === (operation === "set"));
    for (let offset = 0; offset < targets.length; offset += 120) {
        await scene.components[operation]({ nodes: targets.slice(offset, offset+120).map(node => node.handle),
            type: "appearanceData", values: { castShadows: false } });
    }
}
return { island, root, models: placements.length, anchors: anchors.length, renderers: renderers.length, nodes: children.length };
