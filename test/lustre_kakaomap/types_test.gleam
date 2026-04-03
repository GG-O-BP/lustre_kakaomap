import lustre_kakaomap/types

pub fn map_type_id_to_string_test() {
  assert types.map_type_id_to_string(types.Roadmap) == "ROADMAP"
  assert types.map_type_id_to_string(types.Skyview) == "SKYVIEW"
  assert types.map_type_id_to_string(types.Hybrid) == "HYBRID"
}

pub fn overlay_map_type_id_to_string_test() {
  assert types.overlay_map_type_id_to_string(types.Traffic) == "TRAFFIC"
  assert types.overlay_map_type_id_to_string(types.Terrain) == "TERRAIN"
  assert types.overlay_map_type_id_to_string(types.Bicycle) == "BICYCLE"
  assert types.overlay_map_type_id_to_string(types.BicycleHybrid)
    == "BICYCLE_HYBRID"
  assert types.overlay_map_type_id_to_string(types.UseDistrict)
    == "USE_DISTRICT"
  assert types.overlay_map_type_id_to_string(types.RoadviewOverlay)
    == "ROADVIEW"
  assert types.overlay_map_type_id_to_string(types.Overlay) == "OVERLAY"
}

pub fn control_position_to_string_test() {
  assert types.control_position_to_string(types.Top) == "TOP"
  assert types.control_position_to_string(types.TopLeft) == "TOPLEFT"
  assert types.control_position_to_string(types.TopRight) == "TOPRIGHT"
  assert types.control_position_to_string(types.Left) == "LEFT"
  assert types.control_position_to_string(types.Right) == "RIGHT"
  assert types.control_position_to_string(types.BottomLeft) == "BOTTOMLEFT"
  assert types.control_position_to_string(types.Bottom) == "BOTTOM"
  assert types.control_position_to_string(types.BottomRight) == "BOTTOMRIGHT"
}

pub fn control_type_to_string_test() {
  assert types.control_type_to_string(types.MapTypeControl) == "MapTypeControl"
  assert types.control_type_to_string(types.ZoomControl) == "ZoomControl"
}

pub fn stroke_style_to_string_test() {
  assert types.stroke_style_to_string(types.Solid) == "solid"
  assert types.stroke_style_to_string(types.Dash) == "dash"
  assert types.stroke_style_to_string(types.Dot) == "dot"
  assert types.stroke_style_to_string(types.Dashdot) == "dashdot"
  assert types.stroke_style_to_string(types.Shortdash) == "shortdash"
  assert types.stroke_style_to_string(types.Longdash) == "longdash"
  assert types.stroke_style_to_string(types.Longdashdot) == "longdashdot"
  assert types.stroke_style_to_string(types.Longdashdotdot) == "longdashdotdot"
}

pub fn copyright_position_to_string_test() {
  assert types.copyright_position_to_string(types.CopyrightBottomLeft)
    == "BOTTOMLEFT"
  assert types.copyright_position_to_string(types.CopyrightBottomRight)
    == "BOTTOMRIGHT"
}

// --- parse_map_type_id ---

pub fn parse_map_type_id_roadmap_test() {
  assert types.parse_map_type_id("ROADMAP") == types.Roadmap
}

pub fn parse_map_type_id_skyview_test() {
  assert types.parse_map_type_id("SKYVIEW") == types.Skyview
}

pub fn parse_map_type_id_hybrid_test() {
  assert types.parse_map_type_id("HYBRID") == types.Hybrid
}

pub fn parse_map_type_id_unknown_defaults_roadmap_test() {
  assert types.parse_map_type_id("UNKNOWN") == types.Roadmap
}

pub fn parse_map_type_id_roundtrip_test() {
  assert types.parse_map_type_id(types.map_type_id_to_string(types.Skyview))
    == types.Skyview
  assert types.parse_map_type_id(types.map_type_id_to_string(types.Hybrid))
    == types.Hybrid
  assert types.parse_map_type_id(types.map_type_id_to_string(types.Roadmap))
    == types.Roadmap
}
