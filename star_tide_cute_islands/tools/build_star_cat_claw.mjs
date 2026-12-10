import { execFileSync } from "node:child_process";
import { mkdir, readFile, writeFile } from "node:fs/promises";
import { dirname, resolve } from "node:path";
import { fileURLToPath, pathToFileURL } from "node:url";
import { parseArgs } from "node:util";

const {values} = parseArgs({options: {
  "three-root": {type:"string"}, lua:{type:"string"}, check:{type:"boolean"},
}});
if (!values["three-root"] || !values.lua) throw Error("Provide --three-root and --lua");
const load = path => import(pathToFileURL(resolve(values["three-root"],path)).href);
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
const project = fileURLToPath(new URL("../",import.meta.url));
const slots = execFileSync(values.lua,["-e",
  'for _,p in ipairs(require("config.world_registry").gameplay.claw.slots) do print(p.x,p.y,p.z) end',
],{cwd:project,encoding:"utf8"}).trim().split("\n").map(row=>row.split(/\s+/).map(Number));

const scene = new T.Scene();
const materials = {
  cream: ["#FFF4DC",0], pastry: ["#ECC9A9",0], peach: ["#FFC1CD",0],
  rose: ["#DC859B",0], wood: ["#DBAC7B",0], plum: ["#604154",0],
  gold: ["#FFC36D",.20], light: ["#FFE5AB",.68], purple: ["#AE92C7",0],
  lilac: ["#DDD2F3",.04], coral: ["#F18E7C",0], iris: ["#FFF3D7",.08],
  glass: ["#FFE6F2",0,.13], shell: ["#FFE5EB",0,.20],
};
const paint = Object.fromEntries(Object.entries(materials).map(([name,[color,glow,opacity]])=>[
  name,new T.MeshStandardMaterial({
    name,color,roughness:opacity ? .23 : .80,metalness:0,
    emissive:new T.Color(color).multiplyScalar(glow),
    transparent:!!opacity,opacity:opacity ?? 1,depthWrite:!opacity,
    side:opacity ? T.DoubleSide : T.FrontSide,
  }),
]));
const v = (x,y,z) => new T.Vector3(x,y,z);
const box = (w,h,d,r) => new RoundedBoxGeometry(w,h,d,1,r);
const ball = (w,h,d,s=12,r=7) => new T.SphereGeometry(1,s,r).scale(w,h,d);
const ring = (r,t,s=22) => new T.TorusGeometry(r,t,6,s);
const tube = (points,r,segments=12,sides=6) =>
  new T.TubeGeometry(new T.CatmullRomCurve3(points),segments,r,sides,false);
const parts = new Map();
function group(parent,name,x=0,y=0,z=0) {
  const result = new T.Group();
  result.name=name;
  result.position.set(-x,y,z);
  parent.add(result);
  return result;
}
const root=group(scene,"star_cat_claw");
function part(parent,name,finish,geometry,x=0,y=0,z=0) {
  const shape=geometry.index ? geometry.toNonIndexed() : geometry;
  shape.deleteAttribute("uv");
  shape.translate(x,y,z);
  // Unity reverses glTF X. Keep the physical prize slots in the same coordinate system as Lua.
  shape.scale(-1,1,1);
  for (const attribute of ["position","normal"]) {
    const data=shape.attributes[attribute].array;
    for (let i=0;i<data.length;i+=9) {
      for (let axis=0;axis<3;axis++) [data[i+3+axis],data[i+6+axis]]=[data[i+6+axis],data[i+3+axis]];
    }
  }
  const key=parent.uuid+"/"+name+"/"+finish;
  if (!parts.has(key)) parts.set(key,{parent,name,finish,pieces:[]});
  parts.get(key).pieces.push(shape);
}
const fixed = (...args) => part(root,...args);

function roundedStar(r,inner,depth,bevel) {
  const path=new T.Shape(Array.from({length:10},(_,i)=>{
    const angle=Math.PI*.5+i*Math.PI/5;
    const size=i%2===0 ? r : inner;
    return new T.Vector2(size*Math.cos(angle),size*Math.sin(angle));
  }));
  path.closePath();
  return new T.ExtrudeGeometry(path,{depth,bevelSize:bevel,bevelThickness:bevel,bevelSegments:2});
}
function earShape(w,h,d) {
  const shape=new T.Shape();
  shape.moveTo(-w/2,0);
  shape.bezierCurveTo(-.60*w,.30*h,-.30*w,h,0,h);
  shape.bezierCurveTo(.23*w,h,.59*w,.31*h,w/2,0);
  shape.bezierCurveTo(.25*w,-.21*h,-.28*w,-.19*h,-w/2,0);
  shape.closePath();
  return new T.ExtrudeGeometry(shape,{depth:d,curveSegments:9,
    bevelSize:w*.09,bevelThickness:d*.25,bevelSegments:2});
}

// Low toy-cabinet base, solid front console, and pale timber strips.
fixed("cabinet_base","peach",box(4.15,.98,2.35,.28),0,.60,0);
fixed("wood_skirt","wood",box(4.06,.30,2.26,.145),0,.265,0);
fixed("display_deck","cream",box(4.19,.29,2.39,.14),0,1.105,0);
for (const x of [-1.50,1.50]) for (const z of [-.77,.77]) {
  fixed("soft_feet","wood",box(.65,.28,.68,.13),x,.14,z);
}
fixed("front_panel","cream",box(1.96,.58,.21,.10),-.59,.69,-1.16);
for (const side of [-1,1]) {
  fixed("console_trims","rose",box(.24,.62,.30,.115),side*1.86,.67,-1.07);
}
fixed("coin_plate","wood",box(.47,.20,.067,.032),.43,.72,-1.284);
fixed("coin_slot","plum",box(.245,.033,.018,.008),.43,.735,-1.329);
fixed("push_button","rose",ball(.146,.139,.071),-.12,.70,-1.27);
fixed("push_halo","gold",ring(.149,.020,18),-.12,.70,-1.294);
fixed("stick_base","wood",new T.CylinderGeometry(.118,.148,.205,16).rotateX(-.36),-.89,1.23,-1.045);
fixed("stick","rose",ball(.156,.15,.153),-.89,1.365,-1.069);
fixed("chute_rim","cream",box(.85,.55,.20,.094),1.275,.65,-1.157);
fixed("chute_recess","plum",box(.65,.37,.24,.10),1.275,.65,-1.209);
fixed("chute_floor","wood",box(.62,.062,.32,.030),1.275,.503,-1.263);
fixed("chute_canopy","gold",ring(.20,.046,18).scale(1.40,.77,1).rotateX(Math.PI/2),1.57,1.25,-.63);
fixed("chute_hole","plum",new T.CircleGeometry(.201,20).scale(1.36,.74,1).rotateX(-Math.PI/2),
  1.57,1.249,-.63);

// Glass has a single face per wall, so alpha stays light even when viewed at an angle.
fixed("back_panel","peach",box(3.81,2.48,.14,.068),0,2.53,1.046);
fixed("back_cushion","lilac",box(3.40,1.62,.070,.034),0,2.53,.946);
for (const x of [-1.86,1.86]) for (const z of [-.99,.99]) {
  fixed("window_posts","cream",box(.22,2.57,.24,.106),x,2.50,z);
}
fixed("glass_front","glass",new T.PlaneGeometry(3.54,2.38).rotateY(Math.PI),0,2.522,-.984);
fixed("glass_left","glass",new T.PlaneGeometry(1.88,2.38).rotateY(-Math.PI/2),-1.86,2.522,0);
fixed("glass_right","glass",new T.PlaneGeometry(1.88,2.38).rotateY(Math.PI/2),1.86,2.522,0);
for (const x of [-1,1]) {
  fixed("highlight_strokes","glass",box(.05,.58,.016,.007).rotateZ(-.20),x*1.50,2.79,-1.006);
}
fixed("soft_cat_crown","cream",box(4.26,.62,2.41,.30),0,3.92,0);
fixed("canopy_blush","peach",box(3.93,.37,2.29,.175),0,4.19,0);
fixed("ceiling_lamp","light",box(3.45,.065,.11,.03),0,3.618,-.77);
fixed("ceiling_lamp","light",box(3.45,.065,.11,.03),0,3.618,.80);

// Cat ears, padded bow and a bevelled star are visible across the plaza.
for (const side of [-1,1]) {
  fixed("cat_ears","cream",earShape(1.07,.88,.31).rotateZ(side*-.29),side*1.365,4.28,-.40);
  fixed("ear_linings","peach",earShape(.66,.58,.067).rotateZ(side*-.29),side*1.375,4.39,-.523);
  fixed("bow_lobes","rose",ball(.405,.202,.155,17,9).rotateZ(side*-.34),side*.32,4.14,-1.128);
  fixed("bow_tails","peach",ball(.175,.300,.100,12,8).rotateZ(side*.42),side*.19,3.99,-1.126);
  fixed("little_star_trim","gold",roundedStar(.153,.09,.045,.013),side*1.23,3.95,-1.222);
}
fixed("star_bow","gold",roundedStar(.31,.171,.102,.038),0,4.192,-1.327);
fixed("star_highlight","light",roundedStar(.20,.11,.024,.017),0,4.200,-1.353);
for (const [x,y] of [[-.96,2.88],[-1.32,3.16],[-.43,2.54],[.56,2.66],[1.06,2.99],[1.39,2.71]]) {
  fixed("star_backdrop","iris",roundedStar(.104,.057,.022,.011),x,y,.899);
}
for (const x of [-.68,.64]) {
  fixed("backdrop_cloud","cream",ball(.55,.16,.065,14,7),x,2.22,.90);
  fixed("backdrop_cloud","cream",ball(.28,.21,.067,14,7),x-.11,2.30,.90);
}
fixed("gantry_track","wood",box(3.13,.115,.125,.053),0,3.570,.13);
const bridge=group(root,"claw_bridge",0,3.527,0);
part(bridge,"sliding_bar","wood",box(.12,.10,1.73,.043));
part(bridge,"sliding_bar","cream",box(.168,.095,1.71,.044),0,-.056,0);
const cable=group(root,"claw_cable",0,3.44,0);
part(cable,"cable","plum",new T.CylinderGeometry(.020,.020,1,10));
const crosshair=group(root,"claw_aim",0,1.263,0);
part(crosshair,"aim_ring","light",ring(.272,.020,30).rotateX(Math.PI/2));
for (let i=0;i<4;i++) {
  const a=Math.PI*i/2;
  part(crosshair,"aim_marks","gold",box(.10,.023,.048,.011).rotateY(a),.329*Math.cos(a),0,-.329*Math.sin(a));
}
const head=group(root,"claw_head",0,3.31,0);
part(head,"claw_cap","gold",ball(.177,.107,.177,14,8));
part(head,"claw_core","cream",box(.26,.13,.22,.057),0,-.092,0);
for (const [side,name] of [[-1,"pinch_left"],[1,"pinch_right"]]) {
  const jaw=group(head,name,side*.100,-.105,0);
  part(jaw,"claw_finger","gold",tube([v(0,0,0),v(side*.111,-.09,0),v(side*.091,-.219,0),
    v(side*.015,-.285,0)],.044,9));
  part(jaw,"soft_claw_tip","rose",ball(.059,.055,.063,10,6),side*.015,-.278,0);
}

for (const [i,[x,y,z]] of slots.entries()) {
  const id=String(i+1).padStart(2,"0");
  fixed("prize_pads",i%2===0?"pastry":"peach",new T.CylinderGeometry(.29,.31,.044,20),x,1.270,z);
  const prize=group(root,"prize_"+id,x,y,z);
  part(prize,"capsule_lower",["peach","lilac","coral","pastry"][i>>1],
    ball(.268,.132,.258,14,5),0,-.139,0);
  part(prize,"capsule_rim","gold",ring(.256,.020,18).rotateX(Math.PI/2),0,-.117,0);
  part(prize,"capsule_dome","shell",ball(.274,.278,.263,18,9),0,.013,0);
  const pet=group(prize,"pet",0,.018,0);
  const species=i>>1;
  const body=["cream","iris","coral","pastry"][species];
  const accent=["peach","peach","light","purple"][species];
  part(pet,"plush_body",body,ball(.192,.155,.146,13,7),0,-.020,0);
  if (species<2) {
    for (const side of [-1,1]) {
      const ang=side*(species===0?-.29:-.20);
      const ear=species===0 ? earShape(.11,.113,.047) : ball(.043,.130,.045,9,6);
      part(pet,"ears",body,ear.rotateZ(ang),side*.109,.139,-.029);
      part(pet,"ear_details",accent,ball(.028,species===0?.042:.089,.019,8,5).rotateZ(ang),
        side*.109,.142,-.041);
    }
    part(pet,"forehead_star","gold",roundedStar(.036,.02,.008,.006),0,.068,-.129);
  } else if (species===2) {
    for (const side of [-1,1]) {
      part(pet,"fins",accent,ball(.076,.039,.082,10,5).rotateZ(side*.48),side*.157,-.053,.011);
    }
    part(pet,"tail",accent,ball(.107,.10,.041,10,6),0,-.030,.132);
    part(pet,"lantern_stem","gold",tube([v(0,.079,0),v(.028,.167,-.033),v(.024,.184,-.082)],.016,6));
    part(pet,"lantern","light",ball(.047,.049,.046,9,6),.024,.183,-.089);
  } else {
    part(pet,"shell",accent,ball(.155,.119,.158,13,7),0,.033,.031);
    part(pet,"shell_badge","light",roundedStar(.062,.035,.010,.007).rotateX(-.81),0,.144,-.010);
    for (const side of [-1,1]) {
      part(pet,"paws",body,ball(.067,.038,.059,9,5),side*.137,-.114,-.062);
      part(pet,"paws",body,ball(.057,.036,.058,9,5),side*.122,-.110,.085);
    }
    part(pet,"turtle_head",body,ball(.103,.093,.088,11,7),0,-.039,-.103);
  }
  const face=species===3 ? [-.036,-.184,.039] : [.009,-.134,.063];
  for (const side of [-1,1]) {
    part(pet,"eyes","plum",ball(.016,.021,.010,8,4),side*face[2],face[0],face[1]);
    part(pet,"cheeks","rose",ball(.024,.011,.008,8,4),side*(face[2]+.042),face[0]-.042,face[1]+.010);
    if (species===0) for (const tilt of [-.28,.19]) {
      part(pet,"whiskers","pastry",box(.062,.010,.010,.004).rotateZ(tilt*side),
        side*.138,-.036+tilt*.063,-.109);
    }
  }
  part(pet,"smile","plum",tube([v(-.017,face[0]-.027,face[1]-.009),
    v(0,face[0]-.037,face[1]-.014),v(.017,face[0]-.027,face[1]-.009)],.006,5));
}

let triangles=0;
for (const {parent,name,finish,pieces} of parts.values()) {
  const geometry=mergeGeometries(pieces);
  triangles+=geometry.attributes.position.count/3;
  const mesh=new T.Mesh(geometry,paint[finish]);
  mesh.name=name;
  parent.add(mesh);
}
if (triangles<10000||triangles>25000) throw Error("Star cat claw triangle count: "+triangles);
scene.updateMatrixWorld(true);
const bounds=new T.Box3().setFromObject(root);
if (Math.abs(bounds.min.y)>.002) throw Error("Machine does not meet the ground plane");
const output=fileURLToPath(new URL("../art/models/star_cat_claw.glb",import.meta.url));
const data=Buffer.from(await new GLTFExporter().parseAsync(scene,{binary:true}));
if (values.check) {
  if (!data.equals(await readFile(output))) throw Error("Star cat claw GLB is stale");
} else {
  await mkdir(dirname(output),{recursive:true});
  await writeFile(output,data);
}
console.log(JSON.stringify({triangles,meshes:parts.size,balls:slots.length,
  bounds_m:bounds.getSize(v(0,0,0)).toArray().map(n=>Number(n.toFixed(3)))}));
