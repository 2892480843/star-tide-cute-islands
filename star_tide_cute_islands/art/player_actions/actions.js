const THREE = require('three');

const UP = [0, 1, 0];
const FORWARD = [0, 0, 1];
const DOWN = [0, -1, 0];
const ZERO = [0, 0, 0];
const TURN = 2 * Math.PI;

function hand(target, fingers, palm, curl = 0.20) {
  return { target, fingers, palm, curl };
}

function idleHand(side) {
  return hand([side * 0.142, -0.181, 0.057], [side * 0.14, -0.95, 0.29], [-side, -0.1, 0], 0.27);
}

function cuppedHand(side, height, depth, width, curl = 0.29) {
  return hand([side * width, height, depth], [-side * 0.47, 0.02, 0.88], UP, curl);
}

function prayingHand(side) {
  return hand([side * 0.024, -0.067, 0.139], [0, 0.99, 0.14], [-side, 0, 0], 0.07);
}

function heartHand(side) {
  return hand([side * 0.092, 0.145, 0.162], [-side * 0.86, 0.46, 0.23], FORWARD, 0.10);
}

function rodHand(side, height, depth, width) {
  return hand([side * width, height, depth], [-side * 0.24, 0.13, 0.97], [-side, -0.45, 0], 1.12);
}

function cheerHand(side, height) {
  return hand([side * 0.169, height, 0.055], [side * 0.55, 0.82, 0.18], FORWARD, 0.09);
}

const idleLeft = idleHand(1);
const idleRight = idleHand(-1);
const baseBody = {
  shift: ZERO, pitch: 0, roll: 0, twist: 0, head: ZERO, shrug: 0,
  tuck: 0, toes: 0, rightStep: ZERO,
};

const lanternGrip = hand([0.143, -0.127, 0.095], [0.09, -0.49, 0.87], [-1, 0.12, 0.16], 1.04);
const wave = (lean, height) => hand([-0.176 + lean * 0.02, height, 0.077], [lean, 0.92, -0.10], FORWARD, 0.06);
const kneeBrace = hand([0.115, -0.171, 0.082], [0.05, -0.64, 0.77], [-0.13, -0.63, 0.24], 0.23);
const petting = (height, depth) => hand([-0.074, height, depth], [0, -0.29, 0.96], DOWN, 0.17);
const wings = (side, height, depth) => hand([side * 0.280, height, depth], [side * 0.94, 0.05, -0.30], DOWN, 0.13);

const actions = [
  {
    name: 'LanternWave', duration: 2.8,
    // 一手稳住灯笼。另一只手升至脸旁，腕部来回轻摆，随后放下。
    body: [[0.34, { shift: [0.013, -0.008, 0], roll: -0.055, head: [-0.07, -0.04, 0.24] }],
      [1.15, { shift: [0.010, 0.005, 0], roll: -0.035, head: [-0.085, 0.03, 0.18] }],
      [1.90, { shift: [0.005, 0, 0], roll: -0.04, head: [-0.025, 0.04, 0.22] }]],
    left: [[0.31, lanternGrip], [2.22, lanternGrip]],
    right: [[0.43, wave(-0.31, 0.112)], [0.70, wave(0.34, 0.110)],
      [0.94, wave(-0.39, 0.120)], [1.20, wave(0.38, 0.117)],
      [1.46, wave(-0.34, 0.114)], [1.68, wave(0.30, 0.105)], [1.94, wave(-0.10, 0.103)]],
  },
  {
    name: 'ReleaseLanternWish', duration: 4.2,
    // 从腹前托灯抬向天空。指尖松开后收回胸前，提踵并低头合掌。
    body: [[0.42, { shift: [0, -0.025, 0.012], pitch: 0.10, head: [0.16, 0, 0] }],
      [1.39, { shift: [0, 0.018, 0.01], pitch: -0.12, shrug: 0.5, head: [-0.32, 0, 0] }],
      [1.78, { pitch: -0.05, shrug: 0.12, head: [-0.085, 0, 0] }],
      [2.24, { shift: [0, 0.031, 0.025], toes: 0.36, pitch: 0.09, head: [0.27, 0, 0] }],
      [3.37, { shift: [0, 0.031, 0.025], toes: 0.36, pitch: 0.105, head: [0.29, 0, 0] }]],
    handPath: (side) => [[0.38, cuppedHand(side, -0.133, 0.146, 0.089)],
      [0.81, cuppedHand(side, -0.065, 0.151, 0.093)],
      [1.32, cuppedHand(side, 0.144, 0.145, 0.105, 0.14)],
      [1.53, cuppedHand(side, 0.167, 0.118, 0.126, 0.02)],
      [1.8, hand([side * 0.126, 0.032, 0.143], [-side * 0.35, 0.85, 0.2], [-side, 0.35, 0], 0.11)],
      [2.21, prayingHand(side)], [3.45, prayingHand(side)]],
  },
  {
    name: 'OverheadHeartHop', duration: 2.9, hop: [0.60, 1.28, 0.228],
    // 预蹲后单次弹起，腾空形成头顶爱心，落地屈膝并保持爱心片刻。
    body: [[0.40, { shift: [0, -0.07, -0.044], pitch: 0.18, head: [0.06, 0, 0] }],
      [0.60, { shift: [0, 0.009, 0.003], toes: 0.34, pitch: -0.09 }],
      [0.80, { tuck: 0.036, toes: 0.13, pitch: -0.065, shrug: 0.73 }],
      [0.98, { tuck: 0.067, toes: 0.14, pitch: -0.055, shrug: 0.88, head: [-0.14, 0, 0.06] }],
      [1.15, { tuck: 0.04, toes: 0.20, pitch: -0.035, shrug: 0.88, head: [-0.14, 0, 0.07] }],
      [1.28, { toes: 0.24, pitch: 0.055, shrug: 0.88, head: [-0.15, 0, 0.07] }],
      [1.43, { shift: [0, -0.057, -0.037], pitch: 0.13, shrug: 0.88, head: [-0.17, 0, 0.10] }],
      [1.72, { pitch: -0.025, shrug: 0.88, head: [-0.15, 0, 0.11] }],
      [2.28, { pitch: -0.025, shrug: 0.88, head: [-0.15, 0, 0.14] }]],
    handPath: (side) => [[0.4, hand([side * 0.163, -0.158, 0.025], [0, -0.95, -0.3], [-side, 0, 0], 0.25)],
      [0.57, hand([side * 0.213, -0.055, 0.117], [side * 0.76, 0.36, 0.55], FORWARD, 0.13)],
      [0.72, hand([side * 0.207, 0.095, 0.136], [side * 0.51, 0.84, 0.17], FORWARD, 0.11)],
      [0.97, heartHand(side)], [2.28, heartHand(side)],
      [2.59, hand([side * 0.226, -0.047, 0.089], [side * 0.72, -0.54, 0.4], FORWARD, 0.18)]],
  },
  {
    name: 'PetCompanion', duration: 3.4,
    // 向后坐低重心，右手拍揉宠物头顶，肩与头侧倾，再站起。
    body: [[0.65, { shift: [0, -0.150, -0.078], pitch: 0.37, head: [0.25, -0.13, 0.09] }],
      [1.11, { shift: [-0.01, -0.152, -0.077], pitch: 0.4, roll: 0.07, head: [0.25, -0.12, 0.12] }],
      [1.58, { shift: [0.008, -0.148, -0.079], pitch: 0.35, roll: -0.065, head: [0.21, -0.15, 0.05] }],
      [2.05, { shift: [-0.01, -0.151, -0.078], pitch: 0.39, roll: 0.064, head: [0.26, -0.12, 0.11] }],
      [2.60, { shift: [0, -0.142, -0.073], pitch: 0.33, head: [0.18, -0.09, 0.11] }]],
    left: [[0.63, kneeBrace], [2.59, kneeBrace]],
    right: [[0.76, petting(-0.078, 0.159)], [1.05, petting(-0.130, 0.155)],
      [1.31, petting(-0.117, 0.180)], [1.56, petting(-0.128, 0.151)],
      [1.83, petting(-0.113, 0.180)], [2.09, petting(-0.125, 0.154)],
      [2.35, petting(-0.119, 0.172)], [2.69, petting(-0.071, 0.123)]],
  },
  {
    name: 'FishingReelCheer', duration: 3.7, turn: [1.61, 2.62],
    // 拉竿前先前探，后坐发力收竿。随后双臂高举，以左脚支撑原地转一圈。
    body: [[0.46, { shift: [0, -0.033, 0.018], pitch: 0.22, head: [0.10, 0, 0] }],
      [0.78, { shift: [0.009, -0.048, 0.027], pitch: 0.26, twist: -0.14 }],
      [1.03, { shift: [0.008, -0.057, -0.058], pitch: -0.36, twist: 0.12, head: [-0.13, 0, 0] }],
      [1.34, { shift: [0.014, -0.022, -0.033], pitch: -0.18, head: [-0.18, 0, -0.05] }],
      [1.61, { shift: [0.071, 0.008, 0.001], roll: -0.12, shrug: 0.62, toes: 0.28, rightStep: [0.069, 0.05, 0.034] }],
      [2.14, { shift: [0.074, 0.023, 0.006], roll: -0.115, shrug: 0.62, toes: 0.33, rightStep: [0.076, 0.067, 0.039] }],
      [2.62, { shift: [0.069, 0.008, 0.001], roll: -0.12, shrug: 0.62, toes: 0.26, rightStep: [0.059, 0.026, 0.034] }],
      [2.85, { shift: [0, -0.046, -0.020], pitch: 0.13, shrug: 0.25 }],
      [3.11, { pitch: -0.04, shrug: 0.58, head: [-0.07, 0, -0.07] }]],
    handPath: (side) => [[0.48, rodHand(side, side === 1 ? -0.094 : -0.127, 0.160, 0.052)],
      [0.78, rodHand(side, side === 1 ? -0.095 : -0.124, 0.170, 0.05)],
      [1.03, rodHand(side, side === 1 ? 0.021 : -0.080, 0.051, 0.065)],
      [1.34, rodHand(side, side === 1 ? 0.034 : -0.074, 0.066, 0.064)],
      [1.49, hand([side * 0.183, 0.041, 0.124], [side * 0.68, 0.73, 0.18], FORWARD, 0.20)],
      [1.70, cheerHand(side, 0.145)], [2.65, cheerHand(side, 0.144)],
      [2.87, cheerHand(side, 0.078)], [3.08, cheerHand(side, 0.148)]],
  },
  {
    name: 'StarKiteGlide', duration: 2.6, loop: true,
    // 循环滑翔，双脚保持与翼面接触，双臂展开并随重心轻轻换边。
    body: [[0, { shift: [0, -0.025, -0.025], pitch: 0.21, head: [-0.16, 0, 0] }],
      [0.65, { shift: [0.023, -0.033, -0.031], pitch: 0.25, roll: -0.15, head: [-0.17, 0.12, 0.06] }],
      [1.30, { shift: [0, -0.025, -0.025], pitch: 0.23, head: [-0.17, 0, 0] }],
      [1.95, { shift: [-0.023, -0.034, -0.031], pitch: 0.24, roll: 0.15, head: [-0.15, -0.12, -0.06] }],
      [2.60, { shift: [0, -0.025, -0.025], pitch: 0.21, head: [-0.16, 0, 0] }]],
    handPath: (side) => [[0, wings(side, -0.035, 0.013)], [0.65, wings(side, -0.035 - side * 0.045, 0.034)],
      [1.30, wings(side, -0.025, 0.009)], [1.95, wings(side, -0.035 + side * 0.045, 0.026)],
      [2.60, wings(side, -0.035, 0.013)]],
  },
];

function curve(frames, defaults, duration) {
  const knots = frames.map(([time, values]) => [time, { ...defaults, ...values }]);
  if (knots[0][0] !== 0) knots.unshift([0, defaults]);
  if (knots[knots.length - 1][0] !== duration) knots.push([duration, defaults]);
  return (time) => {
    if (time <= 0) return knots[0][1];
    if (time >= duration) return knots[knots.length - 1][1];
    const index = knots.findIndex(([stop]) => stop >= time);
    const [from, before] = knots[index - 1];
    const [to, after] = knots[index];
    const u = (time - from) / (to - from);
    const smooth = u * u * (3 - 2 * u);
    const values = {};
    for (const [key, value] of Object.entries(before)) {
      if (value.isQuaternion) {
        values[key] = value.clone().slerp(after[key], smooth);
      } else if (Array.isArray(value)) {
        values[key] = value.map((a, i) => a + (after[key][i] - a) * smooth);
      } else {
        values[key] = value + (after[key] - value) * smooth;
      }
    }
    return values;
  };
}

const vec = (values) => new THREE.Vector3(...values);
const worldPosition = (bone) => bone.getWorldPosition(new THREE.Vector3());
const worldRotation = (bone) => bone.getWorldQuaternion(new THREE.Quaternion());
const rotation = (axis, angle) => new THREE.Quaternion().setFromAxisAngle(vec(axis), angle);

function setWorldRotation(bone, desired) {
  bone.quaternion.copy(worldRotation(bone.parent).invert()).multiply(desired);
}

function aimSegment(bone, child, target) {
  const origin = worldPosition(bone);
  const current = worldPosition(child).sub(origin).normalize();
  const desired = target.clone().sub(origin).normalize();
  const delta = new THREE.Quaternion().setFromUnitVectors(current, desired);
  setWorldRotation(bone, delta.multiply(worldRotation(bone)));
}

function reach([first, second, end], target, pole) {
  const start = worldPosition(first);
  const mid = worldPosition(second);
  const upperLength = start.distanceTo(mid);
  const lowerLength = mid.distanceTo(worldPosition(end));
  const direction = target.clone().sub(start);
  const length = THREE.MathUtils.clamp(direction.length(), Math.abs(upperLength - lowerLength) + 0.001, upperLength + lowerLength - 0.001);
  direction.normalize();
  const along = (upperLength ** 2 - lowerLength ** 2 + length ** 2) / (2 * length);
  const bend = pole.clone().addScaledVector(direction, -pole.dot(direction)).normalize();
  const hinge = start.clone().addScaledVector(direction, along)
    .addScaledVector(bend, Math.sqrt(Math.max(0, upperLength ** 2 - along ** 2)));
  aimSegment(first, second, hinge);
  aimSegment(second, end, start.addScaledVector(direction, length));
}

function handRotation(pose, side) {
  const y = vec(pose.fingers).normalize();
  const x = vec(pose.palm).multiplyScalar(side);
  x.addScaledVector(y, -x.dot(y)).normalize();
  const z = new THREE.Vector3().crossVectors(x, y).normalize();
  return new THREE.Quaternion().setFromRotationMatrix(new THREE.Matrix4().makeBasis(x, y, z));
}

function handCurve(frames, neutral, side, duration) {
  const prepare = (pose) => ({
    target: pose.target, curl: pose.curl, rotation: handRotation(pose, side),
  });
  return curve(frames.map(([time, pose]) => [time, prepare(pose)]), prepare(neutral), duration);
}

function fingerJoints(boneByName, prefix, wrist, side) {
  const palm = vec([side, 0, 0]).applyQuaternion(worldRotation(wrist));
  const fingers = ['index', 'middle', 'ring', 'pinky', 'thumb'];
  return fingers.flatMap((name, digit) => [1, 2].map((joint) => {
    const bone = boneByName(`${prefix}_${name}${joint}`);
    const tip = boneByName(`${prefix}_${name}${joint + 1}`);
    const forward = worldPosition(tip).sub(worldPosition(bone)).normalize();
    const axis = forward.cross(palm).normalize().applyQuaternion(worldRotation(bone).invert());
    const weight = digit === 4 ? 0.46 : (joint === 1 ? 0.92 : 0.73);
    return { bone, axis, weight };
  }));
}

module.exports = (root, runtime) => {
  const boneByName = (name) => runtime.boneByName(name);
  const hips = boneByName('Hips');
  const spine = ['Spine', 'Spine1', 'Spine2'].map(boneByName);
  const head = boneByName('Head');
  const sides = [1, -1].map((side) => {
    const prefix = side === 1 ? 'Left' : 'Right';
    const lower = prefix.toLowerCase();
    const arm = ['Arm', 'ForeArm', 'Hand'].map((name) => boneByName(prefix + name));
    const leg = ['UpLeg', 'Leg', 'Foot'].map((name) => boneByName(prefix + name));
    const ankle = worldPosition(leg[2]);
    return {
      side, arm, leg, ankle, shoulder: boneByName(prefix + 'Shoulder'),
      toes: worldPosition(boneByName(`${lower}_foot`)),
      footRotation: worldRotation(leg[2]),
      fingers: fingerJoints(boneByName, lower, arm[2], side),
    };
  });
  const joints = [hips, ...spine, head, ...sides.flatMap(({ arm, leg, fingers, shoulder }) => [
    shoulder, ...arm, ...leg, ...fingers.map(({ bone }) => bone),
  ])];
  const rest = new Map(joints.map((bone) => [bone, bone.quaternion.clone()]));
  const neutral = hips.position.clone();
  const center = new THREE.Vector3(0, 0, neutral.z);
  const leftPivot = new THREE.Vector3(sides[0].ankle.x, 0, sides[0].ankle.z);

  function sample(body, hands, rise, angle, pivotLeft) {
    const heading = rotation(UP, angle);
    const pivot = pivotLeft ? leftPivot : center;
    const footPitch = rotation([1, 0, 0], body.toes);
    for (const bone of joints) bone.quaternion.copy(rest.get(bone));
    hips.position.copy(neutral).add(vec(body.shift)).addScaledVector(vec(UP), rise)
      .sub(pivot).applyQuaternion(heading).add(pivot);
    hips.quaternion.premultiply(heading);
    spine.forEach((bone, i) => {
      const influence = (i + 2) / 9;
      bone.quaternion.multiply(new THREE.Quaternion().setFromEuler(new THREE.Euler(
        body.pitch * influence, body.twist * influence, body.roll * influence,
      )));
    });
    head.quaternion.multiply(new THREE.Quaternion().setFromEuler(new THREE.Euler(...body.head)));

    if (body.shrug) {
      const axis = vec(FORWARD).applyQuaternion(heading);
      for (const { side, shoulder } of sides) {
        const lift = new THREE.Quaternion().setFromAxisAngle(axis, side * body.shrug);
        setWorldRotation(shoulder, lift.multiply(worldRotation(shoulder)));
      }
    }

    for (const { side, leg, ankle, toes, footRotation } of sides) {
      const foot = toes.clone().add(ankle.clone().sub(toes).applyQuaternion(footPitch));
      if (side === -1) foot.add(vec(body.rightStep));
      foot.y += rise + body.tuck;
      foot.sub(pivot).applyQuaternion(heading).add(pivot);
      reach(leg, foot, vec([side * 0.19, 0.0, 1]).applyQuaternion(heading));
      setWorldRotation(leg[2], heading.clone().multiply(footPitch).multiply(footRotation));
    }

    const chest = worldPosition(sides[0].arm[0]).lerp(worldPosition(sides[1].arm[0]), 0.5);
    for (const [i, { side, arm, fingers }] of sides.entries()) {
      const pose = hands[i];
      const pole = vec([side * 0.85, -0.52, -0.24]).applyQuaternion(heading);
      reach(arm, vec(pose.target).applyQuaternion(heading).add(chest), pole);
      setWorldRotation(arm[2], heading.clone().multiply(pose.rotation));
      for (const { bone, axis, weight } of fingers) {
        bone.quaternion.multiply(new THREE.Quaternion().setFromAxisAngle(axis, pose.curl * weight));
      }
    }
  }

  runtime.animations.register({
    root,
    targets: joints.map((node) => ({ node, channels: node === hips ? ['position', 'quaternion'] : ['quaternion'] })),
    actions: actions.map(({ name, duration, loop, turn, hop, body, handPath, left, right }) => {
      const bodyAt = curve(body, baseBody, duration);
      const leftAt = handCurve(left || handPath(1), idleLeft, 1, duration);
      const rightAt = handCurve(right || handPath(-1), idleRight, -1, duration);
      return { name, duration, loop: loop || false, fps: 30, sampleAt(t) {
        const turnProgress = turn ? THREE.MathUtils.clamp((t - turn[0]) / (turn[1] - turn[0]), 0, 1) : 0;
        const hopProgress = hop ? THREE.MathUtils.clamp((t - hop[0]) / (hop[1] - hop[0]), 0, 1) : 0;
        const angle = TURN * 0.5 * (1 - Math.cos(Math.PI * turnProgress));
        const rise = hop ? 4 * hop[2] * hopProgress * (1 - hopProgress) : 0;
        sample(bodyAt(t), [leftAt(t), rightAt(t)], rise, angle, Boolean(turn));
      } };
    }),
  });
};
