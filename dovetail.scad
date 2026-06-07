// =====================================================================
// dovetail.scad — Dovetail joint modules for multi-piece assembly
// =====================================================================

include <dimensions.scad>;

// ==================== Dovetail Pin (Male) ====================
// Creates a single dovetail pin protrusion
// w: width along joint line (X for depth joints, Y for width joints)
// d: depth into the piece body
// h: height (Z dimension)
// taper: taper angle in degrees (typical 6-10°)
module dovetail_pin(w, d, h, taper=dovetail_taper_angle) {
    t = h * tan(taper);
    // Build using hull() for reliable mesh generation
    // Bottom rectangle (narrower) at Z=0
    // Top rectangle (wider, tapered) at Z=h
    hull() {
        // Bottom cross-section (w x d rectangle)
        translate([0, 0, 0])
            cube([w, d, 0.01]);
        // Top cross-section (wider due to taper, same depth)
        translate([-t, 0, h])
            cube([w + 2*t, d, 0.01]);
    }
}

// ==================== Dovetail Socket (Female) ====================
// Creates a dovetail socket cutout (slightly larger than pin for tolerance)
// w, d, h: dimensions matching the pin (clearance will be added)
// taper: same taper angle as the pin
// clearance: printing tolerance (default from dimensions.scad)
module dovetail_socket(w, d, h, taper=dovetail_taper_angle, clearance=dovetail_clearance) {
    t = (h + clearance) * tan(taper);
    w2 = w + 2 * clearance;
    d2 = d + clearance;
    h2 = h + clearance;
    // Build using hull() for reliable mesh generation (same shape as pin, just larger)
    hull() {
        translate([0, 0, 0])
            cube([w2, d2, 0.01]);
        translate([-t, 0, h2])
            cube([w2 + 2*t, d2, 0.01]);
    }
}

// ==================== Width Joint Dovetail Set ====================
// Generates a set of dovetail pins along the width joint (KL↔KR boundary)
// This joint runs along the Y axis at X = piece_kl_width
// placed_on: "left" means pins protrude from right edge (KL)
//            "right" means sockets cut into left edge (KR)
// piece_depth: depth of the piece (Y dimension)
// z_start: Z coordinate of the dovetail zone bottom
module width_joint_dovetails(placed_on="left", piece_depth, z_start=tray_floor_thickness) {
    spacing = piece_depth / (dovetail_count_width + 1);
    for (i = [1:dovetail_count_width]) {
        y_pos = i * spacing - dovetail_pin_w / 2;
        z_pos = z_start;
        if (placed_on == "left") {
            // Pin protrudes from right edge (X = piece_kl_width)
            translate([piece_kl_width, y_pos, z_pos])
                dovetail_pin(dovetail_pin_w, dovetail_pin_d, dovetail_pin_h);
        }
    }
}

// Width joint sockets (for KR piece, cut into left edge)
module width_joint_sockets(piece_depth, z_start=tray_floor_thickness) {
    spacing = piece_depth / (dovetail_count_width + 1);
    for (i = [1:dovetail_count_width]) {
        y_pos = i * spacing - dovetail_pin_w / 2;
        z_pos = z_start;
        // Socket cut into left edge at X = 0 (goes negative X)
        translate([-dovetail_pin_d, y_pos, z_pos])
            dovetail_socket(dovetail_pin_w, dovetail_pin_d, dovetail_pin_h);
    }
}

// ==================== Depth Joint Dovetail Set ====================
// Generates a set of dovetail pins/sockets along the depth joint (KB↔TP boundary)
// This joint runs along the X axis at Y = kb_section_depth
// placed_on: "kb" means pins protrude from rear edge of keyboard section
//            "tp" means sockets cut into front edge of trackpad section
// piece_width: width of the piece (X dimension, varies per half)
// z_start: Z coordinate of dovetail zone bottom
module depth_joint_dovetails(placed_on="kb", piece_width, z_start=tray_floor_thickness) {
    spacing = piece_width / (dovetail_count_depth + 1);
    for (i = [1:dovetail_count_depth]) {
        x_pos = i * spacing - dovetail_pin_w / 2;
        z_pos = z_start;
        if (placed_on == "kb") {
            // Pin protrudes from rear edge (Y = kb_section_depth)
            // Oriented: width along X, depth along Y (into piece body = negative Y)
            // For dovetail pins, the "d" parameter should extend INTO the piece
            // We rotate so the pin protrudes rearward (positive Y) from the rear face
            translate([x_pos, kb_section_depth, z_pos])
                rotate([0, 0, 0])
                dovetail_pin(dovetail_pin_w, dovetail_pin_d, dovetail_pin_h);
        }
    }
}

// Depth joint sockets (for TP piece, cut into front edge)
// offset_x: X offset if the TP piece starts at different X than 0
module depth_joint_sockets(piece_width, offset_x=0, z_start=tray_floor_thickness) {
    spacing = piece_width / (dovetail_count_depth + 1);
    for (i = [1:dovetail_count_depth]) {
        x_pos = i * spacing - dovetail_pin_w / 2;
        z_pos = z_start;
        // Socket at front edge (Y = 0, extends into piece = positive Y)
        translate([x_pos + offset_x, -dovetail_pin_d, z_pos])
            dovetail_socket(dovetail_pin_w, dovetail_pin_d, dovetail_pin_h);
    }
}

// ==================== Alignment Peg Set ====================
// Generates alignment pegs at depth joint locations
// offset_x: X offset for positioning
module depth_alignment_pegs(piece_width, offset_x=0, z_start=tray_floor_thickness) {
    peg_spacing = piece_width / 3;
    for (i = [1:2]) {
        x_pos = i * peg_spacing;
        translate([x_pos + offset_x, kb_section_depth, z_start])
            alignment_peg(peg_diameter, peg_depth);
    }
}

module alignment_peg(diameter, depth) {
    cylinder(d=diameter, h=depth, $fn=32);
}

// Depth alignment peg holes (for TP piece)
module depth_alignment_peg_holes(piece_width, offset_x=0, z_start=tray_floor_thickness) {
    peg_spacing = piece_width / 3;
    for (i = [1:2]) {
        x_pos = i * peg_spacing;
        translate([x_pos + offset_x, 0, z_start])
            cylinder(d=peg_hole_diameter, h=peg_depth + 0.1, $fn=32);
    }
}

// ==================== Anti-Slip Pad Placement ====================
// Generates anti-slip pad recess positions on the bottom of a piece
// count_x, count_y: number of pads along each axis
// piece_width, piece_depth: piece dimensions
module anti_slip_pads(count_x, count_y, piece_width, piece_depth) {
    margin_x = piece_width / (count_x + 1);
    margin_y = piece_depth / (count_y + 1);
    for (i = [1:count_x]) {
        for (j = [1:count_y]) {
            x = i * margin_x;
            y = j * margin_y;
            translate([x, y, -0.1])
                cylinder(d=anti_slip_diameter, h=anti_slip_depth + 0.1, $fn=32);
        }
    }
}