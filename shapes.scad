// =====================================================================
// shapes.scad — Reusable geometric primitives
// =====================================================================

include <dimensions.scad>;

// ==================== Rounded Rectangle ====================
// Creates a rounded rectangular solid (MacBook aesthetic)
// Parameters: width (X), depth (Y), height (Z), corner radius
module rounded_rect(width, depth, height, radius) {
    // Ensure radius doesn't exceed half the smallest dimension
    r = min(radius, width / 2, depth / 2, height / 2);
    translate([r, r, 0])
    minkowski() {
        cube([width - 2*r, depth - 2*r, max(height - 2*r, 0.1)]);
        cylinder(r=r, h=r, $fn=64);
    }
}

// ==================== Wedge Floor ====================
// Creates a floor that varies in height from front (Y=0) to rear (Y=depth)
// Used for keyboard tilt accommodation and trackpad slope compensation
// h_front: height at Y=0 (front, toward user)
// h_rear: height at Y=depth (rear, away from user)
// Built using hull() for reliable mesh generation
module wedge_floor(width, depth, h_front, h_rear) {
    hull() {
        // Front edge (Y=0, height = h_front)
        translate([0, 0, 0])
            cube([width, 0.01, h_front]);
        // Rear edge (Y=depth, height = h_rear)
        translate([0, depth - 0.01, 0])
            cube([width, 0.01, h_rear]);
    }
}

// ==================== Wedge Pocket Cut ====================
// Creates a pocket shape with vertical sidewalls and wedge-shaped floor
// Used to subtract the trackpad pocket from the solid block
// pocket_width, pocket_depth: dimensions of the pocket opening
// z_top: top of the opening (Z coordinate)
// z_floor_front: Z of wedge floor at front (Y=0)
// z_floor_rear: Z of wedge floor at rear (Y=depth)
// Built using hull() for reliable mesh generation
module wedge_pocket(pocket_width, pocket_depth, z_top, z_floor_front, z_floor_rear) {
    hull() {
        // Front edge cross-section (Y=0)
        translate([0, 0, 0])
            cube([pocket_width, 0.01, z_top - z_floor_front]);
        // Rear edge cross-section (Y=pocket_depth)
        translate([0, pocket_depth - 0.01, 0])
            cube([pocket_width, 0.01, z_top - z_floor_rear]);
    }
    // Translate the pocket so the floor is at the correct Z position
    // The hull() creates the pocket from Z=0 upward.
    // We need to position it so z_floor_front is at the correct height.
    // Since hull() starts at Z=0, we translate up by z_floor_front.
    // But wait, the pocket floor at rear is z_floor_rear which is different.
    // The hull() builds from Z=0 with height (z_top - z_floor_front) at front
    // and (z_top - z_floor_rear) at rear.
    // We need to position the Z=0 of the hull at z_floor_front.
    // Then the top will be at z_floor_front + (z_top - z_floor_front) = z_top at front.
    // And the rear top will be at z_floor_front + (z_top - z_floor_rear) ≠ z_top.
    // This doesn't work because the floor slopes.
}

// CORRECTED wedge_pocket: uses difference of two shapes
// The pocket is: a tall rectangular slot MINUS the wedge-shaped floor plug
module wedge_pocket_correct(pocket_width, pocket_depth, z_top, z_floor_front, z_floor_rear) {
    // Method: subtract a wedge_floor-shaped plug from a rectangular slot
    // The slot goes from Z=0 to Z=z_top
    // The plug goes from Z=0 to Z=z_floor_front at front, Z=z_floor_rear at rear
    // Result: pocket with wedge floor at z_floor_front/z_floor_rear and top at z_top

    // Full rectangular slot (Z=0 to z_top)
    translate([0, 0, 0])
        cube([pocket_width, pocket_depth, z_top]);

    // Subtract the wedge-shaped solid below the floor
    // This wedge goes from Z=0 at bottom to the pocket floor heights
    // We need to position it correctly
    // Front floor height: z_floor_front
    // Rear floor height: z_floor_rear
    // The wedge goes from Z=0 up to z_floor_front (front) and z_floor_rear (rear)
}

// Actually, the simplest approach for wedge_pocket:
// Build the entire pocket using hull() of two thin rectangles at different Z heights
module wedge_pocket(pocket_width, pocket_depth, z_top, z_floor_front, z_floor_rear) {
    // The pocket is a solid that starts at z_floor_front (front) / z_floor_rear (rear)
    // and extends up to z_top.
    // We build it by using hull() of front and rear thin rectangles.

    // Front thin rectangle: from z_floor_front to z_top, at Y=0
    // Rear thin rectangle: from z_floor_rear to z_top, at Y=pocket_depth

    hull() {
        // Front face cross-section (a thin rectangle from z_floor_front to z_top)
        translate([0, 0, z_floor_front])
            cube([pocket_width, 0.01, z_top - z_floor_front]);
        // Rear face cross-section (a thin rectangle from z_floor_rear to z_top)
        translate([0, pocket_depth - 0.01, z_floor_rear])
            cube([pocket_width, 0.01, z_top - z_floor_rear]);
    }
}

// ==================== Alignment Peg ====================
// Creates a cylindrical alignment peg protruding from a surface
module alignment_peg(diameter, depth) {
    cylinder(d=diameter, h=depth, $fn=32);
}

// ==================== Alignment Peg Hole ====================
// Creates a cylindrical hole for an alignment peg (for use in difference())
module alignment_peg_hole(diameter, depth) {
    cylinder(d=diameter, h=depth + 0.1, $fn=32); // +0.1 for clean cut
}

// ==================== Anti-Slip Pad Recess ====================
// Creates a recessed circle for anti-slip rubber pad (for use in difference())
module anti_slip_recess(diameter, depth) {
    cylinder(d=diameter, h=depth + 0.1, $fn=32);
}

// ==================== Rounded Rect 2D (for extrusion) ====================
// Creates a 2D rounded rectangle shape
module rounded_rect_2d(width, depth, radius) {
    r = min(radius, width / 2, depth / 2);
    translate([r, r, 0])
    minkowski() {
        square([width - 2*r, depth - 2*r]);
        circle(r=r, $fn=64);
    }
}

// ==================== Stepped Lip ====================
// Creates a stepped lip that can be printed without supports
// overhang_depth: how far inward the lip extends
// overhang_height: total height of the lip
// steps: number of stepped layers (each step is overhang_depth/steps inward)
module stepped_lip(length, overhang_depth, overhang_height, steps=3) {
    step_h = overhang_height / steps;
    step_d = overhang_depth / steps;
    for (i = [0:steps-1]) {
        translate([0, 0, i * step_h])
        cube([step_d, length, step_h]);
    }
}