import { mkdir, readFile, writeFile } from "node:fs/promises";
import { dirname, resolve } from "node:path";
import { fileURLToPath, pathToFileURL } from "node:url";
import { parseArgs } from "node:util";

const { values } = parseArgs({
  options: { "three-root": { type: "string" }, check: { type: "boolean" } },
});
if (!values["three-root"]) throw new Error("Provide --three-root pointing to the local Three.js package.");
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

const doorHeight = 4.72;
const passageHalfWidth = 2.08;
const roofHalfWidth = 4.64;
const roofHalfDepth = 1.42;
const scene = new T.Scene();
const gate = new T.Group();
gate.name = "cotton_cloud_gate";
scene.add(gate);
const sections = new Map();
const materials = {};
function paint(name, color, emission, strength = 0) {
  materials[name] = new T.MeshStandardMaterial({
    name, color, roughness: 0.83, metalness: 0,
    emissive: new T.Color(emission ?? 0x000000).multiplyScalar(strength),
  });
}
paint("cream_stone", "#FFF1DF");
paint("caramel_wood", "#8C583A");
paint("wood_edge", "#A16A45");
paint("celadon_tile", "#55CDD0");
paint("celadon_trim", "#96E7E8");
paint("celadon_underside", "#428C9E");
paint("cat_cream", "#FFF8EE");
paint("cloud_peach", "#FF9EB5");
paint("smile", "#6C473E");
paint("amber_paper", "#FFC35C", "#FFAA34", 0.70);
paint("star_gold", "#FFEAB0", "#FFD15C", 0.35);

const v = (x, y, z) => new T.Vector3(x, y, z);
const roundBox = (x, y, z, radius) => new RoundedBoxGeometry(x, y, z, 1, radius);
const ball = (x, y, z, sides = 16, rings = 10) => new T.SphereGeometry(1, sides, rings).scale(x, y, z);
const lathe = (profile, segments = 24) => new T.LatheGeometry(
  profile.map(([radius, y]) => new T.Vector2(radius, y)), segments,
);
const tube = (points, radius, sections = 12, sides = 7) => new T.TubeGeometry(
  points.length === 2 ? new T.LineCurve3(...points) : new T.CatmullRomCurve3(points),
  sections, radius, sides, false,
);
function part(section, finish, input, x = 0, y = 0, z = 0) {
  const key = `${section}/${finish}`;
  if (!sections.has(key)) sections.set(key, { section, finish, pieces: [] });
  const geometry = input.index ? input.toNonIndexed() : input;
  geometry.deleteAttribute("uv");
  geometry.translate(x, y, z);

  // The editor imports glTF with an X mirror. Bake its inverse while preserving outward winding.
  geometry.scale(-1, 1, 1);
  for (const name of ["position", "normal"]) {
    const array = geometry.attributes[name].array;
    for (let i = 0; i < array.length; i += 9) {
      for (let axis = 0; axis < 3; axis++) {
        const second = i + 3 + axis;
        const third = i + 6 + axis;
        [array[second], array[third]] = [array[third], array[second]];
      }
    }
  }
  sections.get(key).pieces.push(geometry);
}

for (const side of [-1, 1]) {
  const name = side < 0 ? "left" : "right";
  const x = side * 3.22;
  part("stone_foot_" + name, "cream_stone", lathe([
    [0, 0], [.69, 0], [.85, .055], [.91, .14], [.91, .23], [.86, .31],
    [.70, .38], [.68, .48], [.59, .57], [0, .57],
  ], 28), x);
  part("pillar_" + name, "caramel_wood", lathe([
    [0, .5], [.55, .5], [.59, .58], [.59, .77], [.52, .92], [.49, 1.2],
    [.45, 2.39], [.43, 3.55], [.46, 4.47], [.54, 4.66], [.59, 4.79],
    [.55, 4.94], [0, 4.94],
  ], 24), x);
  for (const y of [.82, 4.55]) {
    part("pillar_collars", "wood_edge",
      new T.TorusGeometry(y > 4 ? .48 : .55, .074, 6, 24).rotateX(Math.PI / 2), x, y);
  }
  const bracket = [v(x, 4.34, 0), v(x - side * .27, 4.66, 0), v(x - side * .66, 4.80, 0)];
  part("eave_brackets", "wood_edge", tube(bracket, .15, 10));
}
part("lintel", "caramel_wood", roundBox(8.62, .52, 1.16, .15), 0, doorHeight + .26, 0);
part("beam_molding", "wood_edge", roundBox(8.84, .21, 1.26, .10), 0, 5.27, 0);
part("beam_molding", "celadon_underside", roundBox(8.92, .20, 1.86, .095), 0, 5.42, 0);

function roof(x, z) {
  const edge = Math.abs(x) / roofHalfWidth;
  const slope = Math.abs(z) / roofHalfDepth;
  return 6.17 - .62 * slope ** .72 + .44 * edge ** 4 + .15 * edge ** 7 * slope;
}
const roofBody = new T.BoxGeometry(2 * roofHalfWidth, .19, 2 * roofHalfDepth, 24, 1, 8);
const roofVertices = roofBody.attributes.position;
for (let i = 0; i < roofVertices.count; i++) {
  roofVertices.setY(i, roofVertices.getY(i) + roof(roofVertices.getX(i), roofVertices.getZ(i)));
}
roofBody.computeVertexNormals();
part("roof_shell", "celadon_tile", roofBody);

for (const side of [-1, 1]) {
  for (let index = 0; index < 15; index++) {
    const x = (index - 7) * .60;
    const points = [0.04, .32, .68, .94].map(fraction => {
      const z = side * fraction * roofHalfDepth;
      return v(x, roof(x, z) + .10, z);
    });
    part("thick_roof_tiles", "celadon_tile", tube(points, .145, 6, 7));
    const tip = points.at(-1);
    part("thick_roof_tiles", "celadon_tile", ball(.166,.166,.166,6,4), tip.x,tip.y,tip.z);
  }
  for (const fraction of [.39, .73, 1]) {
    const z = side * fraction * roofHalfDepth;
    const pts = [-1,-.8,-.5,0,.5,.8,1].map(f => v(f*roofHalfWidth, roof(f*roofHalfWidth,z)+.07, z));
    const lip = fraction === 1;
    part("eave_edges", "celadon_trim", tube(pts, lip ? .13 : .043, lip ? 24 : 20, lip ? 7 : 6));
  }
  for (const x of [-roofHalfWidth, roofHalfWidth]) {
    const zs = [0, .35, .78, 1.13, 1.48].map(z => side * z);
    part("swept_corners", "celadon_trim", tube(zs.map(z => v(x, roof(x,z)+.09, z)), .115, 12, 8));
    part("roof_end_beads", "star_gold", ball(.12,.12,.12,10,7), x, roof(x,1.42)+.16, side*1.44);
  }
}
part("roof_ridge", "celadon_trim", tube([-4.65,-3.4,-1.9,0,1.9,3.4,4.65]
  .map(x => v(x, roof(x, 0) + .12, 0)), .15, 28, 8));
for (const x of [-4.65, 4.65]) {
  part("roof_ridge", "celadon_trim", ball(.168,.168,.168,6,4), x,roof(x,0)+.12,0);
}

function cloud(section, x, y, z, scale) {
  part(section, "cloud_peach", ball(.25*scale,.113*scale,.09*scale,12,7), x,y,z);
  part(section, "cloud_peach", ball(.132*scale,.14*scale,.09*scale,12,7), x-.074*scale,y+.062*scale,z);
  part(section, "cloud_peach", ball(.105*scale,.119*scale,.075*scale,12,7), x+.095*scale,y+.044*scale,z);
}
for (const side of [-1, 1]) {
  for (const [index, spec] of [[2.66, 4.27, .34], [3.50, 4.11, .41], [4.33, 4.41, .29]].entries()) {
    const [baseX, y, s] = spec;
    const x = baseX * side;
    const z = -1.19;
    const lantern = ball(s, s * 1.01, s, 20, 8);
    const vertices = lantern.attributes.position;
    for (let i = 0; i < vertices.count; i++) {
      const px = vertices.getX(i);
      const pz = vertices.getZ(i);
      const edge = 1 + .037 * Math.cos(10 * Math.atan2(pz, px));
      vertices.setX(i, px * edge);
      vertices.setZ(i, pz * edge);
    }
    lantern.computeVertexNormals();
    part("hanging_globes", "amber_paper", lantern, x, y, z);
    part("hanging_caps", "wood_edge", lathe([[0,-.035],[s*.46,-.035],[s*.56,0],[s*.48,.043],[0,.043]],12), x,y+s*.87,z);
    part("hanging_caps", "wood_edge", lathe([[0,-.026],[s*.42,-.026],[s*.48,0],[s*.44,.032],[0,.032]],12), x,y-s*.88,z);
    part("hanging_cords", "star_gold", tube([v(x,y+s*.93,z),v(x,roof(x,z)-.01,z)], .023, 1, 6));
    part("hanging_cords", "cloud_peach", tube([v(x,y-s*.93,z),v(x,y-s*1.37,z)], .033, 1, 7));
    if (index !== 1) {
      const charmX = side * (baseX + (index === 0 ? .40 : -.35));
      const charmY = y + .49;
      const charmZ = z + .07;
      cloud("peach_cloud_charms", charmX, charmY, charmZ, .85);
      part("hanging_cords", "star_gold",
        tube([v(charmX,charmY+.135,charmZ),v(charmX,roof(charmX,charmZ),charmZ)], .018, 1, 6));
    }
  }
}

part("cat_seat_base", "cream_stone", roundBox(1.72,.85,1.23,.23), 0,5.865,-.51);
part("cat_seat", "star_gold", lathe([[0,0],[1.18,0],[1.29,.056],[1.31,.106],[1.17,.174],[0,.174]],30),
  0, 6.26, -.51);
part("cat_body", "cat_cream", ball(1.10,.75,.75,23,13), 0, 7.02, -.49);
const head = { y: 7.59, z: -.64, xRadius: 1.18, yRadius: .88, zRadius: .83 };
part("cat_head", "cat_cream", ball(head.xRadius,head.yRadius,head.zRadius,26,16), 0,head.y,head.z);
function headSurface(x, y, relief = 0) {
  const depth = Math.sqrt(1 - (x/head.xRadius)**2 - ((y-head.y)/head.yRadius)**2);
  return v(x, y, head.z - head.zRadius * depth - relief);
}
function roundedEar() {
  const s = new T.Shape();
  s.moveTo(-.34,-.16);
  s.bezierCurveTo(-.43,-.01,-.21,.52,0,.55);
  s.bezierCurveTo(.21,.52,.43,-.01,.34,-.16);
  s.bezierCurveTo(.20,-.24,-.20,-.24,-.34,-.16);
  return new T.ExtrudeGeometry(s, {
    depth:.21, steps:1, curveSegments:7, bevelEnabled:true, bevelSegments:2, bevelSize:.074, bevelThickness:.068,
  }).translate(0,0,-.11).scale(1,.78,1);
}
for (const side of [-1, 1]) {
  const earAngle = side * -.19;
  part("cat_ears", "cat_cream", roundedEar().rotateZ(earAngle), side*.73,8.23,-.49);
  part("cat_ear_insets", "cloud_peach", ball(.162,.148,.038,13,8).rotateZ(earAngle), side*.765,8.385,-.638);
  part("cat_paws", "cat_cream", ball(.36,.235,.32,16,10), side*.42,6.56,-1.015);
  const eye = [-1,-.5,0,.5,1].map(t => headSurface(side*.42+t*.18, 7.57+.105*(1-t*t), .023));
  part("cat_expression", "smile", tube(eye, .034, 12, 7));
  const cheek = headSurface(side*.695,7.40,.015);
  part("cat_blush", "cloud_peach", ball(.149,.071,.033,13,8).rotateY(side*.40), cheek.x,cheek.y,cheek.z);
  const smile = [[0,7.405],[.08,7.305],[.165,7.294],[.233,7.338]]
    .map(([x,y])=>headSurface(x*side,y,.024));
  part("cat_expression", "smile", tube(smile,.026,10,7));
}
const nose = headSurface(0,7.437,.034);
part("cat_nose", "cloud_peach", ball(.081,.055,.038,12,8), nose.x,nose.y,nose.z);
part("cat_tail", "cat_cream", tube([v(.74,6.77,.02),v(1.28,6.75,.22),v(1.51,7.01,.24),
  v(1.43,7.37,.18),v(1.21,7.48,.095)], .16, 20, 9));
part("cat_tail", "cat_cream", ball(.162,.162,.162,13,8), 1.21,7.48,.095);

function foreheadStar() {
  const points = Array.from({length: 10}, (_, i) => {
    const a = Math.PI / 2 - i * Math.PI / 5;
    const r = i % 2 === 0 ? .18 : .083;
    return new T.Vector2(Math.cos(a) * r, Math.sin(a) * r);
  });
  const shape = new T.Shape(points);
  shape.closePath();
  return new T.ExtrudeGeometry(shape, {
    depth:.025, steps:1, bevelEnabled:true, bevelSize:.022, bevelThickness:.016, bevelSegments:2,
  }).rotateX(-.23);
}
const star = headSurface(0,8.015,.047);
part("forehead_star", "star_gold", foreheadStar(), star.x,star.y,star.z);

let triangles = 0;
for (const { section, finish, pieces } of sections.values()) {
  const geometry = mergeGeometries(pieces);
  triangles += geometry.attributes.position.count / 3;
  const mesh = new T.Mesh(geometry, materials[finish]);
  mesh.name = section;
  gate.add(mesh);
}

if (triangles < 12000 || triangles > 22000) throw new Error(`Gate triangle budget exceeded: ${triangles}`);
scene.updateMatrixWorld(true);
const bound = new T.Box3().setFromObject(gate);
const rays = new T.Raycaster(v(0, .001, 0), v(0, 1, 0));
const clearance = rays.intersectObject(gate, true)[0]?.point.y;
if (!Number.isFinite(clearance) || Math.abs(clearance-doorHeight) > .004 || Math.abs(bound.min.y) > .002) {
  throw new Error("Unexpected lintel height or base pivot");
}
for (const x of [-passageHalfWidth, -1, 0, 1, passageHalfWidth]) {
  for (const y of [.1, 1.65, 3.96, 4.69]) {
    rays.set(v(x,y,-3),v(0,0,1));
    rays.far = 6;
    if (rays.intersectObject(gate,true).length) throw new Error(`Passage blocked at x=${x}, y=${y}`);
  }
}

const output = fileURLToPath(new URL("../art/models/cotton_cloud_gate.glb", import.meta.url));
const bytes = Buffer.from(await new GLTFExporter().parseAsync(scene, { binary:true }));
if (values.check) {
  if (!bytes.equals(await readFile(output))) throw new Error("Cotton cloud gate GLB is stale.");
} else {
  await mkdir(dirname(output), { recursive:true });
  await writeFile(output, bytes);
}
console.log(JSON.stringify({
  triangles, meshCount:gate.children.length,
  bounds_m:bound.getSize(v(0,0,0)).toArray().map(axis=>Number(axis.toFixed(3))),
  clear_height_m:Number(clearance.toFixed(3)), clear_width_m:passageHalfWidth*2,
}));
