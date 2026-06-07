// =====================================================================
// tolerance_test.scad — Dovetail tolerance test piece (v4 FINAL)
// Simple, reliable design using only cube() and hull() for taper
// No debug markers, no polygon extrusion — maximum print reliability
// =====================================================================

// Pin/socket dimensions (same values as used in the actual tray)
pin_w   = 15;    // mm, dovetail width
pin_d   = 10;    // mm, dovetail depth
pin_h   = 8;     // mm, dovetail height
taper   = 8;     // degrees taper angle
pin_t   = pin_h * tan(taper);  // taper expansion per side at top

clearance = 0.2;  // mm, printing tolerance
sock_w = pin_w + 2*clearance;
sock_d = pin_d + clearance;
sock_h = pin_h + clearance;
sock_t = sock_h * tan(taper);

block_w = 40;
block_d = 40;
block_h = 15;

// ==================== Piece A (PIN protruding from front face) ====================
module test_piece_A() {
    cube([block_w, block_d, block_h]);

    // Dovetail pin: tapered trapezoid protruding from Y=0 face
    // Bottom (Z=3): width = pin_w
    // Top (Z=3+pin_h): width = pin_w + 2*pin_t (wider due to taper)
    hull() {
        // Bottom slice (thin, narrow)
        translate([block_w/2 - pin_w/2, -pin_d, 3])
            cube([pin_w, pin_d, 0.01]);
        // Top slice (thin, wider due to taper)
        translate([block_w/2 - (pin_w + 2*pin_t)/2, -pin_d, 3 + pin_h])
            cube([pin_w + 2*pin_t, pin_d, 0.01]);
    }
}

// ==================== Piece B (SOCKET cut into front face) ====================
module test_piece_B() {
    difference() {
        cube([block_w, block_d, block_h]);

        // Dovetail socket: tapered trapezoid hole cut into Y=0 face
        // Bottom (Z=3): width = sock_w
        // Top (Z=3+sock_h): width = sock_w + 2*sock_t
        hull() {
            // Bottom slice (thin, narrow)
            translate([block_w/2 - sock_w/2, 0, 3])
                cube([sock_w, sock_d, 0.01]);
            // Top slice (thin, wider)
            translate([block_w/2 - (sock_w + 2*sock_t)/2, 0, 3 + sock_h])
                cube([sock_w + 2*sock_t, sock_d, 0.01]);
        }
    }
}

// ==================== Render ====================
render_mode = "pair"; // ["pair", "assembly"]

if (render_mode == "pair") {
    test_piece_A();
    translate([block_w + 10, 0, 0])
        test_piece_B();
} else {
    test_piece_B();
}