import { mkdir, readFile, writeFile } from "node:fs/promises";
import { dirname, resolve } from "node:path";
import { fileURLToPath, pathToFileURL } from "node:url";
import { parseArgs } from "node:util";

const { values } = parseArgs({ options: {
  "three-root": { type: "string" }, check: { type: "boolean" },
} });
if (!values["three-root"]) throw Error("Provide --three-root");
const load = path => import(pathToFileURL(resolve(values["three-root"], path)).href);
const T = await load("build/three.module.js");
const { GLTFExporter } = await load("examples/jsm/exporters/GLTFExporter.js");
const { RoundedBoxGeometry } = await load("examples/jsm/geometries/RoundedBoxGeometry.js");
const { mergeGeometries } = await load("examples/jsm/utils/BufferGeometryUtils.js");

globalThis.FileReader ??= class {
  async readAsArrayBuffer(blob) {
    this.result = await blob.arrayBuffer();
    this.onloadend?.();
  }
};

const scene = new T.Scene();
const root = new T.Group();
root.name = "wish_lantern_stage";
scene.add(root);
const v = (x, y, z) => new T.Vector3(x, y, z);
const finishes = {
  stone: ["#FFF0D7", 0, .93], apron: ["#E4C6AA", 0, .92],
  pale: ["#FAE2C0", 0, .91], inlay: ["#C18E5F", 0, .86],
  stroke: ["#E5B9A0", 0, .94], timber: ["#A86540", 0, .86],
  endgrain: ["#C68C5B", 0, .87], woodshade: ["#8A5240", 0, .88],
  bronze: ["#87583E", 0, .81], gilding: ["#C98E55", 0, .81],
  bronze_light: ["#F0BE7F", 0, .84], enamel: ["#704174", 0, .77],
  lilac: ["#AA76A6", 0, .81], pink: ["#D5A2B4", 0, .84],
  paper: ["#FFCF85", .59, .92], paper_rib: ["#EAA15C", .13, .91],
  gemstone: ["#FFDE83", .76, .80], gem_shine: ["#FFF2C8", .90, .84],
};
const materials = Object.fromEntries(Object.entries(finishes).map(([name, [hex, glow, roughness]]) => [
  name, new T.MeshStandardMaterial({
    name, color: hex, vertexColors: true, roughness, metalness: 0,
    emissive: new T.Color(hex), emissiveIntensity: glow,
  }),
]));

const batches = new Map();
function group(parent, name) {
  const node = new T.Group();
  node.name = name;
  parent.add(node);
  return node;
}
function add(parent, finish, geometry, x = 0, y = 0, z = 0) {
  geometry.translate(x, y, z);
  geometry = geometry.index ? geometry.toNonIndexed() : geometry;
  geometry.deleteAttribute("uv");
  const position = geometry.attributes.position;
  const normal = geometry.attributes.normal;
  const colors = new Float32Array(position.count * 3);
  for (let i = 0; i < position.count; i++) {
    const px = position.getX(i);
    const py = position.getY(i);
    const pz = position.getZ(i);
    const stroke = Math.sin(px * 2.17 + pz * 1.67 + py * 4.1)
      + .55 * Math.sin(pz * 8.0 - px * 1.63 + py * 9.7);
    const light = .946 + .036 * normal.getY(i) + .014 * stroke;
    colors.set([Math.min(1, light + .018), Math.min(1, light), light - .019], i * 3);
  }
  geometry.setAttribute("color", new T.BufferAttribute(colors, 3));

  // Match the handedness of the existing editor imports.
  geometry.scale(-1, 1, 1);
  for (const attribute of Object.values(geometry.attributes)) {
    const a = attribute.array;
    for (let i = 0; i < a.length; i += 9) {
      for (let axis = 0; axis < 3; axis++) {
        [a[i + 3 + axis], a[i + 6 + axis]] = [a[i + 6 + axis], a[i + 3 + axis]];
      }
    }
  }
  if (!batches.has(parent)) batches.set(parent, new Map());
  const batch = batches.get(parent);
  if (!batch.has(finish)) batch.set(finish, []);
  batch.get(finish).push(geometry);
}

function slab(shape, height, bevel, segments) {
  return new T.ExtrudeGeometry(shape, {
    depth: height, bevelSize: bevel, bevelThickness: bevel, bevelSegments: segments,
    curveSegments: 12,
  }).rotateX(-Math.PI / 2);
}

function terraceShape(width, depth) {
  const shape = new T.Shape();
  shape.moveTo(-.88 * width, 0);
  shape.quadraticCurveTo(-width, 0, -width, -.15 * depth);
  shape.bezierCurveTo(-width, -.58 * depth, -.55 * width, -depth, 0, -depth);
  shape.bezierCurveTo(.55 * width, -depth, width, -.58 * depth, width, -.15 * depth);
  shape.quadraticCurveTo(width, 0, .88 * width, 0);
  shape.lineTo(-.88 * width, 0);
  return shape;
}

function star(radius, depth, bevel, spin = 0) {
  const path = new T.Shape();
  const corners = Array.from({ length: 10 }, (_, i) => {
    const angle = Math.PI / 2 + spin + i * Math.PI / 5;
    const r = radius * (i % 2 === 0 ? 1 : .56);
    return new T.Vector2(r * Math.cos(angle), r * Math.sin(angle));
  });
  path.setFromPoints(corners);
  path.closePath();
  return new T.ExtrudeGeometry(path, { depth, bevelSize: bevel, bevelThickness: bevel, bevelSegments: 2 });
}

const oval = (x, y, z, slices = 14, rings = 8) =>
  new T.SphereGeometry(1, slices, rings).scale(x, y, z);
const box = (width, height, depth, radius) => new RoundedBoxGeometry(width, height, depth, 1, radius);
const lathe = (profile, segments = 22) =>
  new T.LatheGeometry(profile.map(([r, y]) => new T.Vector2(r, y)), segments);
const ring = (radius, thickness, segments = 36, sides = 7) =>
  new T.TorusGeometry(radius, thickness, sides, segments).rotateX(Math.PI / 2);
const tube = (points, radius, segments, sides = 7) =>
  new T.TubeGeometry(new T.CatmullRomCurve3(points), segments, radius, sides, false);

const terrace = group(root, "wish_terrace");
const trim = group(root, "wish_terrace_inlay");
const rail = group(root, "wish_guardrail");
const pillar = group(root, "wish_star_pillar");
const floor = .24;
add(terrace, "apron", slab(terraceShape(6.04, 7.32), .141, .074, 2), 0, .009, -2.49);
add(terrace, "stone", slab(terraceShape(5.97, 7.28), .060, .053, 3), 0, .127, -2.46);
add(terrace, "pale", box(4.85, .106, .90, .050), 0, .054, -2.76);
add(terrace, "stone", box(4.57, .076, .69, .037), 0, .144, -2.68);

const guide = .249;
const flatStar = (radius, spin = 0) => star(radius, .007, .010, spin).rotateX(-Math.PI / 2);
add(trim, "inlay", ring(1.24, .019, 45, 5), 0, guide, -.55);
add(trim, "stroke", ring(1.085, .013, 40, 5), 0, guide, -.55);
add(trim, "inlay", flatStar(.525), 0, guide, -.55);
for (const side of [-1, 1]) {
  const flourish = [v(.56, guide,-1.50), v(1.64, guide,-1.66), v(2.68, guide,-1.12),
    v(3.23, guide,-.42), v(3.03, guide,-.03), v(2.70, guide,-.10), v(2.80, guide,-.28)]
    .map(point => { point.x *= side; return point; });
  add(trim, "stroke", tube(flourish, .024, 25, 5));
  for (const [x, z, r] of [[1.61,-1.15,.15], [2.20,-.53,.09], [3.63,-.15,.16], [2.90,1.33,.115]]) {
    add(trim, "inlay", flatStar(r, side * .20), side * x, guide, z);
  }
}

const edge = angle => [5.70 * Math.cos(angle), -1.59 + 6.18 * Math.sin(angle)];
const railArc = Array.from({ length: 17 }, (_, i) => edge(Math.PI * i / 16));
for (const [height, radius, finish] of [[.53,.071,"woodshade"], [1.24,.131,"timber"]]) {
  add(rail, finish, tube(railArc.map(([x,z]) => v(x, floor + height, z)), radius, 38, 7));
}
const posts = [[5.31,-2.13], ...Array.from({ length: 9 }, (_, i) => edge(Math.PI * i / 8)), [-5.31,-2.13]];
for (const [i, [x, z]] of posts.entries()) {
  add(rail, "timber", lathe([
    [.01,0],[.185,0],[.212,.065],[.177,.18],[.139,.25],[.127,1.04],[.169,1.15],[.156,1.25],[.01,1.26],
  ], 10), x, floor, z);
  add(rail, "endgrain", oval(.212,.115,.212,11,5), x, floor + 1.28, z);
  if (i === 0 || i === posts.length - 1) continue;
  const angle = (i - 1) * Math.PI / 8;
  const dx = -.28 * Math.cos(angle);
  const dz = -.28 * Math.sin(angle);
  add(rail, "gilding", tube([v(x,floor + 1.28,z),v(x+dx,floor+1.30,z+dz),v(x+dx,floor+1.09,z+dz)], .033, 6, 6));
  add(rail, "paper", oval(.186,.214,.186,12,7), x+dx, floor + .89, z+dz);
  for (const height of [.691, 1.078]) {
    add(rail, "bronze", new T.CylinderGeometry(.085,.098,.066,12), x+dx, floor+height, z+dz);
  }
  add(rail, "paper_rib", ring(.171,.012,13,5), x+dx, floor+.89, z+dz);
}

const pillarZ = 1.94;
add(pillar, "apron", lathe([[0,0],[.984,0],[1.075,.058],[1.068,.128],[.978,.194],[0,.194]], 33), 0, floor, pillarZ);
add(pillar, "bronze", lathe([
  [0,0],[.875,0],[.933,.048],[.938,.134],[.832,.212],[.760,.219],[.744,.340],[.779,.430],
  [.843,.489],[.867,.599],[.781,.694],[.665,.714],[.650,.80],[0,.80],
], 30), 0, floor + .13, pillarZ);
for (const [y, radius, thickness] of [[.22,.912,.041],[.545,.806,.048], [.80,.705,.042]]) {
  add(pillar, "gilding", ring(radius, thickness, 34, 6), 0, floor+y, pillarZ);
}

// A broad bronze rim cups the frosted plum-glaze face of the star column.
add(pillar, "bronze", oval(1.175,1.39,.733,24,13), 0, 2.044, pillarZ);
add(pillar, "gilding", oval(1.104,1.292,.50,23,13), 0, 2.087, pillarZ-.35);
add(pillar, "enamel", oval(1.030,1.199,.315,26,14), 0, 2.087, pillarZ-.655);

const faceZ = (x, y) => pillarZ - .655 - .315 * Math.sqrt(Math.max(0,
  1 - (x / 1.03) ** 2 - ((y - 2.087) / 1.199) ** 2));
for (const side of [-1, 1]) {
  const work = [[.68,1.20],[.89,1.43],[.973,1.81],[1.02,2.20],[.92,2.60],[.77,2.84],[.64,2.92]];
  add(pillar, "bronze_light", tube(work.map(([x,y]) => v(side*x, y, faceZ(x,y)-.003)), .030, 19, 6));
  add(pillar, "lilac", oval(.17,.32,.036,12,7).rotateZ(.63*side),
    side*.69, 1.39, faceZ(.69,1.39));
}

const layout = [
  [-.647,1.755,.125], [-.355,1.586,.129], [0,1.513,.143], [.355,1.586,.129], [.647,1.755,.125],
  [-.733,2.300,.143], [-.402,2.491,.151], [0,2.564,.179], [.402,2.491,.151], [.733,2.300,.143],
];
for (const [i, [x,y,r]] of layout.entries()) {
  const angle = -.20 * x;
  const z = faceZ(x,y);
  const gem = group(pillar, "wish_gem_" + String(i + 1).padStart(2,"0"));
  add(gem, "gilding", star(r * 1.18,.027,.019,angle).rotateY(Math.PI),x,y,z-.006);
  add(gem, "gemstone", star(r,.032,.015,angle).rotateY(Math.PI),x,y,z-.049);
  // The tiny soft facets read as hand-painted highlights at close range.
  add(gem, "gem_shine", oval(r*.255,r*.112,.010,9,5).rotateZ(-.34),x-r*.11,y+r*.245,z-.092);
}

add(pillar, "gilding", lathe([[0,0],[.235,0],[.298,.083],[.249,.173],[.140,.212],[0,.212]], 18),
  0,3.238,pillarZ-.02);
const crescent = new T.Shape();
crescent.moveTo(.278,.061);
crescent.bezierCurveTo(.078,-.088,.035,.261,.235,.336);
crescent.bezierCurveTo(-.091,.432,-.269,.139,-.173,-.084);
crescent.bezierCurveTo(-.074,-.288,.218,-.200,.278,.061);
add(pillar, "bronze_light", new T.ExtrudeGeometry(crescent,{
  depth:.102,bevelSize:.032,bevelThickness:.042,bevelSegments:2,curveSegments:10,
}).rotateY(Math.PI), 0,3.631,pillarZ);
add(pillar, "pink", oval(.065,.060,.043,10,6), 0,3.39,pillarZ-.117);

let triangles = 0;
for (const [parent, batch] of batches) {
  for (const [finish, pieces] of batch) {
    const geometry = mergeGeometries(pieces);
    geometry.computeBoundingBox();
    triangles += geometry.attributes.position.count / 3;
    const mesh = new T.Mesh(geometry, materials[finish]);
    mesh.name = parent.name + "_" + finish;
    parent.add(mesh);
  }
}
if (triangles < 12000 || triangles > 22000) throw Error("Wish stage has " + triangles + " triangles");
root.userData = { triangles, gems: layout.length, floor_height_m: floor };
const out = fileURLToPath(new URL("../art/models/wish_lantern_stage.glb", import.meta.url));
const glb = Buffer.from(await new GLTFExporter().parseAsync(scene, { binary: true }));
if (values.check) {
  if (!glb.equals(await readFile(out))) throw Error("Generated GLB differs from the model on disk");
} else {
  await mkdir(dirname(out), { recursive: true });
  await writeFile(out, glb);
}
process.stdout.write(JSON.stringify({ out, triangles, gems: layout.length, bytes: glb.byteLength }) + "\n");
