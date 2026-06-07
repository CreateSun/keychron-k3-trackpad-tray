// =====================================================================
// dimensions.scad — MacBook-style Tray for Keychron K3 Max + Magic Trackpad 2
// All parametric constants and computed values
// =====================================================================

// ==================== DEVICE MEASUREMENTS ====================

// Keychron K3 Max (京东京造 K3 Max) — 84-key low-profile
keyboard_width         = 306;    // mm
keyboard_depth         = 116;    // mm
keyboard_body_front_h  = 11;     // mm, bottom to top plate at front edge
keyboard_body_rear_h   = 15;     // mm, bottom to top plate at rear edge
keyboard_keycap_h      = 8;      // mm, average LSA low-profile keycap height
keyboard_tilt_angle    = atan((keyboard_body_rear_h - keyboard_body_front_h) / keyboard_depth); // ~1.97°

// USB-C port on left side, ~23mm from rear (top) edge
keyboard_usbc_from_rear = 23;    // mm
keyboard_usbc_width     = 10;    // mm, width of the notch opening
keyboard_usbc_depth     = 6;     // mm, depth of notch into the wall

// Apple Magic Trackpad 2
trackpad_width         = 160;    // mm
trackpad_depth         = 115;    // mm (114.9mm)
trackpad_front_h       = 4.9;    // mm, thin edge (toward user)
trackpad_rear_h        = 10.9;   // mm, thick edge (away from user)
trackpad_slope_angle   = atan((trackpad_rear_h - trackpad_front_h) / trackpad_depth); // ~2.97°

// MacBook Pro 16" trackpad reference
trackpad_exposed_depth = 99;     // mm, MacBook-sized exposure
trackpad_hidden_depth  = trackpad_depth - trackpad_exposed_depth; // 16mm

// ==================== TRAY DESIGN PARAMETERS ====================

tray_wall_thickness    = 3;      // mm, minimum structural wall
tray_floor_thickness   = 3;      // mm, base slab thickness
tray_rim_height        = 1.5;    // mm, lip above device surface (reduced for easier insertion)
tray_margin            = 3;      // mm, margin around devices in pockets
tray_corner_radius     = 3;      // mm, MacBook aesthetic rounded corners

// Palm rest gap (MacBook Pro 16" style)
palm_rest_gap          = 15;     // mm between keyboard rear edge and trackpad front edge

// ==================== COMPUTED — HEIGHT ALIGNMENT ====================

// Keycap surface height at keyboard front edge (reference point)
H_keycap = tray_floor_thickness + keyboard_body_front_h + keyboard_keycap_h; // 3+11+8 = 22mm

// Height difference: keycaps should be 5mm above trackpad surface
keycap_above_trackpad = 5;  // mm

// Trackpad target surface height (5mm below keycap surface)
H_trackpad = H_keycap - keycap_above_trackpad; // 22 - 5 = 17mm

// Trackpad pocket floor heights (from tray bottom exterior surface)
// Compensate wedge: front support taller, rear support thinner
tp_pocket_floor_front = H_trackpad - trackpad_front_h;  // 17 - 4.9 = 12.1mm
tp_pocket_floor_rear  = H_trackpad - trackpad_rear_h;   // 17 - 10.9 = 6.1mm

// Tray heights at keyboard section (walls only, keycaps protrude above)
kb_wall_height_front = tray_floor_thickness + keyboard_body_front_h + tray_rim_height; // 3+11+1.5 = 15.5mm
kb_wall_height_rear  = tray_floor_thickness + keyboard_body_rear_h + tray_rim_height;  // 3+15+1.5 = 18.5mm

// Tray total height at trackpad section (uniform, slope-compensated)
tp_section_height = H_trackpad + tray_rim_height; // 17 + 1.5 = 18.5mm

// ==================== COMPUTED — SECTION DIMENSIONS ====================

// Keyboard section
kb_front_rim   = tray_margin;     // 3mm
kb_rear_rim    = tray_wall_thickness; // 3mm
kb_section_width  = keyboard_width + 2 * tray_margin;  // 306+6 = 312mm
kb_section_depth  = kb_front_rim + keyboard_depth + kb_rear_rim; // 3+116+3 = 122mm

// Trackpad section
tp_pocket_margin   = 3;    // mm
tp_section_width   = trackpad_width + 2 * tp_pocket_margin;  // 160+6 = 166mm
tp_section_depth   = palm_rest_gap + trackpad_depth + tray_wall_thickness + tray_margin; // 15+115+3+3 = 136mm

// ==================== COMPUTED — PIECE DIMENSIONS (for printing) ====================

// Piece KL: left half of keyboard section
piece_kl_width  = kb_section_width / 2;  // 156mm
piece_kl_depth  = kb_section_depth;       // 122mm

// Piece KR: right half of keyboard section
piece_kr_width  = kb_section_width / 2;  // 156mm
piece_kr_depth  = kb_section_depth;       // 122mm

// Piece TP: trackpad + palm rest
piece_tp_width  = tp_section_width;  // 166mm
piece_tp_depth  = tp_section_depth;  // 136mm

// ==================== DOVETAIL PARAMETERS ====================

dovetail_count_width   = 3;    // dovetails along width joint (KL↔KR)
dovetail_count_depth   = 2;    // dovetails along depth joint per half (KL↔TP, KR↔TP)
dovetail_pin_w         = 15;   // mm, width along joint line
dovetail_pin_d         = 10;   // mm, depth into piece
dovetail_pin_h         = 8;    // mm, height
dovetail_taper_angle   = 8;    // degrees
dovetail_clearance     = 0.2;  // mm, printing tolerance

// Alignment peg parameters
peg_diameter           = 5;    // mm
peg_hole_diameter      = 5.3;  // mm (0.3mm clearance)
peg_depth              = 8;    // mm

// ==================== ANTI-SLIP PAD RECESS ====================

anti_slip_diameter     = 6;    // mm
anti_slip_depth        = 0.5;  // mm

// ==================== KEYBOARD POCKET CLEARANCE ====================

keyboard_pocket_clearance = 1; // mm per side (2mm total width/depth clearance for easy insertion)