/*
  2025 Toyota Camry XSE 19-inch wheel opening reference

  This is a first-pass, parametric model built from:
  - Toyota's XSE wheel description
  - an OEM wheel listing for 42611-AQ040
  - the front-facing wheel photo you provided

  The goal is to approximate one spoke opening and a matching plug.

  Mode:
    0 = wheel reference only
    1 = plug only
    2 = both side by side
*/

mode = 2;

wheel_od = 482.6;               // 19 in
wheel_face_thickness = 10.0;     // simplified face thickness
hub_bore = 60.1;
lug_circle = 114.3;
lug_hole_d = 15.5;
lug_count = 5;
opening_count = 5;
opening_center_radius = 143;
opening_rot_offset = 0;

// Photo-traced opening outline, normalized around the opening center.
// Units here are in pixels from the traced crop, then scaled to mm below.
px_to_mm = 1.27;
opening_pts_px = [
  [-60,  35],
  [-49,   5],
  [-36, -28],
  [-24, -58],
  [  0, -76],
  [ 24, -72],
  [ 44, -58],
  [ 60, -38],
  [ 72, -10],
  [ 74,  18],
  [ 68,  46],
  [ 54,  67],
  [ 32,  82],
  [  6,  88],
  [-20,  83],
  [-40,  70],
  [-55,  50]
];

opening_pts = [for (p = opening_pts_px) [p[0] * px_to_mm, p[1] * px_to_mm]];

plug_clearance = 0.45;
plug_face_thickness = 2.2;
plug_body_thickness = 5.0;
rear_tab_thickness = 1.6;
rear_tab_width = 14;
rear_tab_depth = 9;

module opening_shape(clearance = 0) {
  if (clearance != 0) {
    offset(delta = clearance) polygon(points = opening_pts);
  } else {
    polygon(points = opening_pts);
  }
}

module wheel_reference() {
  difference() {
    union() {
      // Simplified face and rim reference.
      cylinder(d = wheel_od, h = wheel_face_thickness, $fn = 180);
      cylinder(d = 120, h = wheel_face_thickness, $fn = 90);
    }

    cylinder(d = hub_bore, h = wheel_face_thickness + 2, $fn = 90);

    // Five repeated openings, positioned roughly like the photo.
    for (i = [0 : opening_count - 1]) {
      rotate([0, 0, opening_rot_offset + i * 360 / opening_count])
        translate([0, opening_center_radius, -1])
          linear_extrude(height = wheel_face_thickness + 2)
            opening_shape(clearance = 0.8);
    }

    for (i = [0 : lug_count - 1]) {
      rotate([0, 0, i * 360 / lug_count - 90])
        translate([lug_circle / 2, 0, -1])
          cylinder(d = lug_hole_d, h = wheel_face_thickness + 2, $fn = 40);
    }
  }
}

module rear_tabs() {
  tab_z = plug_face_thickness + plug_body_thickness - rear_tab_thickness;

  // Simple retention tabs for concept purposes.
  translate([-34, 0, tab_z]) cube([rear_tab_width, rear_tab_depth, rear_tab_thickness], center = true);
  translate([34, 0, tab_z]) cube([rear_tab_width, rear_tab_depth, rear_tab_thickness], center = true);
  translate([0, 42, tab_z]) cube([rear_tab_width, rear_tab_depth, rear_tab_thickness], center = true);
}

module plug() {
  union() {
    linear_extrude(height = plug_face_thickness)
      opening_shape(clearance = -plug_clearance);

    translate([0, 0, plug_face_thickness])
      linear_extrude(height = plug_body_thickness)
        opening_shape(clearance = -plug_clearance);

    rear_tabs();
  }
}

if (mode == 0) {
  wheel_reference();
} else if (mode == 1) {
  plug();
} else {
  color([0.30, 0.30, 0.30]) wheel_reference();
  translate([wheel_od * 0.72, 0, 0]) color([0.94, 0.58, 0.18]) plug();
}
