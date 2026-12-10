export const chimeParts = {
  indigo: "visual_chime_blue",
  celadon: "visual_chime_cyan",
  amber: "visual_chime_amber",
};

export const displayParts = {
  paper: "lnt_classic_warm",
  star: "curio_sky_lantern",
  crane: "curio_cloud_kite",
  bell: "curio_celadon_bell",
  mount: "mount_star_kite",
};

export const propMaterials = {
  chime_indigo: ["#495DB4", .12, { roughness: .67 }],
  chime_celadon: ["#52BFD3", .13, { roughness: .67 }],
  chime_amber: ["#F9B24D", .15, { roughness: .67 }],
  charm_paper: ["#FFF2D5", .06],
  gilding: ["#FFD27D", .36],
  warm_paper: ["#FFFFFF", 0, {
    transparent: true, opacity: .84, depthWrite: false, roughness: .93,
    emissive: "#FFC473", emissiveIntensity: .24,
  }],
  paper_gold: ["#FFD783", .58],
  sky_glass: ["#8BD8ED", .08, { transparent: true, opacity: .57, depthWrite: false, roughness: .57 }],
  orbit_gold: ["#FFD784", .51],
  curio_celadon: ["#64C2D1", .025, { roughness: .69 }],
  crane_frost: ["#FFF4E4"],
  crane_blue: ["#68BBDA"],
  ink_eye: ["#29365E"],
  flight_silk: ["#FFFFFF", 0, { roughness: .93 }],
  flight_bone: ["#FFDB83", .49],
  ribbon_gold: ["#EBA747", .14],
};

export function planPropModels({ T, plan, anchorAt, roundedStar, includeDisplays }) {
  const v = (x, y, z) => new T.Vector3(x, y, z);
  const turn = Math.PI * 2;
  const chimeShell = [
    [0, .31], [.16, .31], [.27, .17], [.36, -.09], [.47, -.33], [.53, -.405],
    [.563, -.445], [.605, -.446], [.63, -.419], [.622, -.36],
    [.58, -.30], [.532, -.19], [.506, -.05], [.486, .16], [.436, .34],
    [.348, .464], [.211, .53], [0, .545],
  ];

  function sculpt(shape, depth, bevel, curveSegments = 3) {
    return new T.ExtrudeGeometry(shape, {
      depth, bevelEnabled: true, bevelThickness: bevel, bevelSize: bevel,
      bevelSegments: 2, steps: 1, curveSegments,
    }).translate(0, 0, -depth / 2);
  }

  function roundedOutline(points, softness = .26) {
    const shape = new T.Shape();
    const corners = points.map(([x, y]) => new T.Vector2(x, y));
    corners.forEach((corner, i) => {
      const from = corner.clone().lerp(corners[(i + corners.length - 1) % corners.length], softness);
      const to = corner.clone().lerp(corners[(i + 1) % corners.length], softness);
      if (i === 0) shape.moveTo(from.x, from.y); else shape.lineTo(from.x, from.y);
      shape.quadraticCurveTo(corner.x, corner.y, to.x, to.y);
    });
    shape.closePath();
    return shape;
  }

  function cloudShape() {
    const cloud = new T.Shape();
    cloud.moveTo(-.43, -.14);
    cloud.bezierCurveTo(-.60, -.13, -.58, .14, -.32, .14);
    cloud.bezierCurveTo(-.30, .35, -.02, .41, .11, .23);
    cloud.bezierCurveTo(.27, .33, .40, .21, .40, .11);
    cloud.bezierCurveTo(.59, .11, .61, -.14, .43, -.15);
    cloud.bezierCurveTo(.20, -.19, -.23, -.19, -.43, -.14);
    cloud.closePath();
    return cloud;
  }

  function crescentShape() {
    const crescent = new T.Shape();
    crescent.moveTo(.112, .238);
    crescent.bezierCurveTo(-.21, .21, -.295, -.108, -.079, -.218);
    crescent.bezierCurveTo(.054, -.29, .226, -.212, .229, -.074);
    crescent.bezierCurveTo(.124, -.164, -.025, -.133, -.055, -.026);
    crescent.bezierCurveTo(-.09, .086, -.01, .175, .112, .238);
    crescent.closePath();
    return crescent;
  }

  function dyeMesh(geometry, mix, low, high) {
    const points = geometry.attributes.position;
    const colors = new Float32Array(points.count * 3);
    const paint = new T.Color();
    for (let i = 0; i < points.count; i++) {
      paint.copy(low).lerp(high, T.MathUtils.clamp(mix(points.getX(i), points.getY(i), points.getZ(i)), 0, 1));
      paint.toArray(colors, i * 3);
    }
    geometry.setAttribute("color", new T.BufferAttribute(colors, 3));
    return geometry;
  }

  function surfaceRadius(profile, y) {
    const above = profile.findIndex((p) => p[1] >= y);
    if (above <= 0) return profile[above === 0 ? 0 : profile.length - 1][0];
    const [r0, y0] = profile[above - 1];
    const [r1, y1] = profile[above];
    return T.MathUtils.lerp(r0, r1, (y - y0) / (y1 - y0));
  }

  function inlay(geometry, profile, side) {
    const points = geometry.attributes.position;
    for (let i = 0; i < points.count; i++) {
      const y = points.getY(i);
      const radius = surfaceRadius(profile, y);
      const angle = side + points.getX(i) / radius;
      const r = radius + points.getZ(i) + .023;
      points.setXYZ(i, Math.sin(angle) * r, y, Math.cos(angle) * r);
    }
    geometry.computeVertexNormals();
    return geometry;
  }

  function cloudTransfer() {
    const rim = cloudShape().getSpacedPoints(30).slice(0, -1);
    if (T.ShapeUtils.isClockWise(rim)) rim.reverse();
    const points = [0, -.142, 0], indices = [];
    const radii = [.34, .67, 1];
    for (const radius of radii) {
      for (const p of rim) points.push(.57 * p.x * radius, -.142 + .40 * p.y * radius, 0);
    }
    for (let i = 0; i < rim.length; i++) {
      const j = (i + 1) % rim.length;
      indices.push(0, 1 + i, 1 + j);
      for (let ring = 0; ring < radii.length - 1; ring++) {
        const index = 1 + ring * rim.length;
        const a = index + i, b = index + j;
        indices.push(a, a + rim.length, b, b, a + rim.length, b + rim.length);
      }
    }
    const geometry = new T.BufferGeometry();
    geometry.setAttribute("position", new T.Float32BufferAttribute(points, 3));
    geometry.setIndex(indices);
    return geometry;
  }

  function pendantChime(o, glaze) {
    o.lathe("cream", 0, 0, .36, [
      [0, 0], [.40, 0], [.48, .068], [.46, .13], [.39, .18], [.26, .196], [0, .196],
    ], 18);
    o.lathe("wood", 0, 0, .36, [
      [0, .16], [.33, .16], [.35, .23], [.30, .32], [.23, .42], [.20, .65],
      [.19, 1.30], [.196, 2.31], [.235, 2.56], [.214, 2.70], [.14, 2.765], [0, 2.79],
    ], 18);
    o.tube("wood", [v(0,2.57,.36), v(0,2.93,.20), v(0,3.09,-.16), v(0,3.03,-.53), v(0,2.91,-.62)], .141, 18, 9);
    o.oval("wood", 0, 2.91, -.62, .28, .27, .28, 12, 7);
    o.tube("gilding", [v(0,2.85,-.62),v(0,2.68,-.62)], .037, 1, 7);
    o.lathe(glaze, 0, 2.18, -.62, chimeShell, 24);
    o.ring("gilding", 0, 1.776, -.62, .605, .036, true, 28, 6);
    o.oval("gilding", 0, 1.61, -.62, .22, .24, .22, 12, 8);
    o.tube("gilding", [v(0,1.56,-.62),v(0,1.37,-.62)], .023, 1, 6);

    const tag = cloudShape();
    o.add("gilding", sculpt(tag, .048, .020, 3).scale(.83,.79,1), 0, 1.16, -.62);
    const paper = sculpt(tag, .017, .012, 3).scale(.73,.65,1);
    o.add("charm_paper", paper.clone(), 0, 1.16, -.655);
    o.add("charm_paper", paper, 0, 1.16, -.585);
  }

  for (const [part, paint, existingRole] of [
    ["indigo", "chime_indigo", "blue_bell"], ["celadon", "chime_celadon", "glow"], ["amber", "chime_amber", "amber"],
  ]) {
    const model = chimeParts[part];
    plan(model, anchorAt(model.slice(7)), false, (o) => pendantChime(o, paint),
      { triangle_limit: 3000 }, { [paint]: model + "_" + existingRole });
  }
  if (!includeDisplays) return;

  const origin = [0, 0, 0];
  const lanternProfile = [
    [.23,-.439], [.315,-.447], [.386,-.403], [.465,-.334], [.540,-.209], [.571,-.059],
    [.561,.095], [.510,.234], [.422,.349], [.313,.430], [.179,.461], [0,.466],
  ];
  plan(displayParts.paper, origin, false, (o) => {
    const shell = new T.LatheGeometry(lanternProfile.map(([r,y]) => new T.Vector2(r,y)), 28);
    const paint = dyeMesh(shell, (x,y,z) => .29 + .78 * (y + .44) + Math.cos(Math.atan2(x,z) * 12) * .052,
      new T.Color("#FFB85F"), new T.Color("#FFFCED"));
    o.add("warm_paper", paint, 0, 0, 0);
    o.ring("paper_gold", 0, -.419, 0, .341, .030, true, 24, 5);
    o.ring("paper_gold", 0, .435, 0, .286, .026, true, 24, 5);
    for (const side of [0, Math.PI]) {
      o.add("paper_gold", inlay(sculpt(crescentShape(), .007, .013, 5).scale(.77,.85,1).translate(-.060, .005, 0),
        lanternProfile, side), 0, 0, 0);
      o.add("paper_gold", inlay(roundedStar(.100, .008, .013).translate(.173,.112,0), lanternProfile, side), 0, 0, 0);
    }
    o.lathe("paper_gold", 0, -.49, 0, [
      [0,-.047], [.047,-.041], [.092,.001], [.104,.056], [.068,.112], [.050,.143], [0,.195],
    ], 14);
    for (const sign of [-1, 1]) o.oval("paper_gold", sign * .14, -.44, .047, .055, .095, .053, 8, 5);
  }, { triangle_limit: 2500 }, { warm_paper: "glowing_paper", paper_gold: "bronze_trim" });

  plan(displayParts.star, origin, false, (o) => {
    o.oval("sky_glass", 0, -.006, 0, 1.03, 1.05, 1.03, 26, 16);
    o.add("paper_gold", roundedStar(.235, .067, .037), 0, .006, -.012);
    o.ring("gilding", 0, .435, 0, .245, .035, true, 28, 6);
    o.ring("gilding", 0, -.433, 0, .241, .040, true, 26, 6);
    o.oval("gilding", 0, .515, 0, .22, .19, .22, 14, 8);
    o.oval("gilding", 0, -.535, 0, .27, .19, .27, 14, 8);
    const incline = .53;
    const orbit = new T.TorusGeometry(.673, .036, 8, 48).rotateX(Math.PI / 2 - incline).rotateZ(-.18);
    o.add("orbit_gold", orbit, 0, 0, 0);
    for (const angle of [-.81, 2.18]) {
      const bead = v(Math.cos(angle) * .673, 0, Math.sin(angle) * .673)
        .applyAxisAngle(v(1,0,0), -incline).applyAxisAngle(v(0,0,1), -.18);
      o.add("orbit_gold", roundedStar(.091, .025, .017), bead.x, bead.y, bead.z);
    }
  }, { triangle_limit: 5000 }, { orbit_gold: "orbit_ring" });

  const craneWing = [
    [.14,.06], [.42,.32], [.82,.64], [1.02,.65], [1.13,.55], [1.04,.39], [.90,.32],
    [.96,.23], [.78,.14], [.84,.067], [.60,-.038], [.47,-.16], [.16,-.23],
  ];
  plan(displayParts.crane, origin, false, (o) => {
    for (const sign of [-1, 1]) {
      const side = (points) => points.map(([x,y]) => [x*sign,y]);
      o.add("crane_frost", sculpt(roundedOutline(side(craneWing), .34), .081, .043), 0, 0, 0);
      o.add("crane_blue", sculpt(roundedOutline(side([
        [.17,-.066],[.41,.146],[.74,.343],[.988,.547],[.991,.414],[.78,.267],
        [.82,.19],[.59,.092],[.50,-.027],[.30,-.154],
      ]), .32), .025, .03), 0, 0, .078);
      o.tube("gilding", [v(sign*.14,-.11,.115),v(sign*.39,.105,.117),v(sign*.72,.34,.095),v(sign*1.018,.544,.019)], .024, 14, 6);
    }
    o.oval("crane_frost", 0, -.079, .052, .67, .72, .34, 20, 11);
    o.tube("crane_frost", [v(.13,.033,.070),v(.30,.22,.058),v(.35,.52,.045),v(.473,.665,.031),v(.565,.633,.025)], .108, 24, 9);
    o.oval("crane_frost", .539, .634, .019, .282, .278, .242, 18, 10);
    o.oval("crane_blue", .51, .733, .028, .174, .100, .173, 12, 6);
    o.add("gilding", sculpt(roundedOutline([[.602,.631],[.784,.578],[.634,.566]], .18), .054, .015), 0, 0, .044);
    for (const z of [-.091, .130]) o.oval("ink_eye", .591, .644, z, .052, .063, .028, 10, 6);
    o.add("crane_blue", sculpt(cloudShape(), .032, .028).scale(.66,.62,1), -.087, -.403, -.010);
    o.tube("gilding", [v(-.05,-.46,-.006),v(-.07,-.63,-.008),v(.043,-.775,.055),v(.027,-.901,.105),v(-.08,-.98,.092)], .047, 19, 6);
  }, { triangle_limit: 5000 });

  const curioBelly = chimeShell.slice(chimeShell.findIndex(([r]) => r === .63));
  plan(displayParts.bell, origin, false, (o) => {
    o.lathe("curio_celadon", 0, 0, 0, chimeShell, 28);
    o.ring("gilding", 0, -.402, 0, .606, .033, true, 28, 6);
    o.ring("gilding", 0, .449, 0, .361, .026, true, 24, 6);
    o.oval("curio_celadon", 0, .544, 0, .23, .149, .24, 16, 8);
    o.oval("gilding", 0, -.505, 0, .19, .22, .19, 12, 7);
    for (const side of [0, Math.PI]) {
      o.add("charm_paper", inlay(cloudTransfer(), curioBelly, side), 0, 0, 0);
      o.add("paper_gold", inlay(roundedStar(.114, .006, .011).translate(-.11,.094,0), curioBelly, side), 0, 0, 0);
      o.add("paper_gold", inlay(roundedStar(.057, .005, .008).translate(.174,.178,0), curioBelly, side), 0, 0, 0);
    }
  }, { triangle_limit: 5000 });

  const swallowWing = [
    [.08,.23],[.32,.457],[.63,.455],[.95,.342],[1.262,.234],[1.477,.064],
    [1.36,-.105],[1.048,-.121],[.899,-.294],[.703,-.325],[.457,-.498],[.205,-.500],[.079,-.346],
  ];
  const wingCurve = (x, y) => -.055 + .122 * Math.pow(Math.abs(x) / 1.48, 1.48) + .052 * Math.cos(y * 3.5);

  function ribbon(path) {
    const curve = new T.CatmullRomCurve3(path);
    const points = [], indices = [], segments = 21;
    for (let i = 0; i <= segments; i++) {
      const t = i / segments;
      const center = curve.getPointAt(t);
      const forward = curve.getTangentAt(t);
      const edge = v(-forward.y, forward.x, 0).normalize()
        .applyAxisAngle(forward, .65 * Math.sin(t * turn + .18));
      const depth = new T.Vector3().crossVectors(forward, edge).normalize();
      const halfWidth = (.055 + .048 * Math.sin(t * Math.PI)) * (1 - .79 * Math.pow(t, 4));
      for (const [across, thick] of [[-1,-1],[1,-1],[1,1],[-1,1]]) {
        points.push(...center.clone().addScaledVector(edge, across * halfWidth).addScaledVector(depth, thick * .014).toArray());
      }
      if (i === segments) break;
      for (let j = 0; j < 4; j++) {
        const a = i * 4 + j;
        const b = i * 4 + (j + 1) % 4;
        indices.push(a, b, a + 4, b, b + 4, a + 4);
      }
    }
    indices.push(0,2,1,0,3,2);
    const last = segments * 4;
    indices.push(last,last+1,last+2,last,last+2,last+3);
    const geometry = new T.BufferGeometry();
    geometry.setAttribute("position", new T.Float32BufferAttribute(points, 3));
    geometry.setIndex(indices);
    geometry.computeVertexNormals();
    return geometry;
  }

  plan(displayParts.mount, origin, false, (o) => {
    const cream = new T.Color("#FFF3E3"), blue = new T.Color("#49BCD6");
    for (const sign of [-1, 1]) {
      const outline = swallowWing.map(([x,y]) => [sign*x,y]);
      const outlineShape = roundedOutline(outline);
      const panel = sculpt(outlineShape, .044, .028, 3);
      const pos = panel.attributes.position;
      const normals = panel.attributes.normal;
      const n = v(0,0,0);
      for (let i = 0; i < pos.count; i++) {
        const x = pos.getX(i), y = pos.getY(i);
        pos.setZ(i, pos.getZ(i) + wingCurve(x,y));
        const dx = .122 * Math.sign(x) * Math.pow(Math.abs(x) / 1.48, .48);
        const dy = -.052 * 3.5 * Math.sin(y * 3.5);
        const nz = normals.getZ(i);
        n.set(normals.getX(i) - dx * nz, normals.getY(i) - dy * nz, nz).normalize();
        normals.setXYZ(i,n.x,n.y,n.z);
      }
      o.add("flight_silk", dyeMesh(panel, (x,y) => .04 + Math.pow(Math.abs(x)/1.49, .82) * 1.05 - y * .51,
        cream, blue), 0, 0, 0);
      const edge = outlineShape.getSpacedPoints(44).slice(0, -1);
      const brim = new T.CatmullRomCurve3(edge.map(({x,y}) => v(x,y,wingCurve(x,y) - .044)), true);
      o.add("flight_bone", new T.TubeGeometry(brim, 44, .023, 6, true), 0, 0, 0);
      o.tube("flight_bone", [v(sign*.196,-.075,-.055),v(sign*.52,.015,-.082),v(sign*.811,.063,-.055),
        v(sign*1.090,.09,-.012),v(sign*1.416,.072,.070)], .019, 20, 5);
      const tail = roundedOutline([[.06,-.402],[.235,-.483],[.439,-.798],[.410,-.918],[.254,-.786],
        [.135,-.665],[0,-.624]].map(([x,y]) => [sign*x,y]), .25);
      o.add("crane_blue", sculpt(tail,.065,.031), 0,0,.016);
      o.add("ribbon_gold", ribbon([v(sign*.172,-.574,-.013),v(sign*.28,-.811,.045),v(sign*.35,-1.035,.16),
        v(sign*.29,-1.25,.188),v(sign*.354,-1.47,.10),v(sign*.513,-1.72,.154),v(sign*.54,-1.86,.231)]), 0,0,0);
      o.oval("flight_bone", sign*.172,-.590,-.026,.160,.143,.107, 10, 6);
    }
    o.oval("crane_blue", 0, .036, .015, .557, 1.30, .379, 22, 12);
    o.oval("crane_frost", 0, .21, -.134, .390, .87, .177, 20, 10);
    o.oval("crane_blue", 0, .567, -.042, .425, .429, .325, 18, 10);
    o.oval("flight_bone", 0, .782, -.082, .162, .174, .125, 12, 8);
    for (const sign of [-1,1]) o.oval("ink_eye",sign*.126,.643,-.167,.069,.075,.041,10,6);
    o.add("flight_bone", roundedStar(.122,.017,.016), 0, .483, -.215);
    o.tube("flight_bone", [v(0,-.46,-.138),v(0,-.224,-.194),v(0,.068,-.219),v(0,.318,-.207)], .023, 15, 6);
  }, { triangle_limit: 6000 });
}
