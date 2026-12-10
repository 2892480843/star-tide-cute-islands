import fs from "node:fs/promises";
import path from "node:path";
import { pathToFileURL } from "node:url";
import { chimeParts, displayParts, planPropModels, propMaterials } from "./star_tide_prop_models.mjs";

const [threeDirectory, output, mode, part] = process.argv.slice(2);
const readScene = async (name) => JSON.parse(await fs.readFile(new URL("../scenes/" + name, import.meta.url)));
const direction = await readScene("star_tide_art_direction.json");
if (threeDirectory === "--prompt") {
  const prompt = direction.asset_prompts[output];
  if (!prompt) throw new Error("Expected a category: " + Object.keys(direction.asset_prompts).join(", "));
  console.log(direction.prompt_prefix + "\n" + prompt + "\n避免 " + direction.negative_prompt);
  process.exit(0);
}
const workshopParts = { building: "lantern_workshop", furnace: "workshop_furnace_art" };
const workshopModels = Object.values(workshopParts);
const wishStageParts = { building: "wish_pavilion", table: "wish_stone_table" };
const wishStageTop = .108;
const pavilionParts = { building: "wind_pavilion", moon: "visual_moon_gate", abutment: "terrace_crown_west" };
const pavilionModels = [pavilionParts.building, pavilionParts.moon];
const altarParts = {
  dais: "observatory",
  ring: "observatory_star_ring",
  lantern: "visual_altar_slot_sky_lantern",
  kite: "visual_altar_slot_cloud_kite",
  bell: "visual_altar_slot_celadon_bell",
};
const altarModels = Object.values(altarParts);
const altarTop = .218;
const lotusModels = Array.from({ length: 4 }, (_, index) => "visual_lotus_pad_0" + (index + 1));
const propParts = { ...chimeParts, ...displayParts };
const propModels = Object.values(propParts);
const partsByMode = {
  "--workshop": workshopParts, "--pavilion": pavilionParts, "--altar": altarParts,
  "--wish-stage": wishStageParts, "--props": propParts,
};
const parts = partsByMode[mode];
if (!threeDirectory || !output || (mode && mode !== "--cloud-arch" && mode !== "--lotus" && !parts)
  || (part && (!parts || !Object.hasOwn(parts, part)))) {
  throw new Error("Usage: node build_phase5_art.mjs <three directory> <output.glb> [--cloud-arch | --workshop [building|furnace] | --pavilion [building|moon|abutment] | --altar [dais|ring|lantern|kite|bell] | --lotus | --wish-stage [building|table] | --props [indigo|celadon|amber|paper|star|crane|bell|mount]] or --prompt <category>");
}
let selection;
if (mode === "--cloud-arch") selection = ["cloud_arch"];
if (mode === "--lotus") selection = [lotusModels[0]];
if (parts) selection = part ? [parts[part]] : (mode === "--pavilion" ? pavilionModels : Object.values(parts));
const propLibrary = mode === "--props" && !part;
if (propLibrary) selection = Object.values(displayParts);

const load = (file) => import(pathToFileURL(path.join(threeDirectory, file)).href);
const T = await load("build/three.module.js");
const { mergeGeometries, mergeVertices } = await load("examples/jsm/utils/BufferGeometryUtils.js");
const { RoundedBoxGeometry } = await load("examples/jsm/geometries/RoundedBoxGeometry.js");
const { GLTFExporter } = await load("examples/jsm/exporters/GLTFExporter.js");
const { geometry: budget, palette } = direction;
const { anchors, surfaces } = await readScene("phase1_anchors.json");

globalThis.FileReader ??= class {
  async readAsArrayBuffer(blob) {
    this.result = await blob.arrayBuffer();
    this.onloadend?.();
  }
};

const materialSettings = {
  wood: [palette.wood], roof: [palette.jade], glaze: [palette.teal_shadow], cream: [palette.cream],
  gate_roof: ["#43BDD9"], gate_eave: ["#327B9D"],
  workshop_roof: ["#48C3DC"], workshop_eave: ["#337F9E"],
  pavilion_roof: ["#47BCD9"], pavilion_eave: ["#347D9F"],
  wish_roof: ["#44C3DA"], wish_eave: ["#327F9B"], wish_inlay: ["#EAB776", .14],
  wish_amber: ["#FFD077", .57],
  bronze: ["#805334"], bronze_rim: ["#B9824C"], firebox: ["#352333"], starlight: ["#FFE39C", .78],
  altar_glass: ["#4DBBD5"], altar_socket: ["#397C9A"],
  chart_gold: [palette.gold, .54], armillary_gold: ["#F8C874", .26],
  lotus_base: ["#377A9A"], lotus_outer: ["#51BFD8"], lotus_inner: ["#87DCE5"],
  lotus_heart: ["#3689AA"], lotus_star: ["#FFD17B", .64],
  petal: [palette.petal], lilac: [palette.lilac], stone: [palette.stone], trim: [palette.indigo_trim],
  cloud: [palette.cloud], cloud_rose: [palette.cloud_rose], cloud_pearl: [palette.cloud_pearl],
  paving_rose: [palette.paving_rose], paving_sand: [palette.paving_sand],
  blue_bell: ["#7B87E2"], lacquer: ["#BD7760"],
  amber: [palette.amber, 0.66], gold: [palette.gold, 0.42], glow: [palette.jade, 0.21],
  ...propMaterials,
};
const materials = Object.fromEntries(Object.entries(materialSettings).map(([name, [base, glow = 0, properties]]) => [
  name,
  new T.MeshStandardMaterial({
    name, color: base, roughness: 0.86, metalness: 0, vertexColors: true,
    emissive: new T.Color(base).multiplyScalar(glow),
    ...properties,
  }),
]));
// Each straight rail is a separate mesh so its static collider never fills the balcony opening.
const pavilionRails = ["balcony_outer_rail", "balcony_east_rail", "balcony_west_rail", "stair_east_rail", "stair_west_rail"];
for (const rail of pavilionRails) materials[rail] = materials.wood;
materials.altar_steps = materials.cream;
materials.wish_floor = materials.cream;
materials.wish_guardrail = materials.wood;
const scene = new T.Scene();
scene.name = "star_tide_cartoon";
const art = new T.Group();
art.name = "star_tide_cartoon_shells";
scene.add(art);
const report = {};
const v = (x, y, z) => new T.Vector3(x, y, z);
const tau = Math.PI * 2;
const reflection = new T.Matrix4().makeScale(1, 1, -1);

function finishMesh(geometry, tint) {
  geometry = geometry.index ? geometry.toNonIndexed() : geometry;
  geometry.deleteAttribute("uv");
  geometry.computeBoundingBox();
  const { min, max } = geometry.boundingBox;
  geometry.applyMatrix4(reflection);
  const { position, normal } = geometry.attributes;
  const dye = geometry.getAttribute("color");
  const rgb = new Float32Array(position.count * 3);
  const paint = new T.Color();
  const base = new T.Color();
  const { array: points } = position;
  const { array: normals } = normal;
  const surfaceAttributes = dye ? [points, normals, dye.array] : [points, normals];
  for (let i = 0; i < position.count; i += 3) {
    // Export in glTF coordinates. Mirroring reverses triangle winding.
    for (const values of surfaceAttributes) {
      for (let c = 0; c < 3; c++) {
        const a = (i + 1) * 3 + c;
        const b = (i + 2) * 3 + c;
        [values[a], values[b]] = [values[b], values[a]];
      }
    }
    for (let j = i; j < i + 3; j++) {
      const u = (position.getX(j) - min.x) / Math.max(0.01, max.x - min.x);
      const y = (position.getY(j) - min.y) / Math.max(0.01, max.y - min.y);
      const normalFill = 0.025 * Math.max(0, normal.getY(j));
      const weight = (0.80 + 0.13 * y + normalFill + 0.018 * Math.cos(u * Math.PI)) * tint;
      paint.setRGB(weight, weight * (0.984 + y * 0.012), Math.min(1, weight * (1.024 - y * 0.024)));
      if (dye) paint.multiply(base.fromBufferAttribute(dye, j));
      paint.toArray(rgb, j * 3);
    }
  }
  geometry.setAttribute("color", new T.BufferAttribute(rgb, 3));
  return geometry;
}

function plan(name, contact, core, design, details = {}, meshNames = {}) {
  if (selection && !selection.includes(name)) return;
  const batches = {};
  function add(paletteId, geo, x, y, z, tint = 1) {
    (batches[paletteId] ??= []).push(finishMesh(geo.translate(x, y, z), tint));
  }
  function box(color, x, y, z, w, h, d, bevel = .16, segments = 1, turn = 0) {
    const geo = new RoundedBoxGeometry(w, h, d, segments, bevel);
    if (turn) geo.rotateY(turn);
    add(color, geo, x, y, z);
  }
  function oval(color, x, y, z, w, h, d, sides = 16, rings = 10, turn = 0) {
    const geo = new T.SphereGeometry(1, sides, rings).scale(w / 2, h / 2, d / 2);
    if (turn) geo.rotateY(turn);
    add(color, geo, x, y, z);
  }
  function lathe(color, x, y, z, profile, sides = 24) {
    add(color, new T.LatheGeometry(profile.map(([r, h]) => new T.Vector2(r, h)), sides), x, y, z);
  }
  function ring(color, x, y, z, radius, tube, flat = true, sides = 64, round = 8) {
    const geo = new T.TorusGeometry(radius, tube, round, sides);
    if (flat) geo.rotateX(Math.PI / 2);
    add(color, geo, x, y, z);
  }
  function tube(color, points, radius, segments = 24, sides = 8) {
    const curve = points.length === 2 ? new T.LineCurve3(...points) : new T.CatmullRomCurve3(points);
    add(color, new T.TubeGeometry(curve, segments, radius, sides, false), 0, 0, 0);
  }
  design({ add, box, oval, lathe, ring, tube });

  const root = new T.Group();
  root.name = name;
  root.position.set(contact[0], contact[1], -contact[2]);
  art.add(root);
  let tris = 0;
  for (const [paletteId, geometries] of Object.entries(batches)) {
    const geometry = mergeVertices(mergeGeometries(geometries));
    if (name === "cloud_arch" || workshopModels.includes(name) || Object.values(pavilionParts).includes(name)
      || altarModels.includes(name) || lotusModels.includes(name) || propModels.includes(name)
      || Object.values(wishStageParts).includes(name)) {
      // Lathe caps collapse one triangle per radial segment at the axis.
      const { position } = geometry.attributes;
      const original = geometry.index.array;
      const indices = [];
      const origin = v(0, 0, 0), edgeA = v(0, 0, 0), edgeB = v(0, 0, 0);
      for (let i = 0; i < original.length; i += 3) {
        const a = original[i], b = original[i + 1], c = original[i + 2];
        origin.fromBufferAttribute(position, a);
        edgeA.fromBufferAttribute(position, b).sub(origin);
        edgeB.fromBufferAttribute(position, c).sub(origin);
        if (edgeA.cross(edgeB).lengthSq() > 1e-16) indices.push(a, b, c);
      }
      geometry.setIndex(indices);
    }
    tris += geometry.index.count / 3;
    const mesh = new T.Mesh(geometry, materials[paletteId]);
    mesh.name = meshNames[paletteId] ?? name + "_" + paletteId;
    root.add(mesh);
  }
  const upperLimit = details.triangle_limit ?? (core ? budget.core_triangles_max : budget.prop_triangles_exclusive_max - 1);
  const lowerLimit = details.triangle_minimum ?? budget.core_triangles_min;
  const valid = tris <= upperLimit && (!core || tris >= lowerLimit);
  if (!valid) throw new Error(name + " has " + tris + " triangles");
  report[name] = { triangles: tris, meshes: root.children.length, contact, core, ...details };
}

const anchorAt = (id) => anchors[id].editor_position_m;
const minimumDoorHeight = budget.design_avatar_height_m * budget.door_height_avatar_multiplier;

function stoneFoot(o, x, z, width = .72, depth = .76) {
  o.box("stone", x, .085, z, width, .17, depth, .09);
  o.box("cream", x, .23, z, width * .84, .26, depth * .82, .13);
}

function post(o, x, z, height, radius = .36, base = 0, sides = 24) {
  o.lathe("wood", x, base, z, [
    [0, 0], [radius * 1.08, 0], [radius * 1.31, .13], [radius * 1.23, .24],
    [radius * .99, .34], [radius * .93, .51], [radius * 1.03, height * .63],
    [radius * .99, height - .31], [radius * 1.12, height - .18], [radius * 1.23, height - .07],
    [radius, height], [0, height],
  ], sides);
  o.ring("cream", x, base + .36, z, radius * 1.02, .049, true, sides, 6);
  o.box("glaze", x, base + height - .15, z, radius * 3.0, .38, radius * 3.15, .16);
}

function cloudRelief(o, x, y, z, width, color) {
  o.oval(color, x, y, z, width, width * .32, .24, 16, 8);
  o.oval(color, x - width * .19, y + width * .11, z + .02, width * .37, width * .32, .25, 14, 7);
  o.oval(color, x + width * .05, y + width * .15, z, width * .47, width * .39, .27, 14, 7);
}

function roundedArch(o, z, clearWidth, clearHeight, sides = "cream") {
  if (clearHeight < minimumDoorHeight) throw new Error("Door clearance");
  const half = clearWidth / 2;
  const top = Array.from({ length: 13 }, (_, i) => {
    const a = Math.PI * i / 12;
    return v(half * Math.cos(a), clearHeight + .23 - .80 + .80 * Math.sin(a), z);
  });
  o.tube(sides, [v(half, .22, z), top[0]], .21, 1, 12);
  o.tube(sides, [v(-half, .22, z), top[12]], .21, 1, 12);
  o.tube(sides, top, .215, 40, 10);
  for (const s of [-1, 1]) o.oval(sides, s * half, top[0].y, z, .42, .42, .42, 12, 8);
}

function roof(o, width, depth, y, zCenter, decorations, detail = 1, tall = 1.56, cx = 0,
  { tileColor = "roof", shadeColor = "glaze", tileRadius = Math.min(.10, width / decorations * .18), tileSegments, tileSides } = {}) {
  const compact = detail !== 1;
  const nx = compact ? 18 : 34;
  const nz = compact ? 10 : 17;
  const edgeSegments = compact ? 16 : 26;
  function profile(x, along) {
    return y + tall * (1 - along) ** 1.95 + .52 * Math.abs(x) ** 7 * (.43 + along * .57) + .18 * along ** 6;
  }
  for (const side of [-1, 1]) {
    function shell(color, columns, rows, lower) {
      const points = [], indices = [];
      for (let j = 0; j <= rows; j++) {
        const along = j / rows;
        for (let i = 0; i <= columns; i++) {
          const x = 2 * i / columns - 1;
          points.push(cx + x * width, profile(x, along) - lower, zCenter + side * along * depth);
          if (i < columns && j < rows) {
            const a = j * (columns + 1) + i;
            const b = a + columns + 1;
            if ((side === 1) !== (lower > 0)) indices.push(a, b, a + 1, a + 1, b, b + 1);
            else indices.push(a, a + 1, b, a + 1, b + 1, b);
          }
        }
      }
      const mesh = new T.BufferGeometry();
      mesh.setAttribute("position", new T.Float32BufferAttribute(points, 3));
      mesh.setIndex(indices);
      mesh.computeVertexNormals();
      o.add(color, mesh, 0, 0, 0);
    }
    shell(tileColor, nx, nz, 0);
    shell(shadeColor, compact ? 10 : 14, compact ? 5 : 8, .215);
    const eave = Array.from({ length: 15 }, (_, i) => {
      const x = 2 * i / 14 - 1;
      return v(cx + x * width, profile(x, 1) - .025, zCenter + side * depth);
    });
    o.tube("cream", eave, .178, edgeSegments, compact ? 6 : 10);
    o.tube(shadeColor, eave.map((p) => p.clone().add(v(0, -.21, -side * .04))), .155, edgeSegments, compact ? 6 : 8);
    for (const edge of [-1, 1]) {
      const curl = [0, .21, .46, .70, .90, 1].map((q) =>
        v(cx + edge * width, profile(edge, q), zCenter + side * q * depth));
      o.tube(shadeColor, curl, .17, compact ? 13 : 22, compact ? 6 : 10);
      o.oval("cream", cx + edge * (width - .03), curl[5].y + .06, curl[5].z, .43, .40, .43,
        compact ? 12 : 16, compact ? 6 : 10);
    }
    // Broad rounded seams make the roof read as glazed clay rather than small tiles.
    for (let j = 0; j < decorations; j++) {
      const x = 2 * (j + 1) / (decorations + 1) - 1;
      const path = [.025, .15, .30, .46, .62, .78, .91, .98]
        .map((q) => v(cx + x * width, profile(x, q) + .018, zCenter + side * depth * q));
      o.tube(tileColor, path, tileRadius, tileSegments ?? (compact ? 6 : 12), tileSides ?? (compact ? 5 : 6));
    }
  }
  const ridge = [-1, -.66, -.33, 0, .33, .66, 1].map((x) => v(cx + x * width, profile(x, 0) + .08, zCenter));
  o.tube(shadeColor, ridge, .20, compact ? 16 : 28, compact ? 6 : 10);
  for (const sign of [-1, 1]) {
    o.oval("cream", cx + sign * (width - .25), profile(sign, 0) + .24, zCenter, .56, .45, .53,
      compact ? 12 : 16, compact ? 6 : 10);
  }
}

function cloudArch() {
  const postOffset = 3.10;
  const footWidth = 1.22;
  const beamY = 5.49;
  const pendantZ = -.47;
  const lowerCapY = 4.38;
  const lowerCapHeight = .18;
  const clearHeight = lowerCapY - lowerCapHeight / 2;
  if (clearHeight < minimumDoorHeight) throw new Error("Cloud arch door clearance");

  plan("cloud_arch", anchorAt("cloud_arch"), true, (o) => {
    for (const sign of [-1, 1]) {
      const x = sign * postOffset;
      o.box("cream", x, .20, 0, footWidth, .40, 1.30, .17, 2);
      o.box("cream", x, .43, 0, 1.03, .26, 1.09, .12, 2);
      o.lathe("wood", x, .52, 0, [
        [0, 0], [.40, 0], [.51, .08], [.54, .23], [.49, .38], [.45, .57],
        [.47, 2.44], [.50, 4.22], [.57, 4.57], [.55, 4.76], [.44, 4.85], [0, 4.85],
      ], 28);
      o.ring("cream", x, .68, 0, .511, .040, true, 28, 6);
      o.box("wood", x, 5.21, 0, 1.17, .48, 1.09, .17);
      o.oval("wood", x, 5.45, -.49, .65, .53, .28, 16, 8);
    }

    // The fascia closes the roof underside and ties the posts and pendants to the span.
    o.box("wood", 0, beamY, 0, 7.26, .55, .96, .17);
    o.box("wood", 0, 5.72, 0, 7.49, .27, 2.36, .12);
    roof(o, 3.91, 1.36, 5.82, 0, 9, 1, .98, 0, {
      tileColor: "gate_roof", shadeColor: "gate_eave", tileRadius: .235,
    });

    const paperProfile = Array.from({ length: 15 }, (_, i) => {
      const angle = Math.PI * i / 14;
      const rib = i % 2 === 0 ? 1 : .978;
      return [.43 * Math.sin(angle) * rib, -.37 * Math.cos(angle)];
    });
    for (const x of [-2.20, -1.08, 1.08, 2.20]) {
      o.lathe("amber", x, 4.75, pendantZ, paperProfile, 20);
      o.oval("wood", x, lowerCapY, pendantZ, .28, lowerCapHeight, .28, 14, 7);
      o.oval("wood", x, 5.10, pendantZ, .31, .16, .31, 14, 7);
      o.tube("wood", [v(x, 5.14, pendantZ), v(x, 5.32, pendantZ)], .053, 1, 10);
    }

    for (const x of [-.17, .17]) {
      o.tube("wood", [v(x, 4.95, -.52), v(x, 5.31, -.45)], .035, 1, 8);
    }
    cloudRelief(o, 0, 4.84, -.53, .86, "cream");
    o.tube("gate_eave", [
      v(-.28, 4.81, -.635), v(-.17, 4.81, -.645), v(-.06, 4.87, -.645),
      v(.03, 4.87, -.65), v(.09, 4.83, -.645), v(.27, 4.83, -.64),
    ], .025, 18, 6);
  }, {
    triangle_limit: 20000,
    door_height_m: clearHeight,
    door_width_m: 2 * postOffset - footWidth,
    lantern_count: 4,
  });
}

function wishTerrace() {
  const halfWidth = 5.65, halfDepth = 7.52, radius = 1.87;
  const vertices = [], indices = [];
  // The shallow perimeter rises gently out of the existing terrace.
  const profile = [
    [.22, -.125], [.052, -.078], [0, -.024], [.024, .015], [.088, .035], [.188, .041],
    [.31, .041], [.38, .053], [.49, .076], [.60, .081], [.76, .081], [.87, wishStageTop],
  ];
  const cornerSteps = 12;
  const perimeter = 4 * (cornerSteps + 1);
  for (const [inset, y] of profile) {
    for (const [corner, [sx, sz]] of [[1,1],[-1,1],[-1,-1],[1,-1]].entries()) {
      for (let step = 0; step <= cornerSteps; step++) {
        const a = (corner + step / cornerSteps) * Math.PI / 2;
        vertices.push(sx * (halfWidth - radius) + (radius - inset) * Math.cos(a), y,
          sz * (halfDepth - radius) + (radius - inset) * Math.sin(a));
      }
    }
  }
  for (let level = 0; level < profile.length - 1; level++) {
    for (let i = 0; i < perimeter; i++) {
      const a = level * perimeter + i;
      const b = level * perimeter + (i + 1) % perimeter;
      indices.push(a, a + perimeter, b, b, a + perimeter, b + perimeter);
    }
  }
  const topCenter = vertices.length / 3;
  vertices.push(0, wishStageTop, 0, 0, profile[0][1], 0);
  const start = (profile.length - 1) * perimeter;
  for (let i = 0; i < perimeter; i++) {
    const next = (i + 1) % perimeter;
    indices.push(topCenter, start + next, start + i, topCenter + 1, i, next);
  }
  const geometry = new T.BufferGeometry();
  geometry.setAttribute("position", new T.Float32BufferAttribute(vertices, 3));
  geometry.setIndex(indices);
  geometry.computeVertexNormals();
  return geometry;
}

function wishPavilion() {
  const centerX = 1.90, roofZ = -5.07, w = 4.92, d = 1.76, beamY = 4.60;
  const floorY = wishStageTop;
  plan(wishStageParts.building, anchorAt("wish_launch"), true, (o) => {
    o.add("wish_floor", wishTerrace(), centerX, 0, .05);
    for (const sign of [-1, 1]) {
      const x = centerX + sign * 3.88;
      for (const side of [-1, 1]) {
        const z = roofZ + side * 1.24;
        o.lathe("cream", x, floorY, z, [
          [0,0],[.40,0],[.49,.064],[.475,.145],[.389,.228],[.365,.288],[0,.29],
        ], 24);
        post(o, x, z, beamY - .29, .327, floorY + .28, 24);
      }
      o.box("wood", x, beamY - .06, roofZ, .47, .48, 2.92, .18);
    }
    for (const side of [-1,1]) {
      const z = roofZ + side * 1.24;
      o.box("wood", centerX, beamY, z, 8.45, .47, .51, .17);
      cloudRelief(o, centerX, beamY + .04, z + side * .28, 1.56, "cream");
    }
    roof(o, w, d, 4.86, roofZ, 16, 1, 1.27, centerX,
      { tileColor: "wish_roof", shadeColor: "wish_eave", tileRadius: .088, tileSegments: 8, tileSides: 5 });

    const front = roofZ + 1.53;
    for (const offset of [-3.28,-1.88,1.88,3.28]) {
      const x = centerX + offset;
      o.tube("wish_inlay", [v(x,4.595,front-.18),v(x,4.42,front)], .023, 1, 7);
      o.lathe("wish_amber", x, 4.12, front, [
        [0,-.294],[.145,-.284],[.255,-.22],[.342,-.115],[.366,.008],[.343,.135],[.251,.239],[.142,.292],[0,.302],
      ], 26);
      o.lathe("wish_inlay", x, 4.12, front, [
        [0,-.322],[.145,-.322],[.176,-.296],[.162,-.265],[.088,-.251],[0,-.251],
      ], 20);
      o.ring("wish_inlay", x, 4.392, front, .188, .026, true, 24, 6);
    }

    const launchBand = wishStageTop + .013;
    for (const radius of [1.68, 1.91]) o.ring("wish_inlay", 0, launchBand, 0, radius, .018, true, 60, 6);
    o.add("wish_inlay", roundedStar(.655, .009, .012).rotateX(-Math.PI / 2), 0, launchBand, 0);
    const [launchX, , launchZ] = anchorAt("wish_launch");
    const [photoX, , photoZ] = anchorAt("spot_02");
    o.ring("wish_inlay", photoX-launchX, launchBand, photoZ-launchZ, 1.53, .017, true, 52, 6);
    for (const x of [photoX-launchX-.68, photoX-launchX+.68]) {
      o.add("wish_inlay", roundedStar(.132, .009, .010).rotateX(-Math.PI / 2), x, launchBand, photoZ-launchZ);
    }

    const rail = [[4.63,7.18],[5.62,6.86],[6.53,6.32],[7.07,5.48]];
    for (const height of [.49,.965]) {
      o.tube("wish_guardrail", rail.map(([x,z]) => v(x, height+floorY,z)), height < .6 ? .063 : .094, 23, 9);
    }
    for (const [x,z] of rail) {
      o.lathe("wish_guardrail", x, .041, z, [
        [0,0],[.157,0],[.159,.110],[.113,.205],[.107,.79],[.142,.914],[.125,1.02],[0,1.05],
      ], 16);
      o.oval("wish_amber", x, 1.171, z, .24,.23,.24,14,8);
    }
  }, { door_height_m: 4.25, terrace_width_m: 11.3, terrace_depth_m: 15.04, terrace_height_m: wishStageTop,
    lantern_count: 4 }, { wish_floor: "wish_terrace_walk", wish_guardrail: "wish_terrace_guardrail" });
}

function railing(o, name, start, finish, height = .94) {
  const at = (t, y) => start.clone().lerp(finish, t).add(v(0, y, 0));
  o.tube(name, [at(0, height), at(1, height)], .109, 1, 10);
  o.tube(name, [at(0, height * .48), at(1, height * .48)], .089, 1, 8);
  const bays = Math.ceil(start.distanceTo(finish) / 1.35);
  for (let i = 0; i <= bays; i++) {
    const base = at(i / bays, height * .53);
    o.box(name, base.x, base.y, base.z, .22, height * 1.04, .22, .08);
  }
}

function windPavilion() {
  const origin = [-66, 4.5, 12];
  const local = (x, y, z) => v(x - origin[0], y - origin[1], z - origin[2]);
  const roofColors = { tileColor: "pavilion_roof", shadeColor: "pavilion_eave", tileRadius: .213 };
  plan(pavilionParts.building, origin, true, (o) => {
    for (const x of [-5.43, -.50, 4.89]) {
      for (const z of [-4.92, 4.96]) {
        o.box("cream", x, -4.35, z, 1.02, .30, 1.00, .14);
        o.lathe("wood", x, -4.24, z, [
          [0, 0], [.43, 0], [.49, .14], [.40, .38], [.40, 2.9],
          [.48, 3.75], [.36, 4.16], [0, 4.16],
        ], 18);
        o.box("wood", x, -.43, z, 1.03, .42, .86, .16);
      }
    }
    for (const x of [-5.43, 4.89]) {
      o.box("wood", x, -.47, .04, .53, .47, 10.34, .19);
    }
    for (const z of [-4.92, 4.96]) {
      o.box("wood", -.27, -.51, z, 11.27, .43, .70, .17);
    }
    for (const x of [-5.36, 4.82]) {
      // The lower gallery remains open at both ends and through the middle chime bay.
      o.box("cream", x, -3.52, -.39, .55, 1.96, 5.73, .22, 2);
      o.box("cream", x, -2.46, -.39, .70, .28, 5.94, .13);
    }
    roof(o, 6.58, 6.61, -.67, .24, 10, 2, .32, -.32, { ...roofColors, tileRadius: .145 });

    for (const [x,z] of [[-5.78,-3.52],[4.57,-3.52],[-5.78,5.25],[.86,5.25],[4.57,5.25]]) {
      o.box("cream", x, .17, z, .93, .34, .91, .15);
      o.lathe("wood", x, .29, z, [
        [0, 0], [.42, 0], [.45, .14], [.35, .37], [.36, 3.65],
        [.42, 4.20], [.39, 4.45], [0, 4.45],
      ], 18);
      o.box("wood", x, 4.54, z, .94, .46, .82, .16);
    }
    o.box("cream", -6.02, 1.29, 1.27, .46, 2.58, 6.90, .22, 2);
    o.box("cream", 4.65, .69, 1.20, .47, 1.38, 6.73, .20, 2);
    o.box("cream", -6.04, 2.24, 5.49, .58, 4.48, .54, .20, 2);
    o.box("cream", 2.57, 2.22, 5.49, 4.56, 4.44, .54, .23, 2);
    o.box("pavilion_eave", 2.56, 2.88, 5.80, 2.06, 1.49, .20, .095, 2);
    for (const shift of [-.50, 0, .50]) {
      o.box("wood", 2.56 + shift, 2.88, 5.91, .080, 1.33, .091, .039);
    }
    o.box("wood", 2.56, 2.88, 5.91, 1.98, .087, .105, .040);
    o.box("cream", 2.56, 2.11, 5.86, 2.24, .21, .39, .099);
    o.box("wood", -.38, 4.54, 5.32, 11.55, .39, .68, .17);
    o.box("wood", -.38, 4.59, .91, 11.53, .26, 8.41, .117);
    roof(o, 6.05, 4.69, 4.65, 1.04, 10, 2, 1.13, -.42, { ...roofColors, tileSegments: 9, tileSides: 7 });
    for (const x of [-5.48, .57, 4.20]) {
      swagLantern(o, x, 3.99, 5.78, .92);
      o.tube("wood", [v(x, 4.27, 5.72), v(x, 4.67, 5.59)], .035, 1, 8);
    }

    const stair = surfaces.find(({id}) => id === "west_ramp");
    const {x, y, z} = stair.position;
    const slope = (stair.end_y - y) / stair.depth;
    const stepDepth = stair.depth / 15;
    const slopeMatrix = new T.Matrix4().set(1, 0, 0, 0, 0, 1, slope, 0, 0, 0, 1, 0, 0, 0, 0, 1);
    for (let i = 0; i < 15; i++) {
      const along = (i + .5) * stepDepth;
      const tread = new RoundedBoxGeometry(2.55, .094, stepDepth - .081, 1, .045).applyMatrix4(slopeMatrix);
      const point = local(x, y + along * slope + .016, z + along);
      o.add(i % 3 ? "cream" : "paving_sand", tread, point.x, point.y, point.z);
    }
    for (const sign of [-1, 1]) {
      const edge = x + sign * 1.405;
      railing(o, sign < 0 ? "stair_west_rail" : "stair_east_rail",
        local(edge, y, z + .06), local(edge, stair.end_y, z + stair.depth - .06));
    }
    const left = -72.86, right = -64.14, outer = 20.865;
    railing(o, "balcony_west_rail", local(left, 4.5, 17.98), local(left, 4.5, outer), .90);
    railing(o, "balcony_east_rail", local(right, 4.5, 17.98), local(right, 4.5, outer), .90);
    railing(o, "balcony_outer_rail", local(left, 4.5, outer), local(right, 4.5, outer), .84);
  }, { triangle_minimum: 15000, triangle_limit: 28000, stair_clear_width_m: 2.59, balcony_width_m: 9 });
}

function moonGate() {
  plan(pavilionParts.moon, anchorAt("moon_gate"), false, (o) => {
    // The circular opening is cut through the plaster, including the deep reveal.
    const wall = new T.Shape();
    wall.moveTo(-2.92, -.21);
    wall.lineTo(2.92, -.21);
    wall.quadraticCurveTo(3.17, -.21, 3.17, .04);
    wall.lineTo(3.17, 4.39);
    wall.quadraticCurveTo(3.17, 4.64, 2.92, 4.64);
    wall.lineTo(-2.92, 4.64);
    wall.quadraticCurveTo(-3.17, 4.64, -3.17, 4.39);
    wall.lineTo(-3.17, .04);
    wall.quadraticCurveTo(-3.17, -.21, -2.92, -.21);
    const opening = new T.Path();
    opening.absarc(0, 2.14, 2.08, 0, tau, true);
    wall.holes.push(opening);
    const facade = new T.ExtrudeGeometry(wall, { depth: .38, bevelEnabled: true,
      bevelThickness: .065, bevelSize: .064, bevelSegments: 2, curveSegments: 14 });
    o.add("cream", facade, 0, 0, -.19);
    o.ring("cream", 0, 2.14, .233, 2.134, .117, false, 52, 8);
    o.ring("pavilion_eave", 0, 2.14, .301, 2.273, .055, false, 52, 6);
    o.box("cream", 0, .019, 0, 2.53, .076, .74, .034);
  }, { opening_diameter_m: 4.03, threshold_m: .13 });
}

function lanternWorkshop() {
  const front = 1.43, back = 6.46, middle = (front + back) / 2;
  plan(workshopParts.building, anchorAt("workshop_furnace"), true, (o) => {
    // The sill stays just above the original collision floor and leaves the furnace in front.
    o.box("cream", 0, -.15, 4.02, 11.52, .412, 7.06, .17, 2);
    o.box("cream", 0, .015, .68, 9.5, .085, .93, .039);
    for (const side of [-1, 1]) {
      const x = side * 4.72;
      for (const z of [front, middle, back]) {
        o.box("cream", x, .17, z, 1.17, .34, 1.16, .145, 2);
        o.lathe("wood", x, .30, z, [
          [0, 0], [.46, 0], [.52, .13], [.43, .32], [.38, .49], [.43, 2.74],
          [.45, 4.35], [.49, 4.59], [.40, 4.79], [0, 4.79],
        ], 20);
        o.box("wood", x, 4.82, z, 1.17, .46, .93, .16);
      }
      o.box("wood", x, 4.96, middle, .58, .49, back - front + .61, .17);
      o.tube("wood", [v(x, 4.19, front), v(side * 4.50, 4.63, front),
        v(side * 3.98, 4.80, front)], .17, 10, 8);
    }
    for (const z of [front, back]) {
      o.box("wood", 0, 4.98, z, 10.55, .53, .74, .18, 2);
    }
    o.box("wood", 0, 5.18, middle, 11.63, .29, 6.37, .125);
    roof(o, 6.05, 3.47, 5.22, middle, 12, 1, 1.14, 0, {
      tileColor: "workshop_roof", shadeColor: "workshop_eave", tileRadius: .247,
    });
    cloudRelief(o, 0, 4.97, front - .35, 1.26, "cream");
    for (const x of [-3.67, -1.86, 1.86, 3.67]) {
      const z = front - .13;
      swagLantern(o, x, 4.47, z, 1.64);
      o.tube("wood", [v(x, 4.98, z), v(x, 5.13, z)], .054, 1, 10);
    }
  }, { triangle_minimum: 12000, triangle_limit: 25000, door_height_m: 3.70, lantern_count: 4 });
}

const eased = (t) => t * t * (3 - 2 * t);
const streetCenter = (z) => {
  if (z < -26) return -.82 - 2.55 * eased((-26 - z) / 16);
  if (z <= 4) return -.82 + 1.66 * eased((z + 26) / 30);
  const t = (z - 4) / 18;
  return .84 * (1 - eased(t)) + 3.55 * Math.sin(t * Math.PI) ** 2;
};

function lanternStreet() {
  plan("lantern_corridor", anchorAt("spot_01"), true, (o) => {
    for (const side of [-1, 1]) {
      o.box("glaze", side * 3.30, .88, 0, .28, .31, 29, .13, 2);
      for (const z of [-13.7, -9.3, -4.7, 0, 4.7, 9.3, 13.7]) {
        o.box("wood", side * 3.29, .46, z, .26, .90, .27, .106);
        o.oval("cream", side * 3.29, 1.09, z, .41, .23, .41, 12, 7);
      }
    }
    // Small awnings shelter the sides while the lantern canopy defines the open street.
    for (const [side, z] of [[-1, -9], [1, -1.5], [-1, 8.8]]) {
      const x = side * 3.05;
      for (const end of [-1, 1]) {
        const dz = z + end * 1.68;
        stoneFoot(o, x, dz, .59, .58);
        post(o, x, dz, 3.63, .21, .34, 16);
      }
      o.box("wood", x, 3.91, z, .36, .38, 3.68, .15);
      roof(o, 1.36, 2.12, 4.04, z, 6, 2, .73, x);
    }
  }, { door_height_m: 4.04 });
}

cloudArch();
lanternStreet();
lanternWorkshop();
windPavilion();
wishPavilion();

function roundedStar(radius, thickness, bevel) {
  const star = new T.Shape();
  const points = Array.from({ length: 8 }, (_, i) => {
    const angle = i * tau / 8;
    const r = i % 2 ? radius * .36 : radius;
    return new T.Vector2(Math.sin(angle) * r, Math.cos(angle) * r);
  });
  for (let i = 0; i < points.length; i++) {
    const corner = points[i];
    const a = corner.clone().lerp(points[(i + 7) % 8], .13);
    const b = corner.clone().lerp(points[(i + 1) % 8], .13);
    if (i === 0) star.moveTo(a.x, a.y); else star.lineTo(a.x, a.y);
    star.quadraticCurveTo(corner.x, corner.y, b.x, b.y);
  }
  star.closePath();
  return new T.ExtrudeGeometry(star, { depth: thickness, bevelEnabled: true, bevelThickness: bevel,
    bevelSize: bevel, bevelSegments: 2, curveSegments: 2 });
}

plan(altarParts.dais, anchorAt("altar"), true, (o) => {
  // Three shallow risers share one static mesh so the approach stays smooth.
  const steps = [
    [0, -.095], [11.43, -.095], [11.50, -.062], [11.53, -.010], [11.53, .017],
    [11.50, .044], [11.44, .052], [10.78, .052], [10.74, .063], [10.72, .101],
    [10.66, .128], [9.98, .128], [9.94, .150], [9.92, .194], [9.86, altarTop],
  ];
  // Recess the three main orbits into the top face.
  const incised = [9.12, 6.73, 3.44].flatMap((r) => [
    [r + .077, altarTop], [r + .053, altarTop - .026], [r - .053, altarTop - .026], [r - .077, altarTop],
  ]);
  o.lathe("altar_steps", 0, 0, 0, [...steps, ...incised, [0, altarTop]], 96);
  for (const radius of [9.12, 6.73, 3.44]) {
    o.ring("chart_gold", 0, altarTop - .014, 0, radius, .042, true, 88, 6);
  }
  o.ring("armillary_gold", 0, .129, 0, 10.13, .040, true, 88, 6);

  const origin = (r, angle, dy = .017) => v(Math.sin(angle) * r, altarTop + dy, Math.cos(angle) * r);
  for (let j = 0; j < 24; j++) {
    const a = j * tau / 24;
    const major = j % 3 === 0;
    const p = origin(8.45, a);
    o.box("chart_gold", p.x, p.y, p.z, major ? .10 : .07, .050, major ? .80 : .42, .024, 1, a);
    if (major) {
      const tip = origin(7.67, a);
      o.oval("armillary_gold", tip.x, tip.y, tip.z, .21, .063, .21, 10, 6);
    }
  }
  o.add("chart_gold", roundedStar(1.18, .020, .036).rotateX(-Math.PI / 2), 0, altarTop + .004, 0);
  for (const [x, z, size] of [[-4.75, -2.95, .18], [-4.16, -4.31, .26], [-2.82, -4.64, .20],
    [4.75, -2.95, .18], [4.16, -4.31, .26], [2.82, -4.64, .20]]) {
    o.add("chart_gold", roundedStar(size, .018, .024).rotateX(-Math.PI / 2), x, altarTop + .003, z);
  }
  for (const sign of [-1, 1]) {
    o.tube("armillary_gold", [v(sign * 4.75, altarTop + .013, -2.95),
      v(sign * 4.16, altarTop + .013, -4.31), v(sign * 2.82, altarTop + .013, -4.64)],
      .029, 8, 6);
  }
  for (const [[x0, z0], [x1, z1]] of [[[-4, 3], [0, 5]], [[0, 5], [4, 3]], [[4, 3], [-4, 3]]]) {
    o.tube("armillary_gold", [v(x0, altarTop + .010, z0), v(x1, altarTop + .010, z1)], .030, 1, 8);
  }
}, { triangle_limit: 25000, diameter_m: 23.06, surface_lift_m: altarTop });

function ground(surface) {
  const { id, width: w, depth: d, thickness, position: { x, y, z }, end_y } = surface;
  const ramp = end_y !== undefined;
  const contact = [x, y, ramp ? z + d / 2 : z];
  plan("surface_" + id, contact, false, (o) => {
    const slope = ramp ? (end_y - y) / d : 0;
    const shear = new T.Matrix4().set(1,0,0,0, 0,1,slope,slope * d / 2, 0,0,1,0, 0,0,0,1);
    const lower = (color, thickness, centerY, bevel, inset = 0) => {
      const geo = new RoundedBoxGeometry(w + .008 - inset, thickness, d + .008 - inset, 1, bevel);
      geo.translate(0, centerY, 0);
      if (ramp) geo.applyMatrix4(shear);
      o.add(color, geo, 0, 0, 0);
    };
    const walkingColor = id === "lantern_bridge" ? "paving_sand" : id.endsWith("_bridge") ? "wood"
      : id.startsWith("east_tier") ? "glaze" : (id === "west_upper" ? "cream" : "lilac");
    lower(walkingColor, Math.min(.26, thickness), -Math.min(.26, thickness) / 2, .09);
    lower("stone", thickness, -thickness / 2 - .16, .26, .12);
    if (ramp) {
      for (const sign of [-1, 1]) {
        const edge = sign * (w / 2 - .12);
        o.tube("cream", [v(edge, .04, -d / 2), v(edge, end_y-y+.04, d / 2)], .095, 1, 8);
      }
    }
    if (id.endsWith("_bridge") && id !== "lantern_bridge") {
      for (const sign of [-1, 1]) {
        o.box("glaze", 0, .77, sign * (d/2-.20), w-.18, .26, .27, .13);
        for (const x of [-.40,-.20,.0,.20,.40]) {
          o.box("wood", x*w, .37, sign*(d/2-.20), .26, .76, .27, .115);
          o.oval("cream", x*w, .94, sign*(d/2-.20), .32, .21, .32, 10, 6);
        }
      }
    }
  }, { surface: id, seam: ramp ? [0, end_y-y] : [0, 0] });
}
for (const surface of surfaces) ground(surface);

function beveledPaver(o, material, x1, x2, z1, z2, originZ, tint) {
  const corners = [[x1, z1], [x2, z1], [x2, z2], [x1, z2]];
  const rim = corners.flatMap(([x, z], i) => {
    const prev = corners[(i + 3) % 4];
    const next = corners[(i + 1) % 4];
    return [prev, next].map(([px, pz]) => [x + (px - x) * .11, z + (pz - z) * .11]);
  });
  const centerX = (x1 + x2) / 2;
  const centerZ = (z1 + z2) / 2;
  const vertices = [];
  const indices = [];
  for (const top of [false, true]) {
    for (const [x, z] of rim) {
      const localZ = top ? z * .96 + centerZ * .04 : z;
      const localX = top ? x * .96 + centerX * .04 : x;
      vertices.push(streetCenter(localZ) + localX, top ? .048 : .008, localZ - originZ);
    }
  }
  for (let i = 0; i < 8; i++) {
    const j = (i + 1) % 8;
    indices.push(i, j + 8, j, i, i + 8, j + 8);
    if (i > 0 && i < 7) indices.push(8, i + 9, i + 8);
  }
  const paver = new T.BufferGeometry();
  paver.setAttribute("position", new T.Float32BufferAttribute(vertices, 3));
  paver.setIndex(indices);
  paver.computeVertexNormals();
  o.add(material, paver, 0, 0, 0, tint);
}

function paveStreet(name, start, finish, rows, width) {
  const originZ = (start + finish) / 2;
  plan(name, [0, 0, originZ], false, (o) => {
    const step = (finish - start) / rows;
    for (let i = 0; i < rows; i++) {
      const row = start + i * step;
      const widths = i % 2 ? [-1, -.65, -.13, .43, 1] : [-1, -.48, .03, .57, 1];
      for (let j = 0; j < widths.length - 1; j++) {
        const color = ["cream", "paving_sand", "cream", "paving_rose", "paving_sand"][(i * 7 + j * 3) % 5];
        beveledPaver(o, color, widths[j] * width + .028, widths[j + 1] * width - .028,
          row + .037, row + step - .037, originZ, .96 + (i + j) % 3 * .014);
      }
    }
  }, { street: true });
}
for (const [index, start, end, rows, width] of [
  [1, -41.7, -26, 14, 2.13], [2, -26, -11, 13, 2.13], [3, -11, 4, 13, 2.13], [4, 4, 21.94, 15, 2.13],
]) paveStreet("lantern_paving_" + index, start, end, rows, width);

function islandHull(name, contact, rx, rz, drop, turn, pitch = 0) {
  plan(name, contact, false, (o) => {
    const contour = [[0,.12],[.50,.105],[.78,.11],[.91,.147],[1,.245],[1.01,.35],
      [.96,.49],[.85,.65],[.64,.81],[.36,.94],[.055,1],[0,1.01]];
    const sides = 48;
    const points = [], triangles = [];
    function outline(a, radius, level) {
      const noise = 1 + .044 * Math.cos(a * 3 + turn) + .028 * Math.sin(a * 5 - turn);
      const x = Math.sign(Math.cos(a)) * Math.abs(Math.cos(a)) ** .85;
      const z = Math.sign(Math.sin(a)) * Math.abs(Math.sin(a)) ** .85;
      const crest = Math.sin(4 * a + turn) * .18 * radius;
      const localZ = rz * z * radius * noise;
      return v(rx * x * radius * noise, -drop * level + pitch * localZ + crest, localZ);
    }
    for (let j = 0; j < contour.length; j++) {
      for (let i = 0; i < sides; i++) {
        const p = outline(tau * i / sides, ...contour[j]);
        points.push(p.x, p.y, p.z);
        if (j < contour.length - 1) {
          const a = j * sides + i;
          const b = j * sides + (i + 1) % sides;
          triangles.push(a,b,a+sides,b,b+sides,a+sides);
        }
      }
    }
    const rock = new T.BufferGeometry();
    rock.setAttribute("position", new T.Float32BufferAttribute(points, 3));
    rock.setIndex(triangles);
    rock.computeVertexNormals();
    o.add("stone", rock, 0, 0, 0);

    // Round clay ledges follow the rock line just below the walkable terraces.
    for (const [radius, level, color] of [[1.008,.33,"lilac"], [.89,.58,"trim"]]) {
      const curve = Array.from({ length: 33 }, (_, j) => outline(tau * j / 32, radius, level));
      o.tube(color, curve, Math.max(.16, drop * .021), 48, 6);
    }
  }, { silhouette: name });
}

islandHull("island_main_round_base", [0,0,-3.5], 32.3, 39.0, 11.7, .36);
islandHull("island_west_round_base", [-64,0,8], 15.5, 16.1, 9.7, 1.7);
islandHull("island_east_round_base", [74,-.1,7], 25.8, 16.5, 10.4, 3.6);
islandHull(pavilionParts.abutment, [-72.63,4.5,14.7], 1.18, 3.74, 4.28, .3);
for (const [i,x,y,width] of [[1,72.5,2,3.65],[2,79.5,4,3.70],[3,86.5,6,3.70],[4,96,8,6.0]]) {
  islandHull("terrace_rock_east_" + i, [x,y,7], width, i === 4 ? 8.3 : 6.1, 5.8, i * .61);
}
islandHull("altar_ascent_rock", [0,8.8,42], 8.1, 21.0, 11.1, 1.7, .44);
islandHull("altar_high_terrace_rock", [0,18,74], 13.9, 14.6, 14.4, 2.3);

function cloudBank(index, position, dimensions, rotation) {
  const [width, height, depth] = dimensions;
  plan("cloud_bank_" + String(index).padStart(2,"0"), position, false, (o) => {
    const clouds = [
      [-.21,-.04,-.05,.63,.78,.84,"cloud"],
      [.23,-.02,-.04,.64,.80,.78,"cloud"],
      [-.24,.12,.00,.49,.82,.70,"cloud_pearl"],
      [.00,.21,-.08,.55,1.00,.74,"cloud_rose"],
      [.26,.12,.08,.48,.68,.72,"cloud_pearl"],
      [.02,-.08,.25,.62,.52,.60,"cloud_rose"],
    ];
    const cos = Math.cos(rotation), sin = Math.sin(rotation);
    for (const [x,y,z,sx,sy,sz,color] of clouds) {
      const localX = x * width, localZ = z * depth;
      o.oval(color, localX*cos+localZ*sin, y*height, -localX*sin+localZ*cos,
        sx*width, sy*height, sz*depth, 16, 9, rotation);
    }
  }, { atmosphere: true, max_y: position[1] + height * .71 });
}

[
  [[-29,-9,-38],[27,6.8,19],-.10],
  [[12,-11.6,-51],[33,9.6,19],.23],
  [[42,-8.4,-28],[24,6.1,20],.64],
  [[-46,-8.9,-11],[24,7,13],.10],
  [[-73,-10,-23],[29,8.1,15],.17],
  [[-92,-10.2,-5],[29,8.7,20],-.34],
  [[-91,-9.7,25],[34,7.6,19],.27],
  [[-49,-9.8,30],[29,9.7,17],-.16],
  [[-26,-10.0,51],[32,10.5,23],.22],
  [[-1,-13.1,92],[49,10.6,20],-.27],
  [[36,-10.7,52],[39,9.3,20],.41],
  [[59,-9.5,28],[31,8.0,20],-.13],
  [[77,-10.6,32],[31,7.8,14],.07],
  [[103,-11.7,-8],[35,10,17],-.36],
  [[114,-14.8,26],[40,13,22],.11],
  [[-60,-17.2,-56],[39,13.5,24],.48],
].forEach(([position,dimensions,angle],i) => cloudBank(i+1,position,dimensions,angle));

const [altarX, altarY, altarZ] = anchorAt("altar");
plan(altarParts.ring, [altarX, altarY + 8.65, altarZ], false, (o) => {
  const rings = [[3.62, .211, -.18, .16, .18, 52], [3.15, .177, 1.01, -.41, .59, 44],
    [2.64, .139, 1.18, .54, -.39, 36]];
  for (const [r, tube, rx, ry, rz, segments] of rings) {
    const orbit = new T.TorusGeometry(r, tube, 7, segments).rotateX(rx).rotateY(ry).rotateZ(rz);
    o.add("armillary_gold", orbit, 0, 0, 0);
  }
  o.add("chart_gold", roundedStar(1.18, .20, .115).translate(0, 0, -.10), 0, 0, 0);
  for (const [x, y, z, radius, rotation] of [
    [-3.19, .99, .64, .275, .29], [2.91, -.79, -1.22, .235, -.44], [.23, 2.81, 1.36, .295, .49],
  ]) {
    o.add("starlight", roundedStar(radius, .06, .034).rotateY(rotation), x, y, z);
  }
}, { mounted: true });

function fatLantern(o, x, y, z, s) {
  o.lathe("amber", x, y, z, [
    [0,-.54],[.27,-.52],[.48,-.43],[.60,-.23],[.65,.00],[.63,.24],
    [.54,.43],[.38,.53],[.22,.57],[0,.57],
  ].map(([r,h]) => [r*s,h*s]), 24);
  for (const q of [-1, 1]) o.ring("cream", x, y + q*.50*s, z, .32*s, .065*s, true, 24, 6);
  o.oval("gold", x, y-.68*s, z, .24*s,.28*s,.24*s, 12, 8);
  for (const q of [-1,1]) o.oval("petal", x+q*.07*s,y-.81*s,z,.10*s,.18*s,.11*s, 10,6);
}

for (const x of [-3,3]) {
  for (let i = 0; i < 5; i++) {
    const z = -24 + i * 6;
    const insetX = x * .93 + streetCenter(z) * .29;
    plan("corridor_lantern_" + (x < 0 ? "w" : "e") + i, [insetX,0,z], false, (o) => {
      post(o,0,0,3.14,.18);
      const inside = -.65 * Math.sign(x);
      o.tube("wood", [v(0,2.89,0),v(inside*.27,3.32,0),v(inside*.76,3.43,0),v(inside,3.31,0)], .121, 14, 8);
      fatLantern(o,inside,2.84,0,.73);
    });
  }
}

function swagLantern(o,x,y,z,scale = 1) {
  o.lathe("amber",x,y,z,[[0,-.31],[.15,-.30],[.23,-.20],[.28,-.04],
    [.27,.14],[.20,.25],[.11,.30],[0,.31]].map(([r,h]) => [r*scale,h*scale]),16);
  o.lathe("cream",x,y,z,[[0,.28],[.13,.28],[.14,.35],[0,.36]].map(([r,h]) => [r*scale,h*scale]),12);
  o.oval("gold",x,y-.37*scale,z,.14*scale,.19*scale,.14*scale,10,6);
}

const pickups = Object.values(anchors).filter((anchor) => anchor.item_id);
for (const [index,start,end] of [[1,-26,-16],[2,-16,-6],[3,-6,4],[4,4,12],[5,12,20.3]]) {
  const z = (start + end) / 2;
  for (const side of [-1,1]) {
    plan("lantern_swag_" + index + (side < 0 ? "_w" : "_e"), [0,0,z], false, (o) => {
      const lineHeight = (t) => 4.66 - .78 * Math.sin(Math.PI * t);
      const poleOffset = 2.28;
      const lineOffset = (t) => side * (1.65 + (poleOffset - 1.65) * .5 * (1 + Math.cos(tau * t)));
      const path = Array.from({length:11},(_,i) => {
        const t=i/10;
        const worldZ=start+(end-start)*t;
        return v(streetCenter(worldZ)+lineOffset(t),lineHeight(t),worldZ-z);
      });
      o.tube("wood",path,.025,16,6);
      for (const t of [.21,.50,.79]) {
        const worldZ=start+(end-start)*t;
        swagLantern(o,streetCenter(worldZ)+lineOffset(t),lineHeight(t)-.33,worldZ-z);
      }
      // Shared ends use one set of poles.
      const starts = index === 1 ? [start,end] : [end];
      for (const worldZ of starts) {
        const x=streetCenter(worldZ)+side*poleOffset;
        if (pickups.some(({editor_position_m: [px,py,pz]}) => Math.abs(py)<.1 && Math.hypot(px-x,pz-worldZ)<.85)) {
          throw new Error("Street pole obscures a collectible at " + worldZ);
        }
        o.lathe("wood",x,0,worldZ-z,[[0,0],[.15,0],[.17,.15],[.10,.32],[.095,4.58],[.14,4.73],[0,4.78]],12);
        o.oval("cream",x,4.79,worldZ-z,.30,.26,.30,12,7);
      }
    });
  }
}

plan(wishStageParts.table, anchorAt("wish_launch"), false, (o) => {
  const x = -.87, z = -4.93, y = wishStageTop;
  o.box("cream", x, y+.115, z, 1.86,.23,.92,.106,2);
  for (const offset of [-.56,.56]) {
    o.lathe("wood", x+offset,y+.14,z, [
      [0,0],[.215,0],[.24,.09],[.194,.19],[.185,.536],[.24,.64],[0,.64],
    ], 20);
  }
  o.box("wish_eave", x, y+.733, z, 1.95,.18,.88,.077,2);
  o.box("cream", x, y+.854, z, 2.18,.26,1.02,.12,2);
  cloudRelief(o, x, y+.718, z+.485, .70, "cream");
  o.ring("wish_inlay", x, y+.985, z, .337,.019,true,36,6);
  o.add("wish_inlay", roundedStar(.203, .008, .011).rotateX(-Math.PI / 2), x, y+.985, z);
});

plan(workshopParts.furnace, anchorAt("workshop_furnace"), false, (o) => {
  const cut = .62, centerY = .92, centerZ = .02;
  const width = .88, height = .73, depth = .82;
  const mouthX = width * Math.sin(cut), mouthY = height * Math.sin(cut);
  const mouthZ = centerZ - depth * Math.cos(cut);
  o.lathe("bronze", 0, 0, .02, [
    [0, 0], [.70, 0], [.80, .08], [.79, .21], [.68, .27], [.59, .42], [0, .46],
  ], 24);
  const belly = new T.SphereGeometry(1, 26, 14, 0, tau, cut, Math.PI - cut)
    .rotateX(-Math.PI / 2).scale(width, height, depth);
  o.add("bronze", belly, 0, centerY, centerZ);
  o.add("bronze_rim", new T.TorusGeometry(1, .125, 8, 28).scale(mouthX, mouthY, .48), 0, centerY, mouthZ);
  o.oval("firebox", 0, centerY, mouthZ + .18, mouthX * 2.09, mouthY * 2.09, .31, 18, 7);
  o.oval("amber", 0, .70, mouthZ + .083, .67, .24, .20, 16, 7);
  for (const side of [-1, 1]) {
    o.tube("bronze_rim", [v(side * .78, 1.13, -.04), v(side * 1.04, 1.09, .03),
      v(side * 1.07, .87, .12), v(side * .82, .83, .17)], .074, 8, 6);
  }
  o.lathe("bronze_rim", 0, 1.48, .23, [
    [0, 0], [.27, 0], [.25, .13], [.30, .22], [.31, .32], [.22, .37], [0, .37],
  ], 18);

  for (const [x, y, radius] of [[-.27, .88, .090], [-.01, 1.02, .157], [.25, .92, .105]]) {
    const star = new T.Shape();
    for (let i = 0; i < 8; i++) {
      const angle = i * Math.PI / 4;
      const r = radius * (i % 2 === 0 ? 1 : .38);
      const px = Math.sin(angle) * r, py = Math.cos(angle) * r;
      if (i === 0) star.moveTo(px, py); else star.lineTo(px, py);
    }
    star.closePath();
    o.add("starlight", new T.ExtrudeGeometry(star, { depth: .024, bevelEnabled: false }), x, y, mouthZ + .017);
  }
});

for (const [motif, name] of [["lantern", altarParts.lantern], ["kite", altarParts.kite], ["bell", altarParts.bell]]) {
  const anchor = name.slice("visual_".length);
  plan(name, anchorAt(anchor), false, (o) => {
    const base = altarTop - .010;
    o.lathe("bronze", 0, base, 0, [
      [0, 0], [.67, 0], [.74, .040], [.75, .12], [.70, .155], [.61, .184], [0, .184],
    ], 24);
    o.lathe("altar_glass", 0, base, 0, [
      [0, .12], [.59, .12], [.57, .185], [.50, .265], [.496, .393],
      [.54, .502], [.62, .556], [.616, .599], [0, .611],
    ], 24);
    o.lathe("bronze_rim", 0, base, 0, [
      [0, .542], [.58, .542], [.649, .564], [.655, .642], [.609, .678], [.48, .678],
      [.445, .635], [0, .635],
    ], 26);
    o.ring("chart_gold", 0, base + .659, 0, .548, .029, true, 34, 7);
    o.oval("bronze_rim", 0, base + .362, -.510, .598, .563, .214, 20, 8);
    o.oval("altar_socket", 0, base + .361, -.607, .480, .449, .078, 18, 8);
    const y = base + .36, z = -.644;
    if (motif === "lantern") {
      o.oval("chart_gold", 0, y, z, .235, .199, .079, 14, 8);
      o.box("starlight", 0, y + .121, z, .100, .066, .085, .031);
      o.box("starlight", 0, y - .126, z, .084, .058, .074, .026);
    } else if (motif === "kite") {
      o.add("chart_gold", roundedStar(.146, .021, .023), 0, y + .021, z);
      o.tube("starlight", [v(0, y - .089, z), v(.045, y - .123, z), v(.009, y - .171, z)], .020, 7, 5);
    } else {
      const bell = new T.Shape();
      bell.moveTo(-.133, -.082);
      bell.quadraticCurveTo(-.083, -.052, -.087, .028);
      bell.quadraticCurveTo(-.088, .150, 0, .143);
      bell.quadraticCurveTo(.088, .150, .087, .028);
      bell.quadraticCurveTo(.083, -.052, .133, -.082);
      bell.closePath();
      o.add("chart_gold", new T.ExtrudeGeometry(bell, { depth: .030, bevelEnabled: true, bevelSize: .025,
        bevelThickness: .023, bevelSegments: 2, curveSegments: 4 }), 0, y, z);
      o.oval("starlight", 0, y - .125, z, .071, .071, .062, 10, 6);
    }
  });
}

planPropModels({ T, plan, anchorAt, roundedStar, includeDisplays: mode === "--props" });

plan("chime_stele_art", [-55.5,0,6.5], false, (o) => {
  o.box("stone",0,.14,0,.72,.28,2.72,.14);
  o.box("cream",0,1.05,0,.40,1.87,2.63,.20,2);
  o.box("glaze",.21,1.32,0,.061,.77,2.39,.03);
  ["blue_bell","glow","amber"].forEach((color,i) => {
    o.oval(color,.258,1.33,(i-1)*.78,.13,.51,.51,16,9);
    if (i < 2) o.oval("gold",.264,1.32,(i-.5)*.78,.12,.145,.20,12,7);
  });
});

plan("visual_west_light_gate", anchorAt("west_light_gate"), false, (o) => {
  roundedArch(o,0,4.78,4.55,"glaze");
  for (const s of [-1,1]) stoneFoot(o,s*2.39,0,.60,.83);
});
moonGate();
plan("visual_west_chest", anchorAt("west_chest"), false, (o) => {
  o.box("wood",0,.45,0,1.60,.90,1.08,.25,2);
  o.box("glaze",0,.74,0,1.65,.16,1.14,.08);
  o.box("cream",0,.52,-.54,.40,.39,.15,.074);
});
const [cx, cy, cz] = anchorAt("west_chest");
plan("west_chest_lid_art", [cx,cy+.95,cz], false, (o) => {
  o.box("lacquer",0,.09,0,1.71,.42,1.16,.20,2);
  o.oval("gold",0,.04,-.59,.26,.25,.16,16,9);
}, { mounted: true });

function loftedLotusPetal() {
  const sides = 12;
  // Reach, center height, half width, and half thickness of each petal section.
  const sections = [
    [.36, .210, .136, .056], [.55, .232, .246, .093],
    [.76, .276, .271, .100], [.96, .336, .240, .105],
    [1.12, .407, .182, .094], [1.25, .476, .103, .063],
  ];
  const points = [0, .194, .23];
  const indices = [];
  for (const [reach, height, halfWidth, halfThickness] of sections) {
    for (let side = 0; side < sides; side++) {
      const angle = side * tau / sides;
      points.push(halfWidth * Math.cos(angle), height + halfThickness * Math.sin(angle), reach);
    }
  }
  const tipIndex = points.length / 3;
  points.push(0, .510, 1.31);
  const lastRing = 1 + (sections.length - 1) * sides;
  for (let side = 0; side < sides; side++) {
    const next = (side + 1) % sides;
    indices.push(0, 1 + next, 1 + side, lastRing + side, lastRing + next, tipIndex);
    for (let section = 0; section < sections.length - 1; section++) {
      const start = 1 + section * sides;
      const a = start + side;
      const b = start + next;
      indices.push(a, b, a + sides, b, b + sides, a + sides);
    }
  }
  const petal = new T.BufferGeometry();
  petal.setAttribute("position", new T.Float32BufferAttribute(points, 3));
  petal.setIndex(indices);
  petal.computeVertexNormals();
  return petal;
}

function lotusPad(o) {
  o.lathe("lotus_base", 0, 0, 0, [
    [0, 0], [.58, 0], [.674, .025], [.741, .080], [.813, .136],
    [.856, .197], [.824, .230], [.718, .257], [0, .257],
  ], 24);
  const petal = loftedLotusPetal();
  const innerPetal = petal.clone().scale(.78, .90, .76).translate(0, .075, 0);
  for (let index = 0; index < 6; index++) {
    const angle = (index + .25) * tau / 6;
    o.add("lotus_outer", petal.clone().rotateY(angle), 0, 0, 0);
    o.add("lotus_inner", innerPetal.clone().rotateY(angle + tau / 12), 0, 0, 0);
  }
  o.lathe("lotus_heart", 0, 0, 0, [
    [0, .20], [.50, .20], [.54, .236], [.54, .275], [.51, .313],
    [.45, .337], [.398, .358], [.34, .369], [0, .369],
  ], 24);
  o.ring("lotus_star", 0, .360, 0, .399, .016, true, 24, 5);
  o.add("lotus_star", roundedStar(.298, .014, .020).rotateX(-Math.PI / 2), 0, .368, 0);
}

for (const [index, model] of lotusModels.entries()) {
  const pad = "lotus_pad_0" + (index + 1);
  plan(model, anchorAt(pad), false, lotusPad);
  const landing = "lotus_landing_0" + (index + 1);
  plan("visual_" + landing, anchorAt(landing), false, (o) => o.ring("gold",0,.053,0,.54,.040,true,28,7));
}

function softStar(o) {
  const star = new T.Shape();
  const outline = Array.from({ length: 10 }, (_, i) => {
    const a = Math.PI * i / 5;
    const radius = i % 2 ? .255 : .49;
    return new T.Vector2(Math.sin(a) * radius, Math.cos(a) * radius);
  });
  outline.forEach((corner, i) => {
    const a = corner.clone().lerp(outline[(i + 9) % 10], .17);
    const b = corner.clone().lerp(outline[(i + 1) % 10], .17);
    if (i === 0) star.moveTo(a.x, a.y); else star.lineTo(a.x, a.y);
    star.quadraticCurveTo(corner.x, corner.y, b.x, b.y);
  });
  star.closePath();
  const body = new T.ExtrudeGeometry(star, { depth: .17, bevelEnabled: true, bevelThickness: .074,
    bevelSize: .060, bevelSegments: 3, steps: 1, curveSegments: 4 });
  body.rotateY(.35);
  o.add("gold",body,0,.61,0);
  o.oval("amber",-.31,.32,.17,.26,.31,.22,12,7);
}

for (const [id, anchor] of Object.entries(anchors)) {
  if (!anchor.item_id) continue;
  plan("visual_" + id, anchorAt(id), false, (o) => {
    if (anchor.item_id === "mat_starsand") {
      softStar(o);
    } else if (anchor.item_id === "mat_cloud_feather") {
      o.oval("cream",0,.49,0,.38,.85,.23,16,9);
      o.oval("cloud",.12,.72,-.015,.37,.51,.21,14,8);
      o.tube("gold",[v(-.18,.15,.05),v(-.14,.31,.10),v(.07,.68,.12)],.031,10,6);
    } else {
      o.oval("glow",-.04,.45,0,.56,.70,.37,20,11,.24);
      o.oval("cream",.09,.62,-.13,.31,.23,.17,12,7);
    }
    o.ring("amber",0,.065,0,.30,.034,true,20,6);
  });
}

for (const id of ["zip_start","zip_end"]) {
  plan("visual_" + id, anchorAt(id), false, (o) => {
    stoneFoot(o,0,0,.85,.86);
    post(o,0,0,2.31,.22);
    o.oval("glow",0,2.45,0,.69,.50,.68,16,10);
    o.ring("cream",0,2.43,0,.31,.060,true,24,7);
  });
}

for (const id of ["spawn","altar","spot_01","spot_02","spot_03","spot_04"]) {
  plan("visual_" + id, anchorAt(id), false, (o) => {
    const radius = id === "altar" ? 2.64 : id.startsWith("spot_") ? 1.11 : .60;
    o.ring(id === "spawn" ? "glow" : "gold",0,.10,0,radius,.046,true,48,8);
  });
}

if (workshopModels.every((name) => report[name])) {
  const workshopTriangles = workshopModels.reduce((total, name) => total + report[name].triangles, 0);
  if (workshopTriangles < 12000 || workshopTriangles > 25000) {
    throw new Error("The workshop and furnace together have " + workshopTriangles + " triangles");
  }
}
if (report[wishStageParts.building] && report[wishStageParts.table]) {
  const triangles = report[wishStageParts.building].triangles + report[wishStageParts.table].triangles;
  if (triangles > budget.core_triangles_max) {
    throw new Error("The wish pavilion and stone table together have " + triangles + " triangles");
  }
}
if (pavilionModels.every((name) => report[name])) {
  const pavilionTriangles = pavilionModels.reduce((total, name) => total + report[name].triangles, 0);
  if (pavilionTriangles < 15000 || pavilionTriangles > 28000) {
    throw new Error("The pavilion and moon gate together have " + pavilionTriangles + " triangles");
  }
}
if (altarModels.every((name) => report[name])) {
  const altarTriangles = altarModels.reduce((total, name) => total + report[name].triangles, 0);
  if (altarTriangles < 15000 || altarTriangles > 25000) {
    throw new Error("The altar, three pedestals, and star rings together have " + altarTriangles + " triangles");
  }
}
if (propLibrary) {
  art.name = "star_tide_prop_library";
} else if (selection) {
  const origin = art.children[0].position.clone();
  for (const model of [...art.children]) {
    model.position.sub(origin);
    scene.add(model);
  }
  scene.remove(art);
}
const exportOptions = { binary: true };
if (mode === "--props" && part === "star") {
  const axis = v(0, 1, 0);
  const times = [0, 1, 2, 3, 4];
  const poses = times.flatMap((second) => new T.Quaternion().setFromAxisAngle(axis, second * tau / 4).toArray());
  const orbit = new T.QuaternionKeyframeTrack("orbit_ring.quaternion", times, poses);
  exportOptions.animations = [new T.AnimationClip("Golden orbit", 4, [orbit])];
}
const data = await new GLTFExporter().parseAsync(scene, exportOptions);
await fs.writeFile(output, Buffer.from(data));
await fs.writeFile(output.replace(/\.glb$/, ".json"), JSON.stringify(report, null, 2) + "\n");
console.log(JSON.stringify({ models: Object.keys(report).length,
  triangles: Object.values(report).reduce((sum, model) => sum + model.triangles, 0) }));
