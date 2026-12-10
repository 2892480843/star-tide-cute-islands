import { mkdir, readFile, writeFile } from "node:fs/promises";
import { dirname, resolve } from "node:path";
import { fileURLToPath, pathToFileURL } from "node:url";
import { parseArgs } from "node:util";

const { values } = parseArgs({
  options: { "three-root": { type: "string" }, check: { type: "boolean" } },
});
if (!values["three-root"]) throw new Error("Provide --three-root pointing to the local Three.js package.");
const load = name => import(pathToFileURL(resolve(values["three-root"], name)).href);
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
root.name = "lantern_workshop";
scene.add(root);
const materials = {};
function paint(name, color, glow = 0) {
  materials[name] = new T.MeshStandardMaterial({
    name, color, roughness: .84, metalness: 0,
    emissive: new T.Color(color).multiplyScalar(glow),
  });
}
paint("cream_clay", "#FFF5E8");
paint("moon_stone", "#E7D6C9");
paint("celadon", "#53C7CF");
paint("glaze_trim", "#99E3E8");
paint("dusty_peach", "#F5A4AC");
paint("warm_wood", "#8C583A");
paint("honey_wood", "#B67C53");
paint("soft_bronze", "#CB834D");
paint("amber_rim", "#E6A658");
paint("dark_firebox", "#542F33");
paint("amber_paper", "#FFD15C", .44);
paint("furnace_glow", "#FFAB48", .55);
paint("gold_flame", "#FFF0AD", .72);
paint("plum_shadow", "#856879");

const v = (x, y, z) => new T.Vector3(x, y, z);
const box = (x, y, z, radius) => new RoundedBoxGeometry(x, y, z, 1, radius);
const ball = (x, y, z, sides = 16, rings = 9) => new T.SphereGeometry(1, sides, rings).scale(x, y, z);
const lathe = (profile, size = 24) => new T.LatheGeometry(
  profile.map(([r, y]) => new T.Vector2(r, y)), size,
);
const tube = (points, radius, segments = 12, sides = 7) => new T.TubeGeometry(
  points.length === 2 ? new T.LineCurve3(...points) : new T.CatmullRomCurve3(points),
  segments, radius, sides, false,
);
const sections = new Map();
function part(name, finish, input, x = 0, y = 0, z = 0) {
  const key = name + "/" + finish;
  if (!sections.has(key)) sections.set(key, { name, finish, pieces: [] });
  const shape = input.index ? input.toNonIndexed() : input;
  shape.deleteAttribute("uv");
  shape.translate(x, y, z);
  // Convert the authoring coordinates to the glTF importer's handedness.
  shape.scale(-1, 1, 1);
  for (const attribute of ["position", "normal"]) {
    const data = shape.attributes[attribute].array;
    for (let i = 0; i < data.length; i += 9) {
      for (let dim = 0; dim < 3; dim++) {
        [data[i+3+dim], data[i+6+dim]] = [data[i+6+dim], data[i+3+dim]];
      }
    }
  }
  sections.get(key).pieces.push(shape);
}

part("workshop_base", "moon_stone", box(10.3, .24, 6.95, .116), 0,.12,4.45);
part("low_doorstep", "cream_clay", box(4.95,.12,1.08,.058), 0,.06,1.08);
part("side_walls", "cream_clay", box(.52,4.38,5.87,.24), -4.54,2.42,4.65);
part("side_walls", "cream_clay", box(.52,4.38,5.87,.24), 4.54,2.42,4.65);
part("back_wall", "cream_clay", box(9.54,4.38,.55,.25), 0,2.42,7.46);
for (const side of [-1,1]) {
  part("front_walls", "cream_clay", box(2.77,4.37,.64,.285), side*3.41,2.425,1.74);
  part("beam_under_windows", "honey_wood", box(2.28,.23,.65,.11), side*3.41,1.02,1.32);
  part("window_frame", "honey_wood", new T.TorusGeometry(.68,.113,8,28), side*3.36,2.49,1.352);
  part("window_paper", "amber_paper", new T.CircleGeometry(.631,28).rotateY(Math.PI), side*3.36,2.49,1.335);
  for (const [width, height] of [[1.23,.088],[.088,1.23]]) {
    part("window_muntins", "warm_wood", box(width,height,.10,.042),side*3.36,2.49,1.27);
  }
  for (const x of [side*2.22,side*4.55]) {
    part("workshop_columns", "warm_wood", lathe([
      [0,.1],[.31,.1],[.36,.19],[.365,.36],[.31,.5],[.285,1.4],
      [.277,3.27],[.31,4.27],[.39,4.55],[.355,4.74],[0,4.74],
    ],22),x,0,1.25);
    part("column_feet", "moon_stone", lathe([[0,0],[.40,0],[.47,.07],[.46,.2],[.36,.29],[0,.29]],20),x,0,1.25);
  }
}
part("fairy_beam", "warm_wood", box(10.08,.35,.8,.165),0,4.667,1.62);
part("arch_header", "cream_clay", box(4.73,.36,.64,.16),0,4.65,1.74);
const archZ = 1.19;
const arch = Array.from({length:13},(_,i)=>{
  const phi = Math.PI * i / 12;
  return v(2.07*Math.cos(phi),2.35+2.13*Math.sin(phi),archZ);
});
part("peach_door_arch", "dusty_peach", tube(arch,.172,25,10));
for (const x of [-2.07,2.07]) {
  part("peach_door_arch", "dusty_peach", tube([v(x,.245,archZ),v(x,2.37,archZ)],.172,1,10));
  part("peach_door_arch", "dusty_peach", ball(.172,.172,.172,12,8),x,2.35,archZ);
}

const width = 5.48, depth = 3.63, centerZ = 4.19;
const roofY = (x, dz) => 6.28-1.39*(Math.abs(dz)/depth)**.71+.53*(Math.abs(x)/width)**5;
for(const side of [-1,1]){
  const x=side*4.54, z=4.65;
  const gable=new T.BoxGeometry(.51,.56,5.86,1,1,14);
  const vertices=gable.attributes.position;
  for(let i=0;i<vertices.count;i++){
    const top=roofY(x+vertices.getX(i),z+vertices.getZ(i)-centerZ)-.072;
    vertices.setY(i,vertices.getY(i)>0?top:4.5);
  }
  gable.computeVertexNormals();
  part("gable_wall","cream_clay",gable,x,0,z);
}
part("eave_infill","cream_clay",box(9.45,.40,.58,.16),0,4.99,1.74);
part("eave_infill","cream_clay",box(9.45,.38,.55,.16),0,4.76,7.39);
const roof = new T.BoxGeometry(2*width,.21,2*depth,30,1,16);
const deck = roof.attributes.position;
for(let i=0;i<deck.count;i++) deck.setY(i,deck.getY(i)+roofY(deck.getX(i),deck.getZ(i)));
roof.computeVertexNormals();
part("roof_shell", "celadon", roof,0,0,centerZ);
for (const side of [-1,1]) {
  for(let index=0;index<19;index++) {
    const x=(index-9)*.57;
    const points=[.02,.17,.42,.68,.94].map(r=>v(x,roofY(x,side*r*depth)+.096,centerZ+side*r*depth));
    part("thick_tiles","celadon",tube(points,.121,8,7));
    const tip=points.at(-1);
    part("thick_tiles","celadon",ball(.139,.139,.139,6,4),tip.x,tip.y,tip.z);
  }
  for (const run of [.31,.64,1]) {
    const z=side*run*depth;
    const peak=[-1,-.82,-.52,0,.52,.82,1].map(f=>v(f*width,roofY(f*width,z)+.08,centerZ+z));
    part("tile_joinery","glaze_trim",tube(peak,run===1?.146:.045,run===1?28:21,7));
  }
  for (const x of [-width,width]) {
    const eaves=[0,.24,.59,.85,1].map(t=>v(x,roofY(x,side*t*depth)+.12,centerZ+side*t*depth));
    part("roof_corner","glaze_trim",tube(eaves,.135,14,7));
    part("roof_corner_beads","amber_rim",ball(.18,.18,.18,10,7),x,roofY(x,depth)+.19,centerZ+side*depth);
  }
}
part("ridge","glaze_trim",tube([-1,-.82,-.51,0,.51,.82,1]
  .map(f=>v(f*width,roofY(f*width,0)+.16,centerZ)),.21,29,8));
for(const side of [-1,1]){
  part("ridge","glaze_trim",ball(.23,.23,.23,10,7),side*width,roofY(width,0)+.16,centerZ);
}
part("workshop_crest", "honey_wood", new T.CylinderGeometry(.69,.69,.20,32).rotateX(Math.PI/2),0,5.02,.36);

function star(radius, inner, bevel) {
  const path = new T.Shape(Array.from({length:10},(_,i)=>{
    const angle=Math.PI/2+i*Math.PI/5;
    const r=i%2===0?radius:inner;
    return new T.Vector2(Math.cos(angle)*r,Math.sin(angle)*r);
  }));
  path.closePath();
  return new T.ExtrudeGeometry(path,{depth:.044,bevelEnabled:true,bevelSize:bevel,bevelThickness:bevel,bevelSegments:2});
}
part("workshop_crest_star","gold_flame",star(.44,.21,.035),0,5.01,.185);

for(const side of [-1,1]){
  for(const [x,y,s] of [[2.58,3.78,.32],[4.48,4.02,.36]]){
    const px=side*x;
    part("eave_lanterns","amber_paper",ball(s,1.08*s,s,18,9),px,y,.84);
    part("lantern_caps","soft_bronze",lathe([[0,0],[s*.48,0],[s*.43,.055],[0,.055]],16),px,y+s*.93,.84);
    part("lantern_caps","soft_bronze",lathe([[0,0],[s*.46,0],[s*.4,.05],[0,.05]],16),px,y-1.05*s,.84);
    part("lantern_hangers","honey_wood",tube([v(px,y+s,.84),v(px,5.09,.84)],.023,1,6));
  }
}

// The forge pivots at the existing craft_station anchor with open lanes beside it.
for(const angle of [-Math.PI/2,Math.PI/6,5*Math.PI/6]){
  part("furnace_feet","soft_bronze",box(.40,.36,.43,.17).rotateY(angle),.62*Math.cos(angle),.18,.62*Math.sin(angle));
}
part("furnace_body","soft_bronze",lathe([
  [0,.18],[.54,.18],[.71,.24],[.86,.40],[.98,.63],[1.01,.91],[.97,1.16],
  [.91,1.38],[.76,1.61],[.64,1.73],[.62,1.77],[0,1.77],
],32));
part("furnace_lid","amber_rim",lathe([
  [0,1.61],[.67,1.61],[.70,1.71],[.63,1.83],[.49,1.95],[.27,2.02],[0,2.06],
],28));
part("furnace_knob","soft_bronze",ball(.19,.21,.19,16,9),0,2.09,0);
part("furnace_base_ring","amber_rim",new T.TorusGeometry(.76,.085,7,32).rotateX(Math.PI/2),0,.345,0);
for(const side of [-1,1]){
  part("furnace_handles","amber_rim",new T.TorusGeometry(.214,.067,8,22).rotateY(Math.PI/2),side*.97,1.18,0);
  part("furnace_handle_mount","soft_bronze",ball(.14,.18,.18,14,8),side*.89,1.24,0);
}
function firebox(width, height, bevel) {
  const archShape = new T.Shape();
  archShape.moveTo(-width/2,0);
  archShape.lineTo(width/2,0);
  archShape.lineTo(width/2,height*.54);
  archShape.bezierCurveTo(width/2,height,-width/2,height,-width/2,height*.54);
  archShape.closePath();
  return new T.ExtrudeGeometry(archShape,{depth:.072,curveSegments:10,
    bevelEnabled:true,bevelSize:bevel,bevelThickness:bevel,bevelSegments:2});
}
part("furnace_mouth","amber_rim",firebox(1.30,1.18,.079),0,.43,-.949);
part("furnace_inner","dark_firebox",firebox(1.08,.96,.04),0,.49,-1.018);
part("furnace_embers","furnace_glow",ball(.429,.143,.055,19,9),0,.607,-1.062);
part("furnace_embers","gold_flame",ball(.152,.266,.049,13,9).rotateZ(-.20),-.04,.781,-1.078);
part("furnace_embers","furnace_glow",ball(.123,.183,.053,12,8).rotateZ(.34),.194,.729,-1.064);

let triangles=0;
for(const section of sections.values()){
  const geometry=mergeGeometries(section.pieces);
  triangles+=geometry.attributes.position.count/3;
  const mesh=new T.Mesh(geometry,materials[section.finish]);
  mesh.name=section.name;
  root.add(mesh);
}
if(triangles<12000||triangles>25000) throw Error(`Workshop triangle count is ${triangles}`);
scene.updateMatrixWorld(true);
const bounds=new T.Box3().setFromObject(root);
if(Math.abs(bounds.min.y)>.002) throw Error("Workshop does not meet the ground plane");
const output=fileURLToPath(new URL("../art/models/lantern_workshop.glb",import.meta.url));
const bytes=Buffer.from(await new GLTFExporter().parseAsync(scene,{binary:true}));
if(values.check){
  if(!bytes.equals(await readFile(output))) throw Error("Workshop GLB is stale");
} else {
  await mkdir(dirname(output),{recursive:true});
  await writeFile(output,bytes);
}
console.log(JSON.stringify({triangles,meshCount:root.children.length,bounds_m:bounds.getSize(v(0,0,0)).toArray()
  .map(number=>Number(number.toFixed(3)))}));
