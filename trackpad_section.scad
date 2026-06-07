// =====================================================================
// trackpad_section.scad — Trackpad + Palm Rest section (Piece TP)
// Simplified design: main block + pocket cuts + joint sockets
// =====================================================================

include <dimensions.scad>
include <shapes.scad>
include <dovetail.scad>

// ==================== Trackpad Section Piece ====================
//
// Coordinate system (local to Piece TP):
//   X: 0 to piece_tp_width (166mm)
//   Y: 0 to piece_tp_depth (136mm)
//   Z: 0 is tray bottom (desk surface)
//
// Layout (Y axis, front to rear):
//   Y=0:    Front edge (mates with keyboard section rear edge)
//   Y=15:   Front edge of trackpad pocket opening (palm_rest_gap)
//   Y=114:  Rear edge of exposed trackpad (15 + 99 = 114)
//   Y=130:  Rear edge of trackpad pocket (15 + 115 = 130)
//   Y=136:  Rear edge of piece (6mm rear wall)
//
// Layout (X axis):
//   X=3:    Left edge of trackpad pocket
//   X=163:  Right edge of trackpad pocket (3 + 160)

module trackpad_section_piece() {
    difference() {
        // Main solid block — uniform height (18.5mm) thanks to slope compensation
        rounded_rect(piece_tp_width, piece_tp_depth, tp_section_height, tray_corner_radius);

        // Trackpad pocket (wedge-compensated)
        trackpad_pocket_cut();

        // Palm rest depression (slight concavity for comfort)
        palm_rest_depression();

        // Trackpad retention lip (stepped overhang around opening)
        trackpad_retention_lip();

        // Joint sockets at front edge
        depth_joint_sockets_tp();

        // Anti-slip pad recesses on bottom
        mirror([0, 0, 1])
            translate([0, 0, -tp_section_height])
            anti_slip_pads(2, 3, piece_tp_width, piece_tp_depth);
    }
}

// ==================== Trackpad Pocket Cut ====================
// Cuts the wedge-compensated pocket for the Magic Trackpad 2
module trackpad_pocket_cut() {
    pocket_x = tp_pocket_margin;  // 3mm from left edge
    pocket_y = palm_rest_gap;     // 15mm from front edge
    pocket_w = trackpad_width + keyboard_pocket_clearance;
    pocket_d = trackpad_depth + keyboard_pocket_clearance;

    translate([pocket_x, pocket_y, 0])
        wedge_pocket(pocket_w, pocket_d, tp_section_height,
                     tp_pocket_floor_front, tp_pocket_floor_rear);
}

// ==================== Palm Rest Depression ====================
// Creates a slight concavity on the palm rest area (Y: 0 to palm_rest_gap)
module palm_rest_depression() {
    palm_rest_h = H_trackpad - 0.5;  // 0.5mm below trackpad surface

    translate([0, 0, palm_rest_h])
        cube([piece_tp_width, palm_rest_gap, tp_section_height - palm_rest_h + 0.1]);
}

// ==================== Trackpad Retention Lip ====================
// A stepped lip inside the trackpad pocket opening that prevents the
// trackpad from sliding out upward.
module trackpad_retention_lip() {
    lip_overhang = tray_rim_height; // 1.5mm inward overhang
    lip_height   = tray_rim_height; // 1.5mm tall
    exposed_start_y = palm_rest_gap;
    exposed_depth_y = trackpad_exposed_depth;
    pocket_x = tp_pocket_margin;
    pocket_w = trackpad_width + keyboard_pocket_clearance;

    // Left side lip (at X = pocket_x, inside the pocket)
    translate([pocket_x, exposed_start_y, H_trackpad])
        stepped_lip(exposed_depth_y, lip_overhang, lip_height, steps=3);

    // Right side lip (at X = pocket_x + pocket_w - lip_overhang)
    translate([pocket_x + pocket_w - lip_overhang, exposed_start_y, H_trackpad])
        stepped_lip(exposed_depth_y, lip_overhang, lip_height, steps=3);

    // Front side lip (at Y = exposed_start_y, inside the pocket)
    translate([pocket_x, exposed_start_y, H_trackpad])
        rotate([0, 0, 90])
        stepped_lip(pocket_w, lip_overhang, lip_height, steps=3);

    // Rear side: no lip needed — the rear 16mm wall covers the trackpad
}

// ==================== Depth Joint Sockets ====================
// Socket positions match the dovetail pins and pegs on KL and KR pieces.
//
// In assembled tray:
//   Keyboard section: X=0 to 312mm (center at X=156mm)
//   TP piece: X=73 to 239mm (center at X=156mm, offset = 73mm from keyboard left)
//
// KL pins are at X within 0-156mm range.
// KR pins are at X within 156-312mm range.
// TP piece local X range: 0-166mm corresponds to assembled X: 73-239mm.
//
// Overlap zones:
//   KL↔TP: assembled X = 73 to 156 → TP local X = 0 to 83
//   KR↔TP: assembled X = 156 to 239 → TP local X = 83 to 166
module depth_joint_sockets_tp() {
    tp_x_offset = (kb_section_width - tp_section_width) / 2; // 73mm

    // KL dovetail pin positions (in assembled coords):
    spacing_kl = piece_kl_width / (dovetail_count_depth + 1);
    for (i = [1:dovetail_count_depth]) {
        assembled_x = i * spacing_kl - dovetail_pin_w / 2;
        local_x = assembled_x - tp_x_offset;
        // Only create socket if the pin falls within TP piece range (0 to 166mm)
        if (local_x >= 0 && local_x + dovetail_pin_w + 2 * dovetail_clearance <= piece_tp_width) {
            translate([local_x, 0, tray_floor_thickness + 2])
                dovetail_socket(dovetail_pin_w, dovetail_pin_d, dovetail_pin_h);
        }
    }

    // KR dovetail pin positions (in assembled coords):
    spacing_kr = piece_kl_width / (dovetail_count_depth + 1);
    for (i = [1:dovetail_count_depth]) {
        assembled_x = piece_kl_width + i * spacing_kr - dovetail_pin_w / 2;
        local_x = assembled_x - tp_x_offset;
        if (local_x >= 0 && local_x + dovetail_pin_w + 2 * dovetail_clearance <= piece_tp_width) {
            translate([local_x, 0, tray_floor_thickness + 2])
                dovetail_socket(dovetail_pin_w, dovetail_pin_d, dovetail_pin_h);
        }
    }

    // Alignment peg holes (matching peg positions from KL and KR)
    // KL pegs at assembled X: piece_kl_width/3 and 2*piece_kl_width/3
    kl_peg1_assembled = piece_kl_width / 3;
    kl_peg2_assembled = 2 * piece_kl_width / 3;
    // KR pegs at assembled X: piece_kl_width + piece_kl_width/3 and piece_kl_width + 2*piece_kl_width/3
    kr_peg1_assembled = piece_kl_width + piece_kl_width / 3;
    kr_peg2_assembled = piece_kl_width + 2 * piece_kl_width / 3;

    peg_positions_assembled = [kl_peg1_assembled, kl_peg2_assembled, kr_peg1_assembled, kr_peg2_assembled];

    for (peg_x = peg_positions_assembled) {
        local_x = peg_x - tp_x_offset;
        if (local_x >= 0 && local_x + peg_hole_diameter <= piece_tp_width) {
            translate([local_x, 0, tray_floor_thickness])
                cylinder(d=peg_hole_diameter, h=peg_depth + 0.1, $fn=32);
        }
    }

    // Glue-friendly flat slots at the front face (2 slots for structural reinforcement)
    slot_w = 20;
    slot_d = 8;
    slot_h = 6;

    // Two slots at the overlap center points
    overlap_center_kl = (0 + 83) / 2; // ~41.5mm in TP local coords
    overlap_center_kr = (83 + 166) / 2; // ~124.5mm in TP local coords

    translate([overlap_center_kl - slot_w/2, 0, tray_floor_thickness + 1])
        cube([slot_w, slot_d, slot_h]);
    translate([overlap_center_kr - slot_w/2, 0, tray_floor_thickness + 1])
        cube([slot_w, slot_d, slot_h]);
}