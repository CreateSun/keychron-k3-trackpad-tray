// =====================================================================
// piece_kr.scad — Renders Piece KR only (for STL export)
// Print with tray floor on Z=0 (bottom on build plate)
// =====================================================================

include <dimensions.scad>
include <keyboard_section.scad>;

keyboard_section_piece(half="right");