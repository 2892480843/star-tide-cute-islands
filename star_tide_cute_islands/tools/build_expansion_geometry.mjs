import { mkdir, writeFile } from "node:fs/promises";
import { join, resolve } from "node:path";
import { pathToFileURL } from "node:url";
import { parseArgs } from "node:util";

const { values } = parseArgs({ options: { "three-root": { type: "string" }, out: { type: "string" } } });
if (!values["three-root"] || !values.out) throw new Error("Provide --three-root and --out.");
const load = (file) => import(pathToFileURL(resolve(values["three-root"], file)));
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
const out = resolve(values.out);
await mkdir(out, { recursive: true });

// Model import reflects GLB X into Unity scene X.
const vertex = ([x, y, z]) => new T.Vector3(-x, y, z);
const paint = (name, color, glow = 0, opacity = 1) => new T.MeshStandardMaterial({
  name, color, roughness: .82, emissive: new T.Color(color).multiplyScalar(glow),
  transparent: opacity < 1, opacity, side: opacity < 1 ? T.DoubleSide : T.FrontSide,
});
const cream = paint("Vanilla icing", "#FFF3DA");
const apricot = paint("Peach glaze", "#EDA7BA");
const lilac = paint("Lilac sediment", "#8B7BAA");
const blueberry = paint("Blueberry sediment", "#656C9F");
const sage = paint("Pale clover", "#B9DBB1");
const lawn = paint("Cloud meadow", "#B8C9EC");
const honey = paint("Amber inlay", "#FFD78A", .46);
const ice = paint("Icy mint inlay", "#9DE7E3", .35);
const violet = paint("Violet face", "#7779AF");
const water = paint("Mist cascade", "#A9EDFE", .36, .56);
const blueRock = paint("Crystal cave rock", "#5E6293");

function add(root, name, geometry, material, position) {
  const mesh = new T.Mesh(geometry, material);
  mesh.name = name;
  if (position) mesh.position.copy(vertex(position));
  root.add(mesh);
  return mesh;
}

function lathe(profile, rx, rz) {
  return new T.LatheGeometry(profile.map(([radius, y]) => new T.Vector2(radius, y)), 48).scale(rx, 1, rz);
}

function disc(root, name, center, rx, rz, top, material) {
  return add(root, name, lathe([[0,top-.40],[.94,top-.40],[1,top-.14],[.96,top],[0,top]], rx, rz), material, center);
}

function island(name, rx, rz, depth, surface, edge) {
  const root = new T.Group();
  root.name = name;
  add(root, `walk_${name}`, lathe([[0,-1.8],[.95,-1.8],[1,-.62],[.98,-.18],[.94,0],[0,0]], rx, rz), surface);
  add(root, "rock_body", lathe([[0,-depth],[.22,-depth+.5],[.49,-depth*.70],[.76,-5.8],
    [.945,-2.7],[.972,-1.55],[0,-1.52]], rx, rz), edge);
  add(root, "icing_stratum", lathe([[.78,-6.25],[.82,-5.89],[.875,-4.72],[.857,-4.64]], rx, rz), cream);
  add(root, "pearl_stratum", lathe([[.895,-4],[.93,-3.45],[.951,-2.98],[.928,-2.92]], rx, rz), apricot);
  return root;
}

function ramp(root, name, from, to, width, material) {
  const a = vertex(from), b = vertex(to);
  const along = b.clone().sub(a);
  const side = new T.Vector3(-along.z, 0, along.x).normalize().multiplyScalar(width / 2);
  const top = [a.clone().sub(side), a.clone().add(side), b.clone().add(side), b.clone().sub(side)];
  const points = top.concat(top.map(p => p.clone().add(new T.Vector3(0, -.40, 0))));
  const g = new T.BufferGeometry();
  g.setAttribute("position", new T.Float32BufferAttribute(points.flatMap(p => p.toArray()), 3));
  g.setIndex([0,1,2,0,2,3,4,6,5,4,7,6,0,5,1,0,4,5,1,6,2,1,5,6,2,7,3,2,6,7,3,4,0,3,7,4]);
  g.computeVertexNormals();
  add(root, name, g, material);
}

const waypoints = [
  [15,.88,-20],[15,.88,-23],[15,.88,-25.95],[12,3,-32],[1,11,-36],[-13,16,-31],[-27,13,-21],
  [-30,7,-9],[-27,4,3],[-26,9,17],[-18,12,26],[-3,17,32],[16,12,28],[27,7,18],
  [30,9,3],[25,5,-8],[19,2.2,-11],[15,.88,-14.05],[15,.88,-17],
];
const carnival = island("carnival", 43, 41, 16, lawn, lilac);
disc(carnival, "piano_plaza", [-17,0,11], 8, 5.7, .018, cream);
disc(carnival, "bumper_arena_paving", [17,0,14], 10.6, 10.2, .02, violet);
disc(carnival, "welcome_paving", [0,0,0], 6.2, 5.6, .014, cream);
const course = new T.CatmullRomCurve3(waypoints.map(vertex), true);
class OffsetRail extends T.Curve {
  constructor(offset) { super(); this.offset = offset; }
  getPoint(t, target = new T.Vector3()) {
    const tangent = course.getTangent(t);
    const side = new T.Vector3(-tangent.z, 0, tangent.x).normalize();
    return target.copy(course.getPoint(t)).addScaledVector(side, this.offset);
  }
}
for (const [side, offset, color] of [["west",-.40,honey],["east",.40,ice]]) {
  add(carnival, `coaster_rail_${side}`, new T.TubeGeometry(new OffsetRail(offset), 230, .10, 6, true), color);
}
const ties = [], posts = [];
for (let index = 0; index < 102; index++) {
  const t = index / 102, p = course.getPointAt(t), d = course.getTangentAt(t);
  ties.push(new T.BoxGeometry(1.16,.084,.17).rotateY(Math.atan2(d.x, d.z)).translate(p.x,p.y-.12,p.z));
  if (index % 5 === 0 && p.y > 2.3 && (p.x/39)**2+(p.z/37)**2 < 1) {
    posts.push(new T.CylinderGeometry(.18,.30,p.y-.11,8).translate(p.x,(p.y-.11)/2,p.z));
  }
}
add(carnival,"coaster_sugar_sleepers",mergeGeometries(ties),cream);
add(carnival,"coaster_supports",mergeGeometries(posts),apricot);

const farm = island("pet_farm", 45, 41, 15, sage, blueberry);
disc(farm,"farm_welcome_paving",[0,0,0],6.3,5.3,.014,cream);
disc(farm,"farm_dessert_paving",[0,0,21],7.5,6.2,.017,cream);
disc(farm,"farm_burrow_paving",[18,0,14],7.8,10.0,.015,lawn);
disc(farm,"farm_garden_paving",[-18,0,1.5],10.7,9.4,.015,cream);

const cave = new T.Group();
cave.name = "star_sea_cavern";
ramp(cave,"walk_cave_descent",[27.06,-.04,36.08],[33,-4.35,44],4.4,violet);
disc(cave,"walk_cave_floor",[36,-4.35,52],9.7,12.2,0,blueRock);
add(cave,"cave_floating_ledge",lathe([[0,-5.4],[.50,-4.8],[.82,-2.6],[.96,-.5],[0,-.10]],9.9,12.2),blueberry,[36,-4.8,52]);
const wall = [];
for (let i = 0; i < 12; i++) {
  const angle = (.03 + .59 * i / 11) * Math.PI * 2;
  const x = 36 + 8.2 * Math.cos(angle), z = 52 + 10.6 * Math.sin(angle);
  wall.push(new T.DodecahedronGeometry(1, 0).scale(2.66, 3.2 + .78*Math.sin(i*1.8), 2.7)
    .rotateY(i*.6).translate(-x,-1.8,z));
}
add(cave,"crystal_cave_shadow_wall",mergeGeometries(wall),blueRock);
const stream = vertex([31,3.1,42]);
const cascade = new T.PlaneGeometry(6.3,8.2,6,6);
for (let i = 0; i < cascade.attributes.position.count; i++) {
  const u = cascade.attributes.position.getX(i), v = cascade.attributes.position.getY(i);
  cascade.attributes.position.setZ(i,.17*Math.sin(u*3+v));
}
cascade.computeVertexNormals();
add(cave,"cave_waterfall",cascade,water).position.set(stream.x,stream.y-2.5,stream.z);
disc(cave,"waterfall_blue_mist",[31,-4.25,43],3.35,2.7,.025,water);

function dock(name, from, deck, tint) {
  const root = new T.Group();
  root.name = name;
  const approach = [deck[0]-3.2, deck[1], deck[2]];
  ramp(root,"walk_boarding_ramp",from,approach,4.1,violet);
  disc(root,"walk_boarding_deck",deck,4.7,4.2,0,tint);
  for (const [x,z] of [[2.5,2.45],[-2.5,-2.45],[2.5,-2.45],[-2.5,2.45]]) {
    add(root,"boarding_pedestal",new RoundedBoxGeometry(.7,deck[1],.7,1,.18),apricot,[deck[0]+x,deck[1]/2-.12,deck[2]+z]);
  }
  return root;
}
const mainDock = dock("main_balloon_platform",[34,0,-14],[44,3.2,-14],cream);
const northDock = dock("north_balloon_platform",[-31,0,-20],[-21,3.2,-20],ice);

await Promise.all(Object.entries({ carnival_ground: carnival, farm_ground: farm, south_cavern: cave,
  main_balloon_platform: mainDock, north_balloon_platform: northDock }).map(async ([id, root]) => {
  const scene = new T.Scene();
  scene.add(root);
  const binary = await new GLTFExporter().parseAsync(scene, { binary: true });
  await writeFile(join(out, `${id}.glb`), Buffer.from(binary));
}));
await writeFile(join(out,"coaster_waypoints.json"), JSON.stringify(waypoints,null,2) + "\n");
