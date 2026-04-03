//// Composable map presets for common configurations.
////
//// Presets return lists of `MapOption` that can be customized via pipeline.
////
//// ```gleam
//// preset.readonly()
//// |> preset.with_center(coords.jeju())
//// |> preset.with_level(5)
//// |> preset.apply(id: "map")
//// ```

import lustre/effect.{type Effect}
import lustre_kakaomap
import lustre_kakaomap/coords.{type LatLng}
import lustre_kakaomap/types

/// Clean, minimal roadmap centered on Seoul at zoom level 3.
pub fn clean_map() -> List(lustre_kakaomap.MapOption) {
  [lustre_kakaomap.center(coords.seoul()), lustre_kakaomap.level(3)]
}

/// Satellite (skyview) preset.
pub fn satellite() -> List(lustre_kakaomap.MapOption) {
  [
    lustre_kakaomap.center(coords.seoul()),
    lustre_kakaomap.level(3),
    lustre_kakaomap.map_type(types.Skyview),
  ]
}

/// Hybrid (satellite + road labels) preset.
pub fn hybrid() -> List(lustre_kakaomap.MapOption) {
  [
    lustre_kakaomap.center(coords.seoul()),
    lustre_kakaomap.level(3),
    lustre_kakaomap.map_type(types.Hybrid),
  ]
}

/// Read-only map — no drag, scroll, keyboard, or double-click interactions.
/// Ideal for embedded or display-only maps.
pub fn readonly() -> List(lustre_kakaomap.MapOption) {
  [
    lustre_kakaomap.center(coords.seoul()),
    lustre_kakaomap.level(3),
    lustre_kakaomap.draggable(False),
    lustre_kakaomap.scrollwheel(False),
    lustre_kakaomap.keyboard_shortcuts(False),
    lustre_kakaomap.disable_double_click(True),
  ]
}

/// Fully interactive map with all controls enabled.
pub fn full_control() -> List(lustre_kakaomap.MapOption) {
  [
    lustre_kakaomap.center(coords.seoul()),
    lustre_kakaomap.level(3),
    lustre_kakaomap.draggable(True),
    lustre_kakaomap.scrollwheel(True),
    lustre_kakaomap.keyboard_shortcuts(True),
  ]
}

// --- Combinators ---

/// Overrides the center position (pipeline-friendly).
pub fn with_center(
  options: List(lustre_kakaomap.MapOption),
  position: LatLng,
) -> List(lustre_kakaomap.MapOption) {
  [lustre_kakaomap.center(position), ..options]
}

/// Overrides the zoom level (pipeline-friendly).
pub fn with_level(
  options: List(lustre_kakaomap.MapOption),
  level: Int,
) -> List(lustre_kakaomap.MapOption) {
  [lustre_kakaomap.level(level), ..options]
}

/// Applies preset options to initialize a map.
///
/// ```gleam
/// preset.readonly()
/// |> preset.with_center(coords.jeju())
/// |> preset.with_level(5)
/// |> preset.apply(id: "map")
/// ```
pub fn apply(
  options: List(lustre_kakaomap.MapOption),
  id id: String,
) -> Effect(msg) {
  lustre_kakaomap.init(id:, options:)
}
