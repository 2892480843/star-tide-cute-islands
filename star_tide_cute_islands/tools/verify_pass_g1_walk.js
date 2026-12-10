// Supply one testCase entry, then run in the Creator local preview.
const UE = CS.UnityEngine;
const actor = CS.DouyinActorService.GetLocalActor();
if (!actor || !actor.isLocal || !actor.CanMove()) throw new Error("Playable local actor is unavailable");
const original = actor.position;
const rotation = actor.rotation;
const distance = (p, q) => Math.hypot(p.x - q.x, p.z - q.z);
const position = p => ({ x: p.x, y: p.y, z: p.z });
const finite = p => Number.isFinite(p.x) && Number.isFinite(p.y) && Number.isFinite(p.z);

function surface(x, z, allow) {
    const ray = UE.Physics.RaycastAll(new UE.Vector3(x, testCase.y + 2.8, z), UE.Vector3.down, 4.5,
        -1, UE.QueryTriggerInteraction.Ignore);
    for (let i = 0; i < ray.Length; i++) {
        const hit = ray.GetValue(i);
        for (let transform = hit.collider.transform; transform; transform = transform.parent) {
            if (transform.gameObject.name === allow) return hit.point.y;
        }
    }
    return null;
}

const start = { x: testCase.from[0], z: testCase.from[1] };
const goal = { x: testCase.to[0], z: testCase.to[1] };
const floor = surface(start.x, start.z, testCase.ground);
const deck = surface(goal.x, goal.z, testCase.terrace);
if (floor === null || deck === null || !finite({ ...start, y: floor }) || !finite(original)) {
    throw new Error("Unable to establish a safe approach or actual terrace surface");
}
let startFeet, finalFeet, grounded;
let blocked = 0;
let fault = null;
try {
    actor.StopMove();
    actor.Teleport(new UE.Vector3(start.x, floor + .28, start.z));
    await awaitFrames(35);
    startFeet = position(actor.position);
    if (!actor.IsGrounded() || distance(startFeet, start) > .28) throw new Error("Actor did not settle on the approach");
    let stalled = 0;
    for (let i = 0; i < 150 && distance(actor.position, goal) > .12; i++) {
        if (signal.aborted) throw new Error("Walk verification cancelled");
        const before = actor.position;
        const offset = distance(before, goal);
        const strength = offset > .52 ? .70 : .35;
        actor.MoveContinuously(new UE.Vector2(strength * (goal.x - before.x) / offset,
            strength * (goal.z - before.z) / offset));
        await awaitFrames(2);
        stalled = distance(actor.position, before) < .004 ? stalled + 2 : 0;
        blocked = Math.max(blocked, stalled);
        if (stalled >= 28) throw new Error("Normal movement stalled before reaching the elevated surface");
    }
    actor.StopMove();
    await awaitFrames(18);
    finalFeet = position(actor.position);
    grounded = actor.IsGrounded();
    if (!grounded || distance(finalFeet, goal) > .24 || Math.abs(finalFeet.y - deck - (startFeet.y - floor)) > .095) {
        throw new Error("Actor did not settle on the expected landing");
    }
} catch (e) {
    fault = e.message ?? String(e);
} finally {
    actor.StopMove();
    actor.Teleport(new UE.Vector3(original.x, original.y, original.z), rotation);
}
return { pass: !fault, case: testCase.terrace, fault, floor, deck, startFeet, finalFeet, grounded,
    jumpInputs: 0, longestNoProgressFrames: blocked };
