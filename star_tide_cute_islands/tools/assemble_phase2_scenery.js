// The local scene layout and archived URIs are prepended as const setup by the caller.
const layout = setup.layout;
const resources = setup.resources;
const island = setup.island;
const origin = layout.origins[island];
const fields = ["handle", "name", "parent", "componentTypes"];

if (!origin) throw new Error("Unknown island: " + island);

async function query(filter) {
    const items = [];
    let cursor;
    do {
        const page = await scene.nodes.query(filter, { limit: 250, fields, ...(cursor ? { cursor } : {}) });
        items.push(...page.items);
        cursor = page.nextCursor;
        if (page.truncated && !cursor) throw new Error("Node query was truncated");
    } while (cursor);
    return items;
}

function vector([x, y, z]) {
    return { x, y, z };
}

function yawRotation(degrees) {
    const half = degrees * Math.PI / 360;
    return { x: 0, y: Math.sin(half), z: 0, w: Math.cos(half) };
}

async function pose(handle, position, scale = 1, yaw = 0) {
    const factors = Array.isArray(scale) ? scale : [scale, scale, scale];
    await scene.transforms.set({
        nodes: [handle],
        space: "world",
        scope: "subtree",
        value: {
            position: vector(position.map((component, index) => component - origin[index])),
            scale: vector(factors),
            rotation: yawRotation(yaw),
        },
    });
}

async function mount(parent, entry) {
    const resource = resources[entry.asset];
    if (!resource) throw new Error("Missing archived model: " + entry.asset);
    const { root } = await scene.assets.instantiateModel({
        resource, parent, name: entry.name, enableCollision: entry.collision === true,
    });
    await pose(root, entry.position, entry.scale, entry.yaw);

    const nodes = await query({ subtree: root });
    const appearance = nodes.filter(node => node.componentTypes.includes("appearanceData"));
    if (appearance.length > 0) {
        await scene.components.set({
            nodes: appearance.map(node => node.handle),
            type: "appearanceData",
            values: { castShadows: false },
        });
    }
    if (Array.isArray(entry.collision)) {
        const solids = entry.collision.map(name => {
            const matches = nodes.filter(node => node.name === name && node.componentTypes.includes("physicsColliderData"));
            if (matches.length !== 1) throw new Error("Expected one collision mesh: " + name);
            return matches[0].handle;
        });
        await scene.components.set({
            nodes: solids,
            type: "physicsColliderData",
            values: { enableCollision: true, enableRigidBody: false },
        });
    }
}

function railPlacements(spec, sourceLength) {
    const [cx, y, cz] = spec.center;
    const rails = [];
    for (const [edge, radius, count] of [
        ["outer", spec.outer_radius, spec.outer_segments],
        ["inner", spec.inner_radius, spec.inner_segments],
    ]) {
        for (let index = 0; index < count; index++) {
            const turn = 360 / count;
            const degrees = (index + 0.5) * turn;
            const signedDegrees = degrees > 180 ? degrees - 360 : degrees;
            const [gapStart, gapEnd] = spec.inner_ramp_opening_degrees;
            if (edge === "inner" && signedDegrees + turn / 2 > gapStart && signedDegrees - turn / 2 < gapEnd) {
                continue;
            }
            const angle = degrees * Math.PI / 180;
            const dx = -radius[0] * Math.sin(angle);
            const dz = radius[1] * Math.cos(angle);
            const length = Math.hypot(dx, dz) * turn * Math.PI / 180 + 0.45;
            rails.push({
                name: "north_guardrail_" + edge + "_" + String(index + 1).padStart(2, "0"),
                asset: "race_guardrail",
                position: [cx + radius[0] * Math.cos(angle), y, cz + radius[1] * Math.sin(angle)],
                scale: [1, 1.35, length / sourceLength],
                yaw: Math.atan2(dx, dz) * 180 / Math.PI,
                collision: true,
            });
        }
    }
    return rails;
}

const roots = await query({ depth: 0 });
if (roots.length > 1) throw new Error("Expected a new scenery-only prefab");
const rootName = "phase2_" + island;
const root = roots[0]?.handle ?? await scene.nodes.create({ parent: null, name: rootName });
if ((await query({ subtree: root })).length !== 1) throw new Error("Scenery prefab already contains nodes");
await scene.nodes.update([root], { name: rootName });

const placements = layout.placements.filter(entry => entry.island === island);
for (const entry of placements) {
    await mount(root, entry);
}

const rails = island === "north" ? railPlacements(layout.race_guardrail, setup.railLength) : [];
for (const entry of rails) {
    await mount(root, entry);
}

const anchors = await scene.nodes.create({ name: rootName + "_anchors", parent: root });
const markers = layout.anchors.filter(entry => entry.island === island);
for (const entry of markers) {
    const marker = await scene.nodes.create({ name: entry.name, parent: anchors });
    await pose(marker, entry.position);
}

return { root, placedModels: placements.length, railSections: rails.length, namedAnchors: markers.length };
