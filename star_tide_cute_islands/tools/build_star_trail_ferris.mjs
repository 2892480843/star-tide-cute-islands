import { writeFile } from 'node:fs/promises';
import { resolve } from 'node:path';
import { fileURLToPath, pathToFileURL } from 'node:url';
import { parseArgs } from 'node:util';

const { values } = parseArgs({ options: { 'three-root': { type: 'string' } } });
if (!values['three-root']) throw new Error('Provide --three-root pointing to Three.js 0.183.0.');
const load = path => import(pathToFileURL(resolve(values['three-root'], path)).href);
const T = await load('build/three.module.js');
const { GLTFExporter } = await load('examples/jsm/exporters/GLTFExporter.js');
const { RoundedBoxGeometry } = await load('examples/jsm/geometries/RoundedBoxGeometry.js');
const { mergeGeometries } = await load('examples/jsm/utils/BufferGeometryUtils.js');
globalThis.FileReader ??= class {
  async readAsArrayBuffer(blob) {
    this.result = await blob.arrayBuffer();
    this.onloadend?.();
  }
};

const scene = new T.Scene();
const v = (x, y, z) => new T.Vector3(x, y, z);
const tau = 2 * Math.PI;
const hubHeight = 14.1;
const orbitRadius = 10.3;
const cabinDepth = 2.48;
const finishes = {
  cream: ['#fff3da', '#dbab97'], milk: ['#fff9e9', '#e6c8be'],
  waffle: ['#eab297', '#af6f67'], gold: ['#f5b65d', '#bb7347'],
  roseGold: ['#ffb18b', '#c36f73'], peach: ['#ffb0bf', '#d57797'],
  coral: ['#f7a59f', '#ba657c'], plum: ['#91617d', '#623e62'],
  starlight: ['#fff1c2', '#ffbe72', '#ffe2a4', .98],
  roseLight: ['#ffdfdc', '#ffa4b3', '#ffc7c3', .76],
  amberGlass: ['#ffbb66', '#e67e35', '#ffb76a', .10, .42],
  peachGlass: ['#ffb8d1', '#e47c9d', '#ff9eb8', .09, .38],
};
const materials = Object.fromEntries(Object.entries(finishes).map(([key, [bright, , emission, power, opacity]]) => [
  key, new T.MeshStandardMaterial({
    name: key, color: bright, vertexColors: true, metalness: 0, roughness: opacity ? .53 : .86,
    emissive: emission ? new T.Color(emission).multiplyScalar(power) : 0,
    opacity: opacity ?? 1, transparent: opacity !== undefined, depthWrite: opacity === undefined,
    side: opacity === undefined ? T.FrontSide : T.DoubleSide,
  }),
]));

function group(parent, name, x = 0, y = 0, z = 0) {
  const result = new T.Group();
  result.name = name;
  // glTF import reflects Unity's X axis. The rig is specified in editor coordinates.
  result.position.set(-x, y, z);
  parent.add(result);
  return result;
}

const batches = new Map();
function part(parent, name, finish, geometry, x = 0, y = 0, z = 0, paint = .74) {
  const mesh = geometry.index ? geometry.toNonIndexed() : geometry;
  const positions = mesh.getAttribute('position');
  const normals = mesh.getAttribute('normal');
  mesh.computeBoundingBox();
  const bounds = mesh.boundingBox;
  const height = Math.max(.001, bounds.max.y - bounds.min.y);
  const [bright, shade] = finishes[finish].slice(0, 2).map(color => new T.Color(color));
  const colors = new Float32Array(positions.count * 3);
  const color = new T.Color();
  for (let i = 0; i < positions.count; i++) {
    const px = positions.getX(i) + x;
    const py = positions.getY(i) + y;
    const pz = positions.getZ(i) + z;
    const grain = Math.sin(px * 3.18 + py * .61 + pz * 1.72) * Math.cos(py * 1.55 - pz * 2.40);
    const top = (positions.getY(i) - bounds.min.y) / height;
    const weight = Math.max(0, Math.min(1, paint + .23 * (top - .4) + .035 * grain));
    color.copy(shade).lerp(bright, weight);
    color.setRGB(color.r / bright.r, color.g / bright.g, color.b / bright.b).toArray(colors, i * 3);
    positions.setXYZ(i, -px, py, pz);
    const normal = v(-normals.getX(i), normals.getY(i), normals.getZ(i)).normalize();
    if (normal.lengthSq() === 0) normal.y = 1;
    normals.setXYZ(i, normal.x, normal.y, normal.z);
  }
  mesh.setAttribute('color', new T.BufferAttribute(colors, 3));
  mesh.deleteAttribute('uv');
  mesh.deleteAttribute('uv1');
  for (const key of ['position', 'normal', 'color']) {
    const { array } = mesh.getAttribute(key);
    for (let i = 0; i < array.length; i += 9) {
      for (let axis = 0; axis < 3; axis++) {
        [array[i + axis + 3], array[i + axis + 6]] = [array[i + axis + 6], array[i + axis + 3]];
      }
    }
  }
  const key = `${parent.uuid}/${name}/${finish}`;
  if (!batches.has(key)) batches.set(key, { parent, name, finish, shapes: [] });
  batches.get(key).shapes.push(mesh);
}

const box = (x, y, z, corner) => new RoundedBoxGeometry(x, y, z, 1, corner);
const oval = (x, y, z, sides = 12, bands = 5) => new T.SphereGeometry(1, sides, bands).scale(x, y, z);
const torus = (radius, thickness, slices, sides = 6) => new T.TorusGeometry(radius, thickness, sides, slices);
const lathe = (profile, sides = 20, start = 0, sweep = tau) => new T.LatheGeometry(
  profile.map(([r, y]) => new T.Vector2(r, y)), sides, start, sweep,
);
const tube = (points, radius, slices = 8, sides = 6, closed = false) => new T.TubeGeometry(
  new T.CatmullRomCurve3(points.map(p => v(...p)), closed), slices, radius, sides, closed,
);
function rod(a, b, radiusA, radiusB = radiusA, sides = 8) {
  const from = v(...a), to = v(...b);
  const axis = to.clone().sub(from);
  const at = from.addScaledVector(axis, .5);
  return new T.CylinderGeometry(radiusB, radiusA, axis.length(), sides)
    .applyQuaternion(new T.Quaternion().setFromUnitVectors(v(0, 1, 0), axis.normalize()))
    .translate(at.x, at.y, at.z);
}

function starPath(radius, inner) {
  const points = Array.from({ length: 10 }, (_, i) => {
    const a = Math.PI / 2 + i * Math.PI / 5;
    const r = i % 2 === 0 ? radius : inner;
    return new T.Vector2(Math.cos(a) * r, Math.sin(a) * r);
  });
  const path = new T.Shape();
  points.forEach((point, i) => {
    const margin = i % 2 === 0 ? .28 : .22;
    const before = point.clone().lerp(points[(i + 9) % 10], margin);
    const after = point.clone().lerp(points[(i + 1) % 10], margin);
    if (i === 0) path.moveTo(before.x, before.y);
    else path.lineTo(before.x, before.y);
    path.quadraticCurveTo(point.x, point.y, after.x, after.y);
  });
  path.closePath();
  return path;
}

function star(radius, inner, width, bevel, segments = 2) {
  return new T.ExtrudeGeometry(starPath(radius, inner), {
    depth: width, bevelEnabled: bevel > 0, bevelSize: bevel, bevelThickness: bevel * .62,
    bevelSegments: 1, curveSegments: segments,
  }).translate(0, 0, -width / 2);
}

const root = group(scene, 'StarTrailFerris');
const base = group(root, 'BoardingStation');
const fixed = (...args) => part(base, ...args);
fixed('StationBase', 'waffle', box(13.2, .37, 11.23, .17), 0, .018, 1.68);
fixed('StationEdge', 'roseGold', box(13.11, .15, 11.15, .07), 0, .23, 1.68);
fixed('StationWalk', 'cream', box(12.98, .19, 11.00, .09), 0, .27, 1.68);
// The entrance tapers down to the surrounding island floor.
fixed('BoardingStep', 'waffle', box(6.65, .18, 1.6, .085), 0, .09, 7.02);
fixed('BoardingStep', 'cream', box(6.44, .12, 1.22, .057), 0, .175, 7.06);
fixed('BoardingMark', 'gold', lathe([[0, .369], [1.32, .369], [1.34, .376], [0, .376]], 24), 0, 0, 5.87);
fixed('BoardingMark', 'milk', lathe([[0, .378], [1.23, .378], [1.24, .382], [0, .382]], 24), 0, 0, 5.87);
fixed('BoardingMark', 'roseGold', star(.79, .37, .025, .018).rotateX(-Math.PI / 2), 0, .397, 5.87);
group(root, 'BoardingPoint', 0, .43, 5.87);
group(root, 'PanoramaTarget', 19, -52, 76);

for (const side of [-1, 1]) {
  const x = 5.05 * side;
  for (const z of [-2.2, .56]) {
    fixed('PillowedPiers', 'peach', box(2.04, .72, 2.04, .34), x, .67, z);
    fixed('PillowedPiers', 'gold', lathe([[.65, .91], [.77, .95], [.78, 1.12], [.64, 1.24]], 12), x, 0, z);
    const foot = [x, 1.11, z];
    const top = [side * .43, hubHeight, z < 0 ? -1.21 : .53];
    fixed('CreamLegs', 'cream', rod(foot, top, .61, .34, 12));
    fixed('LegInlay', 'gold', rod([x, 1.39, z + .52], [top[0], top[1] - .20, top[2] + .29], .071, .047));
  }
  fixed('Piers', 'waffle', rod([x, 1.15, -2.6], [x, 1.15, .75], .23));
  const rail = 5.96 * side;
  fixed('PlatformRail', 'plum', rod([rail, 1.41, 1.95], [rail, 1.41, 5.8], .081));
  fixed('PlatformRail', 'gold', rod([rail, 1.25, 1.95], [rail, 1.25, 5.8], .051));
  for (const z of [1.95, 3.88, 5.8]) {
    fixed('PlatformRail', 'roseGold', rod([rail, .36, z], [rail, 1.46, z], .12, .09));
    fixed('PlatformRail', 'milk', oval(.14, .14, .14, 9, 4), rail, 1.47, z);
  }
  fixed('GatePedestal', 'peach', lathe([[0, .38], [.61, .38], [.68, .46], [.57, .64], [.28, .75], [0, .78]], 16), 3.45 * side, 0, 6.40);
  fixed('GatePedestal', 'cream', rod([3.45 * side, .65, 6.40], [3.45 * side, 1.49, 6.40], .20, .15));
  fixed('GateStars', 'gold', star(.51, .245, .16, .059, 1), 3.45 * side, 1.71, 6.41);
  fixed('GateStars', 'starlight', star(.355, .18, .028, .022, 1), 3.45 * side, 1.71, 6.52);
  for (let i = 0; i < 5; i++) {
    fixed('DeckLights', i % 2 ? 'roseLight' : 'starlight', oval(.075, .022, .075, 7, 3), 4.73 * side, .379, 2.28 + i);
  }
}

const rotor = group(root, 'Rotor', 0, hubHeight, 0);
const spinning = (...args) => part(rotor, ...args);
spinning('Hub', 'waffle', rod([0, 0, -1.36], [0, 0, 1.02], .62, .62, 20));
for (const side of [-1, 1]) {
  const z = .59 * side;
  spinning('IvoryRim', 'cream', torus(orbitRadius, .265, 72, 6), 0, 0, z);
  spinning('OuterGold', 'gold', torus(orbitRadius + .31, .112, 72, 4), 0, 0, z - .045 * side);
  spinning('EdgeLight', 'starlight', torus(orbitRadius + .155, .066, 72, 4), 0, 0, z + .215 * side);
  if (side === 1) spinning('InnerRace', 'roseGold', torus(8.67, .071, 48, 4), 0, 0, z);
  spinning('Hub', 'gold', rod([0, 0, .54 * side], [0, 0, 1.00 * side], 1.35, 1.32, 20));
  spinning('HubGlaze', 'roseGold', oval(1.18, 1.18, .29, 18, 5), 0, 0, .99 * side);
  spinning('HubLight', 'starlight', torus(1.13, .048, 26, 4), 0, 0, 1.12 * side);
  spinning('HubEmblem', 'milk', star(.87, .40, .125, .098), 0, 0, 1.30 * side);
}

const radial = (angle, radius, z) => [Math.cos(angle) * radius, Math.sin(angle) * radius, z];
for (let i = 0; i < 8; i++) {
  const angle = -Math.PI / 2 + i * tau / 8;
  for (const side of [-1, 1]) {
    const z = side * .56;
    spinning('SoftSpokes', 'cream', tube([
      radial(angle, .93, z), radial(angle + .042, 3.85, z),
      radial(angle + .047, 6.86, z), radial(angle, 10.3, z),
    ], .136, 6, 5));
    if (side === 1) spinning('SpokeInlay', 'gold', tube([
      radial(angle, 1.5, z + side * .094), radial(angle + .042, 3.85, z + side * .12),
      radial(angle + .047, 6.86, z + side * .12), radial(angle, 9.45, z + side * .087),
    ], .053, 6, 4));
  }
  const [x, y] = radial(angle, orbitRadius, 0);
  spinning('WheelJoints', 'roseGold', rod([x, y, -.86], [x, y, .90], .43, .43, 8));
  spinning('WheelJoints', 'milk', oval(.365, .365, .17, 9, 4), x, y, .90);
  const starAngle = angle + tau / 16;
  const [sx, sy] = radial(starAngle, 9.46, 0);
  spinning('StellarBridges', 'gold', rod(radial(starAngle, 8.62, .60), radial(starAngle, 10.33, .60), .090));
  spinning('StellarBridges', 'gold', rod(radial(starAngle, 10.32, -.60), radial(starAngle, 10.32, .60), .091));
  spinning('RimStars', 'gold', star(.53, .28, .135, .041, 1).rotateZ(starAngle - Math.PI / 2), sx, sy, .76);
}

function platform(cabin, pink) {
  const attach = (...args) => part(cabin, ...args);
  const collar = pink ? 'peach' : 'gold';
  const light = pink ? 'roseLight' : 'starlight';
  attach('PivotArm', 'gold', rod([0, 0, .72], [0, 0, cabinDepth], .15, .21, 8));
  attach('PivotCap', collar, oval(.285, .285, .29, 9, 4), 0, 0, cabinDepth);
  attach('PivotArm', 'cream', rod([0, -.05, cabinDepth], [0, -.82, cabinDepth], .149, .106, 6));
  attach('CabinBowl', collar, lathe([[0, -3.06], [.78, -3.06], [1.17, -2.94],
    [1.32, -2.75], [1.28, -2.59]], 18).scale(1.03, 1, .86), 0, 0, cabinDepth);
  attach('CabinFloor', 'cream', new T.CircleGeometry(1.28, 18).rotateX(-Math.PI / 2).scale(1.03, 1, .86), 0, -2.585, cabinDepth);
  attach('CabinLightBand', light, torus(1.288, .052, 22, 4).rotateX(-Math.PI / 2).scale(1.04, 1, .86), 0, -2.755, cabinDepth);
  attach('SeatBench', 'milk', box(1.58, .15, .60, .07), 0, -2.12, cabinDepth - .39);
  attach('SeatBack', pink ? 'peach' : 'gold', oval(.74, .255, .14, 10, 4), 0, -1.92, cabinDepth - .70);
  group(cabin, 'Seat', 0, -2.055, cabinDepth - .37);
  group(cabin, 'Lookout', 0, -1.19, cabinDepth + 1.19);
  return attach;
}

function lantern(cabin) {
  const attach = platform(cabin, false);
  const profile = [[1.25, -2.61], [1.49, -2.38], [1.58, -1.88],
    [1.53, -1.56], [1.38, -1.30], [1.13, -1.10], [.94, -.99]];
  // Leave a full open entrance across the front of the lantern.
  attach('LanternPaperGlass', 'amberGlass', lathe(profile, 16, .97, tau - 1.94).scale(1, 1, .74), 0, 0, cabinDepth);
  attach('LanternHat', 'gold', lathe([[0, -1.04], [.93, -1.04], [1.02, -.98], [.92, -.865],
    [.48, -.74], [0, -.69]], 15).scale(1, 1, .81), 0, 0, cabinDepth);
  attach('LanternHalo', 'starlight', torus(.91, .047, 20, 4).rotateX(-Math.PI / 2).scale(1, 1, .79), 0, -.96, cabinDepth);
  for (const angle of [.97, 2.02, Math.PI, 4.26, tau - .97]) {
    const ribs = profile.map(([r, y]) => [r * Math.sin(angle), y, .741 * r * Math.cos(angle)]);
    attach('LanternRibs', 'gold', tube(ribs, .053, 6, 4), 0, 0, cabinDepth);
  }
  attach('LanternMedallion', 'cream', star(.31, .16, .083, .04, 1), 0, -2.79, cabinDepth + 1.106);
}

function starCabin(cabin) {
  const attach = platform(cabin, true);
  const path = starPath(1.80, 1.17);
  const rear = cabinDepth - 1.01;
  attach('FrostedStar', 'peachGlass', new T.ShapeGeometry(path, 2), 0, -1.71, rear);
  const outline = path.getPoints(2).slice(0, -1).map(p => [p.x, p.y, 0]);
  attach('PeachStarFrame', 'peach', tube(outline, .12, 38, 5, true), 0, -1.71, rear);
  attach('PeachStarLight', 'roseLight', tube(outline.map(([x, y]) => [x * .97, y * .97, .12]),
    .034, 36, 4, true), 0, -1.71, rear);
  for (const side of [-1, 1]) {
    attach('StarGuardGlass', 'peachGlass', lathe([[1.21, -2.59], [1.34, -2.45], [1.41, -2.12], [1.35, -1.91]],
      5, side < 0 ? 3.51 : .92, 1.85).scale(1, 1, .77), 0, 0, cabinDepth);
    attach('StarGuardRail', 'peach', tube([[.98 * side, -2.00, .66], [1.39 * side, -1.91, -.10],
      [1.33 * side, -1.88, -.63], [1.50 * side, -1.35, -1.01]], .091, 6, 4), 0, 0, cabinDepth);
  }
  attach('StarCanopy', 'peach', star(.91, .62, .186, .105).rotateX(-Math.PI / 2).scale(1.03, 1, 1.18), 0, -.77, cabinDepth);
  attach('StarCanopyGlow', 'roseLight', star(.56, .34, .043, .044, 1).rotateX(-Math.PI / 2), 0, -.62, cabinDepth);
  attach('StarBadge', 'roseLight', star(.33, .147, .072, .052, 1), 0, -2.74, cabinDepth + 1.107);
}

for (let i = 0; i < 8; i++) {
  const angle = -Math.PI / 2 + i * tau / 8;
  const [x, y] = radial(angle, orbitRadius, 0);
  const cabin = group(root, `Cabin_${String(i + 1).padStart(2, '0')}`, Math.abs(x) < 1e-10 ? 0 : x, hubHeight + y);
  if (i % 2 === 0) lantern(cabin);
  else starCabin(cabin);
}

const counts = {};
for (const { parent, name, finish, shapes } of batches.values()) {
  const geo = mergeGeometries(shapes);
  const mesh = new T.Mesh(geo, materials[finish]);
  mesh.name = `${name}_${finish}`;
  parent.add(mesh);
  counts[parent.name] = (counts[parent.name] ?? 0) + geo.getAttribute('position').count / 3;
}
const triangles = Object.values(counts).reduce((a, b) => a + b, 0);
if (triangles < 15000 || triangles > 28000) throw new Error(`Triangle budget exceeded: ${triangles} (${JSON.stringify(counts)})`);
const glb = await new GLTFExporter().parseAsync(scene, { binary: true });
const output = fileURLToPath(new URL('../art/models/star_trail_ferris.glb', import.meta.url));
await writeFile(output, Buffer.from(glb));
console.log(JSON.stringify({ triangles, counts, output }));
