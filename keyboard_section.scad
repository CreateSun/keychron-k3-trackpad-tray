// =====================================================================
// keyboard_section.scad — Keyboard section (Piece KL and Piece KR)
// Simplified design: main body block + pocket cuts + external joint features
// =====================================================================

include <dimensions.scad>
include <shapes.scad>
include <dovetail.scad>

// ==================== Keyboard Half Piece ====================
// Generates one half (left or right) of the keyboard section
// half: "left" or "right"
//
// Coordinate system (local to each piece):
//   X: 0 to piece_kl_width (156mm)
//   Y: 0 to kb_section_depth (122mm)
//   Z: 0 is tray bottom (on desk surface)
module keyboard_section_piece(half="left") {
    // Step 1: Main body with cuts
    difference() {
        // Main wedge-shaped body block (keyboard's natural tilt)
        wedge_floor(
            piece_kl_width,
            kb_section_depth,
            kb_wall_height_front,
            kb_wall_height_rear
        );

        // Keyboard pocket cut
        keyboard_pocket_cut(half);

        // USB-C port notch (only on left piece)
        if (half == "left") {
            usb_c_notch();
        }

        // Width joint sockets (only on right piece's left edge)
        if (half == "right") {
            width_joint_sockets_kb();
        }

        // Anti-slip pad recesses on bottom surface
        // Flip piece upside down to cut recesses from the bottom
        mirror([0, 0, 1])
            translate([0, 0, -kb_wall_height_rear])
            anti_slip_pads(2, 2, piece_kl_width, kb_section_depth);
    }

    // Step 2: External joint features (added outside difference)
    // Dovetail pins for width joint (protruding from right edge of KL)
    if (half == "left") {
        width_joint_pins_kb();
    }

    // Dovetail pins for depth joint (protruding from rear edge of both halves)
    depth_joint_pins_kb();

    // Alignment pegs for depth joint (protruding from rear edge)
    depth_alignment_pegs_kb();
}

// ==================== Keyboard Pocket Cut ====================
// The pocket spans the FULL keyboard width in the assembled tray.
// For each half, we cut our portion of that pocket.
module keyboard_pocket_cut(half) {
    pocket_h = keyboard_body_rear_h + 1; // extra 1mm clearance at top

    if (half == "left") {
        // KL piece: pocket starts at X=tray_margin from left edge
        // Pocket width = piece_kl_width - tray_margin (156 - 3 = 153mm)
        // This leaves 3mm left wall
        translate([tray_margin, tray_margin, tray_floor_thickness])
            cube([piece_kl_width - tray_margin,
                  keyboard_depth + keyboard_pocket_clearance,
                  pocket_h]);
    } else {
        // KR piece: pocket starts at X=0 (extends full width to right margin)
        // Pocket width = piece_kl_width - tray_margin (156 - 3 = 153mm)
        // But also needs clearance from right wall (tray_margin)
        translate([0, tray_margin, tray_floor_thickness])
            cube([piece_kl_width - tray_margin,
                  keyboard_depth + keyboard_pocket_clearance,
                  pocket_h]);
    }
}

// ==================== USB-C Notch ====================
// Cut a notch in the left wall for the USB-C port
module usb_c_notch() {
    notch_y_center = tray_margin + keyboard_depth - keyboard_usbc_from_rear;
    notch_y_start  = notch_y_center - keyboard_usbc_width / 2;
    notch_z_bottom = tray_floor_thickness;
    notch_z_top    = tray_floor_thickness + keyboard_body_rear_h + 2;

    translate([-1, notch_y_start, notch_z_bottom])
        cube([tray_margin + 1.5, keyboard_usbc_width, notch_z_top - notch_z_bottom]);
}

// ==================== Width Joint Dovetail Pins (KL right edge) ====================
module width_joint_pins_kb() {
    spacing = kb_section_depth / (dovetail_count_width + 1);
    for (i = [1:dovetail_count_width]) {
        y_pos = i * spacing - dovetail_pin_w / 2;
        z_pos = tray_floor_thickness + 2;
        // Pin protrudes from right edge, extending outward (positive X)
        translate([piece_kl_width, y_pos, z_pos])
            dovetail_pin(dovetail_pin_w, dovetail_pin_d, dovetail_pin_h);
    }
}

// ==================== Width Joint Dovetail Sockets (KR left edge) ====================
module width_joint_sockets_kb() {
    spacing = kb_section_depth / (dovetail_count_width + 1);
    for (i = [1:dovetail_count_width]) {
        y_pos = i * spacing - dovetail_pin_w / 2;
        z_pos = tray_floor_thickness + 2;
        // Socket cut into left edge (extends from X=-dovetail_pin_d to X=0)
        translate([0, y_pos, z_pos])
            dovetail_socket(dovetail_pin_w, dovetail_pin_d, dovetail_pin_h);
    }
}

// ==================== Depth Joint Dovetail Pins ====================
// Pins protrude from rear edge (Y = kb_section_depth), extending rearward
module depth_joint_pins_kb() {
    spacing = piece_kl_width / (dovetail_count_depth + 1);
    for (i = [1:dovetail_count_depth]) {
        x_pos = i * spacing - dovetail_pin_w / 2;
        z_pos = tray_floor_thickness + 2;
        translate([x_pos, kb_section_depth, z_pos])
            dovetail_pin(dovetail_pin_w, dovetail_pin_d, dovetail_pin_h);
    }
}

// ==================== Depth Alignment Pegs ====================
module depth_alignment_pegs_kb() {
    peg_x_positions = [piece_kl_width / 3, 2 * piece_kl_width / 3];
    for (x_pos = peg_x_positions) {
        translate([x_pos, kb_section_depth, tray_floor_thickness])
            cylinder(d=peg_diameter, h=peg_depth, $fn=32);
    }
}