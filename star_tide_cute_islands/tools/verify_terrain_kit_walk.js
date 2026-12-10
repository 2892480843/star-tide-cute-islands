// Set `walkCase` to plaza, pebbles, or terrace, then run in the Creator preview.
const UE = CS.UnityEngine;
const actor = CS.DouyinActorService.GetLocalActor();
if (!actor || !actor.isLocal) throw new Error("Local playable actor not found");

const savedPosition = actor.position;
const savedRotation = actor.rotation;
const point = (x, z, surface) => ({ x, z, surface });
const distance = (a, b) => Math.hypot(a.x - b.x, a.z - b.z);
const round = value => Number(value.toFixed(4));
const vector = p => ({ x: round(p.x), y: round(p.y), z: round(p.z) });
const finite = p => Number.isFinite(p.x) && Number.isFinite(p.y) && Number.isFinite(p.z);

function surfaceAt(x, z, allowed) {
    const hits = UE.Physics.RaycastAll(new UE.Vector3(x, 4, z), UE.Vector3.down, 6,
        -1, UE.QueryTriggerInteraction.Ignore);
    let highest;
    for (let i = 0; i < hits.Length; i++) {
        const hit = hits.GetValue(i);
        const name = hit.collider.gameObject.name;
        if (allowed.includes(name) && (!highest || hit.point.y > highest.y)) {
            highest = { name, y: hit.point.y };
        }
    }
    return highest;
}

function stoneCenters() {
    const center = [1, 2, 3].map(index => {
        const name = "Stepping stone " + index;
        const obj = UE.GameObject.Find(name);
        if (!obj) throw new Error("Missing live stepping stone " + index);
        const collider = obj.GetComponent(puer.$typeof(UE.Collider));
        if (!collider || !collider.enabled) throw new Error("Missing live pebble collision " + index);
        return point(collider.bounds.center.x, collider.bounds.center.z, name);
    }).sort((a, b) => a.x - b.x);
    return center;
}

function outside(center, adjacent, extension) {
    const span = distance(center, adjacent);
    return point(center.x + extension * (center.x - adjacent.x) / span,
        center.z + extension * (center.z - adjacent.z) / span, "walk_main");
}

const plaza = "Low continuous paving base";
const lower = "Lower peach terrace";
const upper = "Upper mint terrace";
const routes = {
    plaza: () => [point(2.8, -36.12, "walk_main"), point(6.5, -34, plaza), point(10.2, -31.88, "walk_main")],
    pebbles: () => {
        const centers = stoneCenters();
        return [outside(centers[0], centers[1], 1.20), ...centers, outside(centers[2], centers[1], 1.20)];
    },
    terrace: () => [point(16.98, -27.95, "walk_main"), point(18.03, -27.37, lower),
        point(19.55, -26.52, upper), point(21, -25.7, upper), point(23.97, -24.03, lower),
        point(25.02, -23.45, "walk_main")],
};

const route = routes[walkCase]?.();
if (!route || !finite(savedPosition)) throw new Error("Invalid route or original actor pose");
for (const p of route) {
    const ground = surfaceAt(p.x, p.z, [p.surface]);
    if (!ground || !finite({ ...p, y: ground.y })) throw new Error("No physical surface at " + JSON.stringify(p));
}

const samples = [];
let fault;
let floorOffset;
let blockedFrames = 0;

async function pauseOnSurface(p) {
    actor.StopMove();
    await awaitFrames(12);
    const feet = actor.position;
    const ground = surfaceAt(feet.x, feet.z, ["walk_main", plaza, lower, upper, "Stepping stone 1", "Stepping stone 2", "Stepping stone 3"]);
    const grounded = actor.IsGrounded();
    const sample = { expected: p.surface, hit: ground?.name ?? null, grounded, position: vector(feet),
        groundY: ground ? round(ground.y) : null, remaining: round(distance(p, feet)) };
    samples.push(sample);
    if (!ground || ground.name !== p.surface || !grounded || sample.remaining > 0.28) {
        throw new Error("Did not settle on " + p.surface);
    }
    const actualOffset = feet.y - ground.y;
    if (floorOffset === undefined) floorOffset = actualOffset;
    sample.heightError = round(actualOffset - floorOffset);
    if (Math.abs(sample.heightError) > .065) throw new Error("Actor height differs from the actual walk surface");
}

try {
    const start = route[0];
    const floor = surfaceAt(start.x, start.z, [start.surface]);
    actor.StopMove();
    actor.Teleport(new UE.Vector3(start.x, floor.y + .26, start.z));
    await awaitFrames(24);
    await pauseOnSurface(start);
    for (const target of route.slice(1)) {
        let still = 0;
        for (let i = 0; i < 130; i++) {
            if (signal.aborted) throw new Error("Walk probe cancelled");
            const before = actor.position;
            const remaining = distance(before, target);
            if (remaining <= .105) break;
            const strength = remaining > .50 ? .70 : .33;
            actor.MoveContinuously(new UE.Vector2((target.x - before.x) / remaining * strength,
                (target.z - before.z) / remaining * strength));
            await awaitFrames(2);
            still = distance(before, actor.position) < .003 ? still + 2 : 0;
            blockedFrames = Math.max(blockedFrames, still);
            if (still >= 26) throw new Error("Actor stopped progressing toward " + target.surface);
        }
        await pauseOnSurface(target);
    }
} catch (error) {
    fault = error.message ?? String(error);
} finally {
    actor.StopMove();
    actor.Teleport(new UE.Vector3(savedPosition.x, savedPosition.y, savedPosition.z), savedRotation);
}

return { walkCase, pass: !fault && samples.length === route.length, fault: fault ?? null,
    movement: "MoveContinuously", jumpInputCount: 0, blockedFrames, samples };
