// =====================================================================
// tolerance_test_B.scad — Only Piece B (the socket piece)
// For re-printing just Piece B after fixing the socket position bug
// =====================================================================

pin_w   = 15;
pin_d   = 10;
pin_h   = 8;
taper   = 8;
pin_t   = pin_h * tan(taper);

clearance = 0.2;
sock_w = pin_w + 2*clearance;
sock_d = pin_d + clearance;
sock_h = pin_h + clearance;
sock_t = sock_h * tan(taper);

block_w = 40;
block_d = 40;
block_h = 15;

difference() {
    cube([block_w, block_d, block_h]);

    // Socket: tapered trapezoid hole cut into the front face (Y=0)
    hull() {
        translate([block_w/2 - sock_w/2, 0, 3])
            cube([sock_w, sock_d, 0.01]);
        translate([block_w/2 - (sock_w + 2*sock_t)/2, 0, 3 + sock_h])
            cube([sock_w + 2*sock_t, sock_d, 0.01]);
    }
}