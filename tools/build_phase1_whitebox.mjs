import { execFileSync } from 'node:child_process';
import { mkdir, readFile, writeFile } from 'node:fs/promises';
import { join, resolve } from 'node:path';
import { fileURLToPath, pathToFileURL } from 'node:url';
import { parseArgs } from 'node:util';

const { values: options } = parseArgs({
  options: {
    lua: { type: 'string', default: 'lua' },
    'editor-app': { type: 'string', default: '/Applications/造世界编辑器.app' },
    'three-root': { type: 'string' },
    check: { type: 'boolean' },
  },
});
const root = fileURLToPath(new URL('../', import.meta.url));
const sceneDirectory = join(root, 'scenes');
const luaExport = String.raw`
local config = require("config.world_registry")
local function json(value)
    local kind = type(value)
    if kind == "string" then
        local escaped = value:gsub('[%z\1-\31\\"]', function(c)
            return string.format('\\u%04x', c:byte())
        end)
        return '"' .. escaped .. '"'
    end
    if kind ~= "table" then return tostring(value) end
    local parts = {}
    if #value > 0 then
        for i, entry in ipairs(value) do parts[i] = json(entry) end
        return '[' .. table.concat(parts, ',') .. ']'
    end
    for key, entry in pairs(value) do parts[#parts + 1] = json(key) .. ':' .. json(entry) end
    table.sort(parts)
    return '{' .. table.concat(parts, ',') .. '}'
end
io.write(json(config))
`;
const registry = JSON.parse(execFileSync(options.lua, ['-'], { cwd: root, input: luaExport, encoding: 'utf8' }));
const bundle = resolve(options['editor-app'], 'Contents/Resources/addon/agent-runtime/tools/dist-depend/three-bundle.mjs');
const threeRoot = options['three-root'];
const THREE = await import(pathToFileURL(threeRoot ? resolve(threeRoot, 'build/three.module.js') : bundle));
const { GLTFExporter } = threeRoot
  ? await import(pathToFileURL(resolve(threeRoot, 'examples/jsm/exporters/GLTFExporter.js')))
  : THREE;

// The editor's GLTFExporter uses a browser FileReader to assemble the GLB chunks.
globalThis.FileReader ??= class FileReader {
  async readAsArrayBuffer(blob) {
    try {
      this.result = await blob.arrayBuffer();
    } catch (error) {
      this.error = error;
      this.onerror?.(error);
    } finally {
      this.onloadend?.();
    }
  }
};

const { anchors, collect_points: collection, islands, palette, surfaces, world, zones } = registry;
const surfaceById = new Map(surfaces.map((surface) => [surface.id, surface]));
const zoneById = new Map(zones.map((zone) => [zone.id, zone]));
const scene = new THREE.Scene();
scene.name = 'star_tide_phase1';

function group(parent, name) {
  const node = new THREE.Group();
  node.name = name;
  parent.add(node);
  return node;
}

const ground = group(scene, 'walk_surfaces');
const structure = group(scene, 'whitebox_structure');
const anchorGroup = group(scene, 'world_anchors');
const material = (hex, emission = 0) => new THREE.MeshStandardMaterial({
  color: hex,
  roughness: 0.83,
  metalness: 0,
  emissive: new THREE.Color(hex).multiplyScalar(emission),
});
const materials = {
  indigo: material(palette.indigo),
  teal: material(palette.teal, 0.35),
  wood: material(palette.wood),
  amber: material(palette.amber, 0.6),
  gold: material(palette.gold, 0.45),
  blue: material('#536ADE', 0.4),
  stone: material('#596781'),
  path: material('#8591A5'),
};
for (const [name, value] of Object.entries(materials)) value.name = name;

const shapes = {
  box: new THREE.BoxGeometry(),
  disc: new THREE.CylinderGeometry(0.5, 0.5, 1, 16),
  diamond: new THREE.OctahedronGeometry(0.5),
  moon: new THREE.TorusGeometry(2.55, 0.18, 8, 32),
};
for (const geometry of Object.values(shapes)) geometry.deleteAttribute('uv');

function place(node, x, y, z) {
  node.position.set(x, y, -z);
  return node;
}

function mesh(parent, name, color, x, y, z, width, height, depth, shape = 'box') {
  const node = new THREE.Mesh(shapes[shape], materials[color]);
  node.name = name;
  node.scale.set(width, height, depth);
  parent.add(place(node, x, y, z));
  return node;
}

function surfaceBounds(surface) {
  const { x, z } = surface.position;
  return {
    minX: x - surface.width / 2,
    maxX: x + surface.width / 2,
    minZ: surface.end_y === undefined ? z - surface.depth / 2 : z,
    maxZ: surface.end_y === undefined ? z + surface.depth / 2 : z + surface.depth,
  };
}

function surfaceY(surface, z) {
  const { y, z: startZ } = surface.position;
  return surface.end_y === undefined ? y : y + (surface.end_y - y) * (z - startZ) / surface.depth;
}

function touches(surface, { x, y, z }) {
  if (!surface) return false;
  const { minX, maxX, minZ, maxZ } = surfaceBounds(surface);
  return x >= minX && x <= maxX && z >= minZ && z <= maxZ && Math.abs(surfaceY(surface, z) - y) < 1e-6;
}

function verify(condition, message) {
  if (!condition) throw new Error(message);
}

function rampGeometry(surface) {
  const half = surface.width / 2;
  const rise = surface.end_y - surface.position.y;
  const d = surface.depth;
  const t = surface.thickness;
  const positions = [
    -half, rise - t, -d, half, rise - t, -d, half, -t, 0, -half, -t, 0,
    -half, rise, -d, half, rise, -d, half, 0, 0, -half, 0, 0,
  ];
  const faces = [[0, 1, 2, 3], [4, 7, 6, 5], [0, 4, 5, 1], [1, 5, 6, 2], [2, 6, 7, 3], [3, 7, 4, 0]];
  const geometry = new THREE.BufferGeometry();
  geometry.setAttribute('position', new THREE.Float32BufferAttribute(positions, 3));
  geometry.setIndex(faces.flatMap(([a, b, c, d]) => [a, b, c, a, c, d]));
  const result = geometry.toNonIndexed();
  result.computeVertexNormals();
  geometry.dispose();
  return result;
}

verify(Object.keys(islands).length === 3 && zones.length === 7, 'Expected three islands and seven zones');
verify(surfaceById.size === surfaces.length && zoneById.size === zones.length, 'Duplicate surface or zone');
verify(collection.length === 18 && registry.photo_spots.length === 4, 'Wrong collection or photo count');
verify(registry.quests.length === 4 && registry.wishes.length === 8 && registry.codex_item_ids.length === 10, 'Wrong registry counts');

let walkRadius = 0;
const spawn = anchors.spawn.position;
for (const surface of surfaces) {
  verify(islands[surface.island] && surface.width > 0 && surface.depth > 0 && surface.thickness > 0, `Invalid surface ${surface.id}`);
  const { minX, maxX, minZ, maxZ } = surfaceBounds(surface);
  for (const x of [minX, maxX]) {
    for (const z of [minZ, maxZ]) walkRadius = Math.max(walkRadius, Math.hypot(x - spawn.x, z - spawn.z));
  }
  const { x, y, z } = surface.position;
  const parent = group(ground, surface.id);
  parent.userData = { collider: 'static_mesh', island: surface.island };
  if (surface.end_y === undefined) {
    const path = surface.id.includes('bridge') || surface.id === 'main_plaza';
    mesh(parent, `${surface.id}_mesh`, path ? 'path' : 'stone', x, y - surface.thickness / 2, z,
      surface.width, surface.thickness, surface.depth);
  } else {
    const ramp = new THREE.Mesh(rampGeometry(surface), materials.path);
    ramp.name = `${surface.id}_mesh`;
    parent.add(place(ramp, x, y, z));
  }
}
verify(walkRadius <= world.max_walk_radius_m, `Walkable bounds exceed spawn radius: ${walkRadius}`);
verify(anchors.altar.position.y - spawn.y === 18, 'Altar must be 18 m above the main street');

// Verify walkable height at every shared route seam.
const seams = [
  ['main_south', 'lantern_bridge', 0, 0, -26], ['lantern_bridge', 'main_plaza', 0, 0, 4],
  ['main_plaza', 'workshop_deck', -15, 0, 10], ['main_plaza', 'wish_deck', 15, 0, 10],
  ['workshop_deck', 'west_bridge', -33, 0, 10], ['west_bridge', 'west_base', -50, 0, 10],
  ['wish_deck', 'east_bridge', 33, 0, 10], ['east_bridge', 'east_base', 51, 0, 10],
  ['main_plaza', 'altar_ramp', 0, 0, 22], ['altar_ramp', 'altar_deck', 0, 18, 62],
  ['west_base', 'west_ramp', -57.5, 0, -3], ['west_ramp', 'west_upper', -57.5, 4.5, 7],
  ['west_upper', 'west_balcony', -68.5, 4.5, 18],
];
for (const [from, to, x, y, z] of seams) {
  verify([from, to].every((id) => touches(surfaceById.get(id), { x, y, z })), `Broken seam ${from} -> ${to}`);
}

function foundation(id, layers) {
  const { position, width, depth, thickness } = surfaceById.get(id);
  const { x, y, z } = position;
  let top = y - thickness;
  layers.forEach(([widthScale, height, depthScale], index) => {
    mesh(structure, `${id}_cliff_${index + 1}`, 'indigo', x, top - height / 2, z,
      width * widthScale, height, depth * depthScale);
    top -= height;
  });
}

foundation('main_south', [[0.92, 2, 0.96], [0.7, 2, 0.7]]);
for (const id of ['main_plaza', 'east_base', 'west_base']) foundation(id, [[0.89, 2, 0.92], [0.68, 2, 0.7]]);
for (const id of ['workshop_deck', 'wish_deck']) foundation(id, [[0.9, 2, 0.9], [0.7, 1.5, 0.75]]);
for (const id of ['east_tier_01', 'east_tier_02', 'east_tier_03', 'east_tier_04', 'altar_deck']) {
  foundation(id, [[0.84, 2.5, 0.86], [0.64, 2, 0.68]]);
}

for (const x of [-3.3, 3.3]) {
  const side = x > 0 ? 'east' : 'west';
  mesh(structure, `lantern_bridge_rail_${side}`, 'wood', x, 0.95, -11, 0.24, 0.22, 29);
  for (const z of [-24, -18, -12, -6, 0]) {
    mesh(structure, `lantern_bridge_pillar_${side}_${z + 24}`, 'wood', x, 1.35, z, 0.38, 2.7, 0.38);
    mesh(structure, `lantern_bridge_light_${side}_${z + 24}`, 'amber', x, 2.7, z, 0.68, 0.74, 0.68, 'disc');
  }
}

function shelter(name, x, z, width, depth, height) {
  for (const dx of [-width / 2, width / 2]) {
    for (const dz of [-depth / 2, depth / 2]) {
      mesh(structure, `${name}_column_${dx}_${dz}`, 'wood', x + dx, height / 2, z + dz, 0.65, height, 0.65);
    }
  }
  mesh(structure, `${name}_roof`, 'indigo', x, height + 0.2, z, width + 1.7, 0.4, depth + 1.7);
  mesh(structure, `${name}_roof_trim`, 'teal', x, height + 0.5, z, width + 0.8, 0.24, depth + 0.8);
}

shelter('workshop', -24, 10, 13, 11, 5);
shelter('pavilion', -66, 12, 12, 10, 9.25);
mesh(structure, 'altar_plinth', 'indigo', 0, 18.035, 74, 21, 0.07, 21, 'disc');

const doorHeight = 4.5;
const minDoorHeight = world.nominal_avatar_height_m * world.min_door_height_in_avatars;
const moonThreshold = 0.36;
verify(doorHeight >= minDoorHeight && 2 * (2.55 - 0.18) >= minDoorHeight, 'A door is below the required clearance');
verify(moonThreshold <= world.nominal_avatar_height_m * world.max_step_height_in_avatars, 'Moon gate threshold is too high');

function portal(node, color, width) {
  for (const [side, x] of [['left', -width / 2 - 0.25], ['right', width / 2 + 0.25]]) {
    mesh(node, side, color, x, doorHeight / 2, 0, 0.5, doorHeight, 0.75);
  }
  mesh(node, 'lintel', color, 0, doorHeight + 0.22, 0, width + 1.6, 0.44, 0.9);
}

const collectColors = { mat_starsand: 'amber', mat_cloud_feather: 'gold', mat_celadon_shard: 'teal' };
const chimeColors = { chime_blue: 'blue', chime_cyan: 'teal', chime_amber: 'amber' };
const exportAnchors = {};
for (const [id, anchor] of Object.entries(anchors)) {
  const pos = anchor.position;
  verify(/^[a-z][a-z0-9_]*$/.test(id) && zoneById.has(anchor.zone), `Unknown anchor id or zone: ${id}`);
  verify([pos.x, pos.z].every((value) => Number.isInteger(value / world.horizontal_grid_m)), `Anchor is off-grid: ${id}`);
  verify(touches(surfaceById.get(anchor.surface_id), pos), `Anchor has no ground contact: ${id}`);

  const node = group(anchorGroup, id);
  place(node, pos.x, pos.y, pos.z);
  node.userData = { collider: 'none', zone_id: anchor.zone, surface_id: anchor.surface_id };
  exportAnchors[id] = { ...node.userData, editor_position_m: [pos.x, pos.y, pos.z], gltf_position_m: [pos.x, pos.y, -pos.z] };

  if (anchor.item_id) {
    verify(registry.items[anchor.item_id]?.kind === 'material', `Invalid collectible ${id}`);
    node.userData.item_id = anchor.item_id;
    exportAnchors[id].item_id = anchor.item_id;
    mesh(node, 'material_marker', collectColors[anchor.item_id], 0, 0.35, 0, 0.56, 0.6, 0.56, 'diamond');
  } else if (chimeColors[id]) {
    mesh(node, 'chime_stand', 'wood', 0, 1.35, 0, 0.22, 2.7, 0.22);
    mesh(node, 'chime', chimeColors[id], 0, 2.1, -0.45, 0.75, 0.92, 0.75, 'disc');
  } else if (id.startsWith('lotus_pad_')) {
    mesh(node, 'jump_pad', 'teal', 0, 0.08, 0, 1.8, 0.16, 1.8, 'disc');
  } else if (id.startsWith('altar_slot_')) {
    mesh(node, 'offering_pedestal', 'wood', 0, 0.42, 0, 1.35, 0.84, 1.35, 'disc');
    mesh(node, 'pedestal_glow', 'teal', 0, 0.86, 0, 1.4, 0.08, 1.4, 'disc');
  } else if (id === 'cloud_arch' || id === 'west_light_gate') {
    portal(node, id === 'cloud_arch' ? 'wood' : 'teal', id === 'cloud_arch' ? 7 : 4.5);
  } else if (id === 'moon_gate') {
    mesh(node, 'moon_ring', 'gold', 0, 2.73, 0, 1, 1, 1, 'moon');
  } else if (id === 'workshop_furnace' || id === 'wish_launch') {
    const color = id === 'workshop_furnace' ? 'amber' : 'teal';
    mesh(node, 'station_base', 'wood', 0, 0.52, 0, 1.7, 1.04, 1.7, 'disc');
    mesh(node, 'station_light', color, 0, 1.15, 0, 1.35, 0.24, 1.35, 'disc');
  } else if (id === 'zip_start' || id === 'zip_end') {
    mesh(node, 'zip_post', 'wood', 0, 1, 0, 0.42, 2, 0.42);
    mesh(node, 'zip_light', 'teal', 0, 2.15, 0, 0.7, 0.76, 0.7, 'diamond');
  } else if (id === 'west_chest') {
    mesh(node, 'chest_body', 'wood', 0, 0.45, 0, 1.6, 0.9, 1.0);
    mesh(node, 'chest_lid', 'gold', 0, 0.95, 0, 1.7, 0.15, 1.09);
  } else {
    const diameter = id === 'altar' ? 5.4 : id.startsWith('spot_') ? 2.25 : 1.2;
    const color = id === 'spawn' || id.startsWith('lotus_landing_') ? 'teal' : 'gold';
    mesh(node, 'floor_marker', color, 0, 0.06, 0, diameter, 0.03, diameter, 'disc');
  }
}

for (const spot of registry.photo_spots) {
  verify(exportAnchors[spot.id], `Missing photo marker ${spot.id}`);
  const { x, y, z } = spot.target;
  exportAnchors[spot.id].editor_look_at_m = [x, y, z];
}
exportAnchors.spawn.editor_yaw_degrees = 0;
verify(registry.lotus_route.length === 4, 'Expected four wind jump pads');
for (const { launch_id, landing_id } of registry.lotus_route) {
  verify(anchors[landing_id].position.y - anchors[launch_id].position.y === 2, `Invalid jump rise at ${launch_id}`);
}
for (const target of [...registry.quests.map((quest) => quest.anchor_id), registry.zipline.start_id, registry.zipline.end_id,
  ...registry.altar_slots.map((slot) => slot.anchor_id), ...registry.chime_sequence]) {
  verify(exportAnchors[target], `Missing linked anchor: ${target}`);
}

scene.updateMatrixWorld(true);
let triangleCount = 0;
scene.traverse((node) => {
  if (node.isMesh) triangleCount += (node.geometry.index?.count ?? node.geometry.attributes.position.count) / 3;
});
const glb = Buffer.from(await new GLTFExporter().parseAsync(scene, { binary: true }));
const manifest = {
  schema_version: 1,
  model: 'phase1_whitebox.glb',
  coordinate_system: { up: 'y', unit: 'meter', editor_to_gltf: 'x,y,-z' },
  fall_below_y: world.fall_below_y,
  walkable_radius_from_spawn_m: Math.round(walkRadius * 100) / 100,
  triangle_count: triangleCount,
  surfaces,
  anchors: exportAnchors,
};
const outputs = [
  ['phase1_whitebox.glb', glb],
  ['phase1_anchors.json', Buffer.from(`${JSON.stringify(manifest, null, 2)}\n`)],
];

if (!options.check) await mkdir(sceneDirectory, { recursive: true });
for (const [filename, bytes] of outputs) {
  const path = join(sceneDirectory, filename);
  if (options.check) verify((await readFile(path)).equals(bytes), `Stale output: ${filename}`);
  else await writeFile(path, bytes);
}

console.log(`${options.check ? 'Verified' : 'Built'} ${surfaces.length} walk surfaces, ${Object.keys(exportAnchors).length} anchors, `
  + `${seams.length} walk seams, ${triangleCount} triangles, radius ${manifest.walkable_radius_from_spawn_m} m from spawn.`);
