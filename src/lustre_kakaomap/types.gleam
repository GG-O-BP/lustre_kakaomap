//// Enumeration types for KakaoMap API constants.
////
//// All JavaScript string constants are represented as Gleam custom types
//// for exhaustive pattern matching and compile-time safety.

/// Base map types for the main tile layer.
pub type MapTypeId {
  Roadmap
  Skyview
  Hybrid
}

/// Overlay tile types that can be layered on top of the base map.
pub type OverlayMapTypeId {
  RoadviewOverlay
  Overlay
  Traffic
  Terrain
  Bicycle
  BicycleHybrid
  UseDistrict
}

/// Positions for map controls (zoom, map type switcher).
pub type ControlPosition {
  Top
  TopLeft
  TopRight
  Left
  Right
  BottomLeft
  Bottom
  BottomRight
}

/// Built-in map control types.
pub type ControlType {
  MapTypeControl
  ZoomControl
}

/// Copyright text positions.
pub type CopyrightPosition {
  CopyrightBottomLeft
  CopyrightBottomRight
}

/// Line styles for shapes (polyline, polygon, circle, etc.).
pub type StrokeStyle {
  Solid
  Shortdash
  Shortdot
  Shortdashdot
  Shortdashdotdot
  Dot
  Dash
  Dashdot
  Longdash
  Longdashdot
  Longdashdotdot
}

// --- Internal conversion functions ---
// Used by FFI layer to convert Gleam types to JS string representations.

/// Converts a MapTypeId to its KakaoMap JS string.
pub fn map_type_id_to_string(id: MapTypeId) -> String {
  case id {
    Roadmap -> "ROADMAP"
    Skyview -> "SKYVIEW"
    Hybrid -> "HYBRID"
  }
}

/// Parses a KakaoMap JS string into a MapTypeId.
/// Returns Roadmap for unknown strings.
pub fn parse_map_type_id(str: String) -> MapTypeId {
  case str {
    "SKYVIEW" -> Skyview
    "HYBRID" -> Hybrid
    _ -> Roadmap
  }
}

/// Converts an OverlayMapTypeId to its KakaoMap JS string.
pub fn overlay_map_type_id_to_string(id: OverlayMapTypeId) -> String {
  case id {
    RoadviewOverlay -> "ROADVIEW"
    Overlay -> "OVERLAY"
    Traffic -> "TRAFFIC"
    Terrain -> "TERRAIN"
    Bicycle -> "BICYCLE"
    BicycleHybrid -> "BICYCLE_HYBRID"
    UseDistrict -> "USE_DISTRICT"
  }
}

/// Converts a ControlPosition to its KakaoMap JS string.
pub fn control_position_to_string(position: ControlPosition) -> String {
  case position {
    Top -> "TOP"
    TopLeft -> "TOPLEFT"
    TopRight -> "TOPRIGHT"
    Left -> "LEFT"
    Right -> "RIGHT"
    BottomLeft -> "BOTTOMLEFT"
    Bottom -> "BOTTOM"
    BottomRight -> "BOTTOMRIGHT"
  }
}

/// Converts a ControlType to its KakaoMap JS string.
pub fn control_type_to_string(control: ControlType) -> String {
  case control {
    MapTypeControl -> "MapTypeControl"
    ZoomControl -> "ZoomControl"
  }
}

/// Converts a CopyrightPosition to its KakaoMap JS string.
pub fn copyright_position_to_string(position: CopyrightPosition) -> String {
  case position {
    CopyrightBottomLeft -> "BOTTOMLEFT"
    CopyrightBottomRight -> "BOTTOMRIGHT"
  }
}

/// Converts a StrokeStyle to its KakaoMap JS string.
pub fn stroke_style_to_string(style: StrokeStyle) -> String {
  case style {
    Solid -> "solid"
    Shortdash -> "shortdash"
    Shortdot -> "shortdot"
    Shortdashdot -> "shortdashdot"
    Shortdashdotdot -> "shortdashdotdot"
    Dot -> "dot"
    Dash -> "dash"
    Dashdot -> "dashdot"
    Longdash -> "longdash"
    Longdashdot -> "longdashdot"
    Longdashdotdot -> "longdashdotdot"
  }
}
