// =====================================================================
// macbook_tray.scad — Main entry point
// Renders assembly view or individual pieces based on configuration
// =====================================================================

include <dimensions.scad>
include <shapes.scad>
include <dovetail.scad>
include <keyboard_section.scad>
include <trackpad_section.scad>;

// ==================== Configuration ====================
// Use OpenSCAD Customizer to switch between views
render_view = "assembly"; // ["assembly", "piece_kl", "piece_kr", "piece_tp", "exploded"]

// ==================== Assembly View ====================
// Positions all pieces in their assembled positions
module assembly_view() {
    // Piece KL: left half of keyboard section
    keyboard_section_piece(half="left");

    // Piece KR: right half of keyboard section (shifted right by piece_kl_width)
    translate([piece_kl_width, 0, 0])
        keyboard_section_piece(half="right");

    // Piece TP: trackpad + palm rest section
    // Positioned at rear of keyboard section, centered
    // X offset: center the TP piece relative to the keyboard section center
    tp_x_offset = (kb_section_width - tp_section_width) / 2; // (312-166)/2 = 73mm
    tp_y_offset = kb_section_depth; // rear edge of keyboard section

    translate([tp_x_offset, tp_y_offset, 0])
        trackpad_section_piece();

    // Optional: show devices in position for reference
    // Keyboard (semi-transparent)
    %translate([tray_margin, tray_margin, tray_floor_thickness])
        cube([keyboard_width, keyboard_depth, keyboard_body_front_h]);

    // Trackpad (semi-transparent, in assembled TP position)
    %translate([tp_x_offset + tp_pocket_margin, tp_y_offset + palm_rest_gap, tp_pocket_floor_front])
        // Trackpad as wedge shape
        wedge_floor(trackpad_width, trackpad_depth, trackpad_front_h, trackpad_rear_h);
}

// ==================== Exploded View ====================
module exploded_view() {
    explode_gap = 15; // mm gap between pieces

    // Piece KL
    keyboard_section_piece(half="left");

    // Piece KR (shifted right with gap)
    translate([piece_kl_width + explode_gap, 0, 0])
        keyboard_section_piece(half="right");

    // Piece TP (shifted rearward with gap)
    tp_x_offset = (kb_section_width - tp_section_width) / 2;
    translate([tp_x_offset, kb_section_depth + explode_gap, 0])
        trackpad_section_piece();
}

// ==================== Render ====================
if (render_view == "assembly") {
    assembly_view();
} else if (render_view == "piece_kl") {
    // Render only Piece KL, positioned for printing (floor on Z=0)
    keyboard_section_piece(half="left");
} else if (render_view == "piece_kr") {
    // Render only Piece KR, positioned for printing
    keyboard_section_piece(half="right");
} else if (render_view == "piece_tp") {
    // Render only Piece TP, positioned for printing
    trackpad_section_piece();
} else if (render_view == "exploded") {
    exploded_view();
}