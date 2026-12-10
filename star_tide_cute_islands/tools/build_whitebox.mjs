import { execFileSync } from "node:child_process";
import { mkdir, readFile, writeFile } from "node:fs/promises";
import { join, resolve } from "node:path";
import { fileURLToPath, pathToFileURL } from "node:url";
import { parseArgs } from "node:util";

const root = fileURLToPath(new URL("../", import.meta.url));
const { values } = parseArgs({ options: {
  lua: { type: "string", default: "lua" }, "three-root": { type: "string" }, check: { type: "boolean" },
  "parkour-scenery-out": { type: "string" }, "west-scenery-out": { type: "string" },
  "south-scenery-out": { type: "string" }, "north-scenery-out": { type: "string" },
  "omit-ferris-placeholder": { type: "boolean" },
} });
if (!values["three-root"]) throw new Error("Provide --three-root pointing to the local Three.js package.");
const parkourSceneryOut = values["parkour-scenery-out"];
const westSceneryOut = values["west-scenery-out"];
const southSceneryOut = values["south-scenery-out"];
const northSceneryOut = values["north-scenery-out"];
if ([parkourSceneryOut, westSceneryOut, southSceneryOut, northSceneryOut, values.check].filter(Boolean).length > 1) {
  throw new Error("Choose a single scenery export or the full whitebox check.");
}
const lua = String.raw`
local function json(v)
    if type(v) == "string" then
        return '"' .. v:gsub('[%z\1-\31\\"]', function(c) return string.format('\\u%04x', c:byte()) end) .. '"'
    end
    if type(v) ~= "table" then return tostring(v) end
    local p = {}
    if #v > 0 then
        for i, x in ipairs(v) do p[i] = json(x) end
        return '[' .. table.concat(p, ',') .. ']'
    end
    for k, x in pairs(v) do p[#p+1] = json(k)..':'..json(x) end
    table.sort(p)
    return '{' .. table.concat(p, ',') .. '}'
end
io.write(json(require("config.world_registry")))
`;
const world = JSON.parse(execFileSync(values.lua, ["-"], { cwd: root, input: lua, encoding: "utf8" }));
const load = (name) => import(pathToFileURL(resolve(values["three-root"], name)));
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

const { islands, island_order: order, palette, anchors, race, portal_pads: portals } = world;
const scene = new T.Scene();
const group = (parent, name) => {
  const child = new T.Group();
  child.name = name;
  parent.add(child);
  return child;
};
const map = group(scene, "cute_islands_whitebox");
const floors = group(map, "walk_geometry");
const decoration = group(map, "island_scenery");
const markers = group(map, "world_anchors");
const paint = {};
function material(name, color, glow = 0, options = {}) {
  paint[name] = new T.MeshStandardMaterial({
    name, color, roughness: .86, metalness: 0,
    emissive: new T.Color(color).multiplyScalar(glow), ...options,
  });
}
material("cream", palette.cream);
material("wood", palette.wood);
material("gold", palette.gold, .46);
material("peach", palette.peach, .18);
material("blue", palette.blue, .12);
material("celadon", palette.celadon, .14);
material("lavender", palette.lavender, .16);
material("cloud", palette.cloud);
material("night", palette.night);
material("road", "#88A4DC");
material("water", "#83CCD9", .08, { transparent: true, opacity: .74, depthWrite: false });
material("glass", "#8BD8ED", .09, { transparent: true, opacity: .43, depthWrite: false });
for (const id of order) {
  material(id + "_grass", islands[id].floor);
  material(id + "_rock", islands[id].rock);
  material(id + "_portal", islands[id].portal, .24);
}

const v = (x, y, z) => new T.Vector3(x, y, z);
const tau = Math.PI * 2;
const mirror = new T.Matrix4().makeScale(1, 1, -1);
const batches = new Map();
const walkIds = [];
let triangleCount = 0;
function reflect(geometry) {
  const g = geometry.index ? geometry.toNonIndexed() : geometry;
  g.deleteAttribute("uv");
  g.applyMatrix4(mirror);
  for (const key of ["position", "normal"]) {
    const { array } = g.attributes[key];
    for (let i = 0; i < array.length; i += 9) {
      for (let c = 0; c < 3; c++) [array[i+3+c], array[i+6+c]] = [array[i+6+c], array[i+3+c]];
    }
  }
  return g;
}
function mesh(parent, name, geometry, color) {
  triangleCount += geometry.attributes.position.count / 3;
  const node = new T.Mesh(geometry, paint[color]);
  node.name = name;
  parent.add(node);
  return node;
}
function art(island, color, geometry, x = 0, y = 0, z = 0) {
  const key = island + "/" + color;
  if (!batches.has(key)) batches.set(key, []);
  batches.get(key).push(reflect(geometry.translate(x,y,z)));
}
function walk(id, color, geometry, x = 0, y = 0, z = 0) {
  const name = "walk_" + id;
  mesh(floors, name, reflect(geometry.translate(x,y,z)), color);
  walkIds.push(name);
}
const box = (w,h,d,r=.28) => new RoundedBoxGeometry(w,h,d,1,r);
const ball = (x,y,z,sides=14,levels=8) => new T.SphereGeometry(1,sides,levels).scale(x,y,z);
const lathe = (profile, rx=1, rz=1, segments=28) => new T.LatheGeometry(
  profile.map(([r,h]) => new T.Vector2(r,h)), segments,
).scale(rx,1,rz);
const torus = (r,t,segments=32) => new T.TorusGeometry(r,t,6,segments);
const circle = (r,t,segments=32) => torus(r,t,segments).rotateX(Math.PI/2);
function tube(points, radius, segments = 18, sides = 7) {
  const path = points.length === 2 ? new T.LineCurve3(...points) : new T.CatmullRomCurve3(points);
  return new T.TubeGeometry(path,segments,radius,sides,false);
}

for (const [i, id] of order.entries()) {
  const { center: p, radius_x: rx, radius_z: rz } = islands[id];
  const rockDepth = { main: 20, east: 15, west: 17, south: 13, north: 19 }[id];
  walk(id, id+"_grass", lathe([[0,-2.5],[.90,-2.5],[.985,-1.10],[1,-.43],[.973,-.06],[.946,0],[0,0]],rx,rz,64), p.x,p.y,p.z);
  art(id,id+"_rock",lathe([[0,-rockDepth],[.29,-rockDepth+.95],[.53,-rockDepth*.65],[.80,-7],[.94,-3.5],[.974,-1.75],[0,-1.30]],rx,rz,64),p.x,p.y,p.z);
  art(id,"cream",lathe([[.88,-2.55],[.94,-2.35],[.969,-1.85],[.953,-1.52],[.925,-1.50]],rx,rz,48),p.x,p.y,p.z);
  for (let c = 0; c < 5; c++) {
    const a = (c / 5 + .11 * i) * tau;
    const x = p.x + Math.cos(a) * rx * .90;
    const z = p.z + Math.sin(a) * rz * .90;
    const y = p.y - 7 - (c % 3) * 1.35;
    art(id,"cloud",ball(6.8,2.75,3.85,14,8),x,y,z);
    art(id,"cream",ball(3.24,2.25,3.3,12,7),x+3.65,y+.65,z+.58);
    art(id,"cloud",ball(3.75,1.95,2.9,12,7),x-3.94,y-.20,z-.75);
  }
}

function gate(island, x, y, z, width, clearance, tint) {
  const half = width / 2;
  for (const sign of [-1, 1]) {
    art(island,"cream",box(1.45,.48,1.56,.22),x+sign*half,y+.24,z);
    art(island,"wood",lathe([[0,0],[.46,0],[.54,.25],[.46,1],[.43,clearance-.4],[.55,clearance],[0,clearance]],1,1,20),
      x+sign*half,y+.36,z);
  }
  const edge = [-1,-.64,-.34,0,.34,.64,1].map(f=>v(x+f*(half+.85),y+clearance+.59+.49*Math.abs(f)**5,z));
  art(island,tint,tube(edge,.38,28,9));
  art(island,"cream",tube(edge.map(p=>p.clone().add(v(0,.30,.05))),.12,24,8));
  for (const sign of [-1,1]) art(island,"gold",ball(.37,.40,.37),x+sign*(half-.78),y+clearance-.03,z+.10);
}

function shelter(id, anchor, tint, width = 8) {
  const { x,y,z } = anchors[anchor].position;
  art(id,"cream",box(width+.6,.22,5.35,.108),x,y+.08,z+3.1);
  gate(id,x,y+.12,z+1.3,width-1.7,4.35,tint);
  gate(id,x,y+.12,z+4.4,width-1.7,4.35,tint);
  art(id,tint,box(width+.13,.55,3.4,.23),x,y+5.09,z+2.9);
}

function cat(id, p, scale, color) {
  art(id,color,ball(1.24*scale,1.03*scale,.86*scale),p.x,p.y+1.19*scale,p.z);
  art(id,color,ball(1.08*scale,.66*scale,.76*scale),p.x,p.y+.62*scale,p.z+.36*scale);
  for (const s of [-1,1]) {
    const ear = ball(.32*scale,.53*scale,.28*scale,12,7).rotateZ(-s*.30);
    art(id,color,ear,p.x+s*.68*scale,p.y+2.02*scale,p.z+.04*scale);
    art(id,"peach",ball(.13*scale,.20*scale,.13*scale,10,6),p.x+s*.70*scale,p.y+2.13*scale,p.z-.16*scale);
    art(id,"night",ball(.085*scale,.11*scale,.055*scale,10,6),p.x+s*.41*scale,p.y+1.40*scale,p.z-.79*scale);
    art(id,"peach",ball(.17*scale,.085*scale,.075*scale,10,6),p.x+s*.63*scale,p.y+1.21*scale,p.z-.74*scale);
  }
  art(id,"gold",ball(.13*scale,.092*scale,.077*scale,10,6),p.x,p.y+1.23*scale,p.z-.86*scale);
}
// The finished entrance model mounts to the cloud_gate anchor in the editor.
// The finished workshop mounts at craft_station.
art("main","cream",box(14,.17,10,.083),22,.055,14);
art("main","gold",circle(4.5,.05,48),22,.15,14);
for (const [dx,dz] of [[-5,-4],[5,-4],[-5,4],[5,4]]) {
  art("main","wood",box(.43,3.25,.43,.16),22+dx,1.63,14+dz);
  art("main","gold",ball(.46,.50,.46),22+dx,3.09,14+dz);
}
art("main","cream",lathe([[0,0],[4.18,0],[4.68,.25],[4.58,.54],[4.17,.61],[0,.61]],1,1,48),0,0,6);
cat("main",pointOrThrow("star_cat_square"),2.86,"cream");
art("main","cream",box(3.1,2.15,.71,.26),0,1.08,-7);
art("main","gold",torus(.52,.092),0,1.26,-7.39);
art("main","cream",box(8,.065,37,.031),0,.028,-18.5);

function pointOrThrow(id) {
  if (!anchors[id]) throw new Error("Missing anchor " + id);
  return anchors[id].position;
}

const digitSegments = {
  1: ["rt","rb"], 2: ["t","rt","m","lb","b"], 3: ["t","rt","m","rb","b"],
  4: ["lt","m","rt","rb"], 5: ["t","lt","m","rb","b"],
};
const lines = {
  t:[[-.24,.34],[.24,.34]], m:[[-.24,0],[.24,0]], b:[[-.24,-.34],[.24,-.34]],
  lt:[[-.24,.34],[-.24,0]], rt:[[.24,.34],[.24,0]], lb:[[-.24,0],[-.24,-.34]], rb:[[.24,0],[.24,-.34]],
};
for (const portal of portals) {
  const { island, position: p } = anchors[portal.id];
  const tone = portal.destination + "_portal";
  art(island,"cream",lathe([[0,0],[2.10,0],[2.23,.028],[2.17,.054],[0,.06]],1,1,40),p.x,p.y,p.z);
  art(island,tone,circle(2.035,.093,44),p.x,p.y+.097,p.z);
  // The numbered pillar sits outside the two-metre walk-on circle.
  art(island,tone,box(1.64,2.03,.77,.28),p.x,p.y+1.08,p.z+2.68);
  for (const key of digitSegments[portal.sign]) {
    const [a,b]=lines[key];
    for (const side of [-1,1]) art(island,"night",
      tube([v(p.x+side*a[0],p.y+1.41+a[1],p.z+2.68+side*.40),
        v(p.x+side*b[0],p.y+1.41+b[1],p.z+2.68+side*.40)],.069,1,7));
  }
}

const obstaclePaint = { bounce:"celadon", moving:"gold", ring:"peach", wind:"lavender", finish:"cream" };
for (const [i, platform] of world.parkour.entries()) {
  const p = pointOrThrow(platform.id), color = obstaclePaint[platform.kind];
  walk(platform.id,color,box(platform.width,.69,platform.depth,.30),p.x,p.y-.345,p.z);
  if (!parkourSceneryOut) {
    if (platform.kind === "ring" || platform.kind === "wind") {
      art("east",color,torus(1.75,.19,34),p.x,p.y+1.83,p.z+1.65);
    } else {
      art("east","cream",circle(platform.depth*.31,.057),p.x,p.y+.065,p.z);
      art("east","blue",ball(.48,.20,.48,12,7),p.x,p.y+.09,p.z);
    }
  }
  if (i === 11) gate("east",p.x,p.y,p.z+2.3,5.95,4.06,"gold");
}
for (const [i,id] of (parkourSceneryOut ? [] : world.checkpoints).entries()) {
  const p=pointOrThrow(id);
  art("east","wood",box(.24,1.58,.24,.11),p.x,p.y+.79,p.z);
  art("east",["peach","celadon","lavender","gold"][i],box(1.08,.56,.16,.074),p.x+.43,p.y+1.38,p.z);
}
const zipFrom = pointOrThrow("zip_start"), zipTo = pointOrThrow("zip_return");
art("main","gold",tube([v(zipFrom.x,zipFrom.y+3,zipFrom.z),v(140,26,-13),
  v(91,10,-7),v(zipTo.x,zipTo.y+2.5,zipTo.z)],.090,38,6));
for (const [id,p] of [["east",zipFrom],["main",zipTo]]) {
  art(id,"wood",box(.36,2.8,.36,.13),p.x,p.y+1.4,p.z);
  art(id,"gold",ball(.38,.42,.38),p.x,p.y+2.72,p.z);
}

const bellColors = ["peach","blue","celadon","gold","lavender"];
if (!westSceneryOut) {
  if (!parkourSceneryOut) shelter("west","west_pavilion","lavender",10);
  for (const [i,id] of world.chime_order.entries()) {
    const p = pointOrThrow(id);
    art("west","wood",tube([v(p.x,p.y,p.z+.7),v(p.x,p.y+2.9,p.z+.7),v(p.x,p.y+3.6,p.z)],.23,18));
    art("west",bellColors[i],lathe([[0,-.49],[.72,-.49],[.77,-.37],[.57,-.20],[.53,.28],[.31,.53],[0,.55]],1,1,22),
      p.x,p.y+2.6,p.z);
  }
  const stele=pointOrThrow("chime_order_marker");
  art("west","cream",box(5.7,1.65,.5,.22),stele.x,stele.y+1.12,stele.z);
  for (const [i,tone] of bellColors.entries()) art("west",tone,ball(.31,.31,.10),stele.x+(i-2)*1.01,stele.y+1.15,stele.z-.31);
  for (const id of ["pressure_plate_left","pressure_plate_right"]) {
    const p = pointOrThrow(id);
    art("west","gold",box(3.1,.19,3.1,.09),p.x,p.y+.095,p.z);
  }
  const key=pointOrThrow("star_ball");
  art("west","gold",ball(1.14,1.14,1.14,20,11),key.x,key.y+1.14,key.z);
  const westGate=pointOrThrow("chime_gate");
  gate("west",westGate.x,westGate.y,westGate.z,7,4.4,"lavender");
  art("west","glass",box(6.65,3.88,.21,.09),westGate.x,westGate.y+2.0,westGate.z);
  const moon=pointOrThrow("spot_03");
  if (!parkourSceneryOut) art("west","cream",torus(2.34,.245,44),moon.x,moon.y+2.608,moon.z+2.9);
  const bridge=pointOrThrow("secret_bridge"), chest=pointOrThrow("west_chest");
  art("west","celadon",box(4.05,.26,4.4,.125),bridge.x,bridge.y+.04,bridge.z);
  art("west","wood",box(1.43,1.06,1.1,.27),chest.x,chest.y+.53,chest.z);
}
for (const id of world.cats) cat(anchors[id].island,pointOrThrow(id),.46,"cream");

const pool=pointOrThrow("pet_lawn");
art("south","celadon",lathe([[0,0],[1,0],[1,.05],[.96,.10],[0,.10]],10.6,7.8,48),pool.x,pool.y,pool.z);
for (const dx of [-5.2,0,5.2]) art("south","peach",ball(1.75,.56,1.50),pool.x+dx,pool.y+.34,pool.z);
if (!southSceneryOut) {
  const aquarium=pointOrThrow("aquarium");
  art("south","cream",box(15.6,.65,11.3,.31),aquarium.x,aquarium.y+.32,aquarium.z);
  art("south","glass",ball(7.15,6.25,4.95,26,13),aquarium.x,aquarium.y+6.1,aquarium.z);
  for (const [i,color] of ["peach","celadon","gold","lavender"].entries()) {
    art("south",color,ball(1.25,.66,.49),aquarium.x-4+i*2.72,aquarium.y+4.5+(i%2)*1.95,aquarium.z-.35+i*.47);
  }
  art("south","water",lathe([[0,0],[1,0],[1,.035],[0,.035]],20.5,8.6,54),-6,-12,177);
  walk("south_dock","wood",box(26,.36,4,.16),-9,-12.12,173);
  for (const id of world.fishing_spots) {
    const p=pointOrThrow(id);
    art("south","gold",circle(1.22,.069),p.x,p.y+.10,p.z);
  }
}

function annulus(rx, rz, innerRx, innerRz, height, depth, segments=96) {
  const positions=[],indices=[];
  for (const [x,z,y] of [[rx,rz,height],[innerRx,innerRz,height],[rx,rz,height-depth],[innerRx,innerRz,height-depth]]) {
    for (let i=0;i<segments;i++) {
      const a=i*tau/segments;
      positions.push(x*Math.cos(a),y,z*Math.sin(a));
    }
  }
  for (let a=0;a<segments;a++) {
    const b=(a+1)%segments;
    const i=a+segments,j=b+segments,k=a+segments*2,l=b+segments*2,m=a+segments*3,n=b+segments*3;
    indices.push(a,i,b,b,i,j,k,l,m,l,n,m,a,b,k,b,l,k,i,m,j,j,m,n);
  }
  const g=new T.BufferGeometry();
  g.setAttribute("position",new T.Float32BufferAttribute(positions,3));
  g.setIndex(indices);
  g.computeVertexNormals();
  return g;
}
function ramp(from,to,width,landing) {
  const dx=to.x-from.x,dz=to.z-from.z,length=Math.hypot(dx,dz);
  const forwardX=dx/length, forwardZ=dz/length;
  const positions=[];
  // Reach the track height before meeting its inner wall, then overlap on a level deck.
  for (const [distance, height] of [[0,from.y],[length-landing,to.y],[length,to.y]]) {
    for (const y of [height,height-.54]) {
      for (const side of [-width/2,width/2]) {
        positions.push(from.x+forwardX*distance-forwardZ*side,y,from.z+forwardZ*distance+forwardX*side);
      }
    }
  }
  const indices=[0,2,1,1,2,3,8,9,10,9,11,10];
  for (const a of [0,4]) {
    indices.push(
      a,a+1,a+4,a+4,a+1,a+5,
      a+2,a+6,a+3,a+3,a+6,a+7,
      a,a+4,a+2,a+2,a+4,a+6,
      a+1,a+3,a+5,a+5,a+3,a+7,
    );
  }
  const geometry=new T.BufferGeometry();
  geometry.setAttribute("position",new T.Float32BufferAttribute(positions,3));
  geometry.setIndex(indices);
  const faces=geometry.toNonIndexed();
  faces.computeVertexNormals();
  return faces;
}
const rc=race.center;
walk("sky_ring","road",annulus(race.radius_x,race.radius_z,race.radius_x-race.track_width,
  race.radius_z-race.track_width,rc.y,.92),rc.x,0,rc.z);
walk("race_access","road",ramp(race.ramp_from,race.ramp_to,race.ramp_width,race.ramp_landing_m));
for (const inset of [.5,race.track_width-.5]) {
  art("north","gold",annulus(race.radius_x-inset,race.radius_z-inset,race.radius_x-inset-.22,
    race.radius_z-inset-.22,rc.y+.03,.032),rc.x,0,rc.z);
}
for(let i=0;i<12;i++) {
  const a=i*tau/12, x=rc.x+(race.radius_x-2.0)*Math.cos(a), z=rc.z+(race.radius_z-2.0)*Math.sin(a);
  art("north","wood",box(.64,9.0,.64,.30),x,rc.y-5.35,z);
}
const start=pointOrThrow("race_start");
gate("north",start.x,start.y,start.z,7.0,4.35,"celadon");
if (!northSceneryOut || !values["omit-ferris-placeholder"]) {
  const wheel=pointOrThrow("ferris_wheel"), hub=wheel.y+13;
  art("north","cream",torus(9.30,.39,64),wheel.x,hub,wheel.z);
  art("north","gold",ball(.83,.83,.77),wheel.x,hub,wheel.z);
  for(let i=0;i<8;i++){
    const a=i*tau/8,x=wheel.x+9.3*Math.cos(a),y=hub+9.3*Math.sin(a);
    art("north","cream",tube([v(wheel.x,hub,wheel.z),v(x,y,wheel.z)],.082,1,6));
    art("north",i%2?"peach":"celadon",box(2.15,1.49,1.33,.54),x,y-.24,wheel.z);
  }
  for(const side of [-1,1]) art("north","wood",tube([v(wheel.x+side*3.5,wheel.y,wheel.z+.15),v(wheel.x,hub,wheel.z)],.47,1,9));
}
if (!northSceneryOut) {
  const altar=pointOrThrow("altar");
  art("north","cream",lathe([[0,0],[6.15,0],[6.34,.19],[5.87,.31],[5.6,.52],[0,.52]],1,1,56),altar.x,altar.y,altar.z);
  art("north","gold",circle(4.51,.09,52),altar.x,altar.y+.60,altar.z);
  for (const [i,slot] of world.altar_slots.entries()) {
    const p=pointOrThrow(slot.anchor_id);
    art("north",bellColors[i],lathe([[0,0],[.69,0],[.76,.12],[.62,.51],[.70,.67],[0,.67]],1,1,20),p.x,p.y+.52,p.z);
  }
}

for (const spot of world.photo_spots) {
  if (spot.id === "spot_05" || ((parkourSceneryOut || westSceneryOut) && spot.id === "spot_03")) continue;
  const anchor=anchors[spot.id], p=anchor.position;
  art(anchor.island,"gold",circle(1.47,.062),p.x,p.y+.054,p.z);
}
const materialsAtAnchor = new Map(world.collect_points.map(collect => [collect.id, collect.item]));
const physicalAreas = new Map(order.map(id=>[id,{...islands[id],depth:1}]));
for (const data of world.parkour) physicalAreas.set(data.id,data);
for (const id of Object.keys(anchors).sort()) {
  const a=anchors[id], p=a.position;
  if (a.surface===a.island) {
    const i=islands[a.island];
    const radius=Math.hypot((p.x-i.center.x)/i.radius_x,(p.z-i.center.z)/i.radius_z);
    if(radius>.94||p.y!==i.center.y) throw Error("Anchor is outside the supported terrace: "+id);
  } else if (a.surface.startsWith("parkour_")) {
    const slab=physicalAreas.get(a.surface), center=pointOrThrow(a.surface);
    if(!slab||Math.abs(p.x-center.x)>slab.width/2-.3||Math.abs(p.z-center.z)>slab.depth/2-.3||p.y!==center.y) {
      throw Error("Parkour anchor is outside its landing: "+id);
    }
  } else if (a.surface==="sky_ring") {
    const x=p.x-rc.x,z=p.z-rc.z;
    if(Math.hypot(x/race.radius_x,z/race.radius_z)>=1||Math.hypot(x/(race.radius_x-race.track_width),z/(race.radius_z-race.track_width))<=1||p.y!==rc.y) {
      throw Error("Race anchor is outside the track: "+id);
    }
  }
  const node=group(markers,id);
  node.position.set(p.x,p.y,-p.z);
  const material = materialsAtAnchor.get(id);
  if (material) {
    const tint = material === "mat_starsand" ? "gold" : "celadon";
    mesh(node, "material_pickup", reflect(new T.OctahedronGeometry(.42).translate(0,.43,0)), tint);
  }
}
for (const id of order) {
  const arrival=pointOrThrow(world.teleport_destinations[id]);
  for(const pad of portals){
    if(anchors[pad.id].island !== id) continue;
    const p=pointOrThrow(pad.id);
    if(Math.hypot(arrival.x-p.x,arrival.z-p.z)<2*world.world.teleport_radius_m) {
      throw Error("Teleport arrival overlaps a portal: "+pad.id);
    }
  }
}
for (const id of order) {
  const area = group(decoration, id+"_landmarks");
  for (const [key, geos] of batches) {
    const [island,color]=key.split("/");
    if(island===id) mesh(area,id+"_art_"+color,mergeGeometries(geos),color);
  }
}

const lower=[Math.min(...order.map(id=>islands[id].center.x-islands[id].radius_x)),
  Math.min(...order.map(id=>islands[id].center.z-islands[id].radius_z))];
const upper=[Math.max(...order.map(id=>islands[id].center.x+islands[id].radius_x)),
  Math.max(...order.map(id=>islands[id].center.z+islands[id].radius_z))];
const span=upper.map((value,i)=>value-lower[i]);
if(!span.every(d=>d>=world.world.min_span_m&&d<=world.world.max_span_m)) throw Error("Map span is outside the planned range.");
const manifest={
  title:world.title, coordinate_system:"editor_m_y_up", span_x_m:span[0], span_z_m:span[1],
  walk_meshes:walkIds, triangles:triangleCount, island_order:order, islands, portals, race,
  destinations:world.teleport_destinations, spawn:anchors.spawn.position,
  anchors:Object.fromEntries(Object.entries(anchors).map(([id,a])=>[id,{...a,editor_position_m:[a.position.x,a.position.y,a.position.z]}])),
};
if (northSceneryOut) {
  const scenery = new T.Scene();
  scenery.add(decoration.getObjectByName("north_landmarks"));
  const glb = Buffer.from(await new GLTFExporter().parseAsync(scenery,{binary:true}));
  await writeFile(northSceneryOut, glb);
  process.exit(0);
}
if (westSceneryOut || southSceneryOut) {
  const scenery = new T.Scene();
  scenery.add(decoration.getObjectByName(westSceneryOut ? "west_landmarks" : "south_landmarks"));
  const glb = Buffer.from(await new GLTFExporter().parseAsync(scenery,{binary:true}));
  await writeFile(westSceneryOut || southSceneryOut, glb);
  process.exit(0);
}
if (parkourSceneryOut) {
  // Only substitute the two island scenery groups and the six new landing surfaces.
  const detail = new T.Scene();
  const replacement = group(detail, "parkour_scenery");
  for (const name of ["east_landmarks", "west_landmarks"]) {
    replacement.add(decoration.getObjectByName(name));
  }
  const collision = group(replacement, "parkour_collision");
  material("hidden_landing", "#FFF8EE", 0, {transparent:true, opacity:0, depthWrite:false});
  for (const stage of world.parkour) {
    const p = pointOrThrow(stage.id);
    if (stage.kind === "bounce") {
      const support = lathe([[0,-.30],[2.54,-.30],[2.66,-.20],[2.66,-.025],[2.58,0],[0,0]],
        1,.776,39);
      mesh(collision,"land_"+stage.id,reflect(support.translate(p.x,p.y+.018,p.z)),"hidden_landing");
    }
    if (stage.kind === "moving") {
      const support = annulus(2.72,2.72,.84,.84,p.y,.23);
      mesh(collision,"land_"+stage.id,reflect(support.translate(p.x,0,p.z)),"hidden_landing");
    }
  }
  const patch = Buffer.from(await new GLTFExporter().parseAsync(detail,{binary:true}));
  await writeFile(parkourSceneryOut,patch);
  process.exit(0);
}
const glb=Buffer.from(await new GLTFExporter().parseAsync(scene,{binary:true}));
const files=[
  ["phase1_whitebox.glb",glb],
  ["phase1_layout.json",Buffer.from(JSON.stringify(manifest,null,2)+"\n")],
];
const output=join(root,"scenes");
if(!values.check) await mkdir(output,{recursive:true});
for (const [name,contents] of files) {
  const path=join(output,name);
  if(values.check) {
    if(!contents.equals(await readFile(path))) throw Error(name+" is stale");
  } else await writeFile(path,contents);
}
console.log(JSON.stringify({span_m:span,walk_meshes:walkIds.length,anchors:Object.keys(anchors).length,triangles:triangleCount}));
