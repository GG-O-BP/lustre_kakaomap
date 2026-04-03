//// KakaoMap wrapper for Lustre applications.
////
//// Provides map initialization, view rendering, and map control effects.
//// Use with `lustre_kakaomap/coords`, `lustre_kakaomap/marker`,
//// `lustre_kakaomap/events`, and other sub-modules.

import gleam/list
import gleam/result
import lustre/attribute.{type Attribute}
import lustre/effect.{type Effect}
import lustre/element.{type Element}
import lustre_kakaomap/coords.{type LatLng, type LatLngBounds}
import lustre_kakaomap/internal/options
import lustre_kakaomap/types.{
  type ControlPosition, type ControlType, type MapTypeId, type OverlayMapTypeId,
}

// --- Map Options ---

/// Options for map initialization.
pub opaque type MapOption {
  Center(lat: Float, lng: Float)
  Level(level: Int)
  MapType(map_type: String)
  Draggable(flag: Int)
  Scrollwheel(flag: Int)
  DisableDoubleClick(flag: Int)
  DisableDoubleClickZoom(flag: Int)
  TileAnimation(flag: Int)
  KeyboardShortcuts(flag: Int)
  MinLevel(level: Int)
  MaxLevel(level: Int)
}

/// Sets the initial center coordinate. Required.
pub fn center(position: LatLng) -> MapOption {
  Center(lat: coords.lat(position), lng: coords.lng(position))
}

/// Sets the initial zoom level (default: 3).
pub fn level(level: Int) -> MapOption {
  Level(level:)
}

/// Sets the initial map type.
pub fn map_type(id: MapTypeId) -> MapOption {
  MapType(map_type: types.map_type_id_to_string(id))
}

/// Enables/disables mouse drag panning.
pub fn draggable(enabled: Bool) -> MapOption {
  Draggable(flag: options.bool_to_int(enabled))
}

/// Enables/disables scroll wheel zoom.
pub fn scrollwheel(enabled: Bool) -> MapOption {
  Scrollwheel(flag: options.bool_to_int(enabled))
}

/// Disables double-click event and zoom.
pub fn disable_double_click(disabled: Bool) -> MapOption {
  DisableDoubleClick(flag: options.bool_to_int(disabled))
}

/// Disables double-click zoom only.
pub fn disable_double_click_zoom(disabled: Bool) -> MapOption {
  DisableDoubleClickZoom(flag: options.bool_to_int(disabled))
}

/// Enables/disables tile loading animation.
pub fn tile_animation(enabled: Bool) -> MapOption {
  TileAnimation(flag: options.bool_to_int(enabled))
}

/// Enables/disables keyboard shortcuts.
pub fn keyboard_shortcuts(enabled: Bool) -> MapOption {
  KeyboardShortcuts(flag: options.bool_to_int(enabled))
}

/// Sets the minimum zoom level (most zoomed in).
pub fn min_level(level: Int) -> MapOption {
  MinLevel(level:)
}

/// Sets the maximum zoom level (most zoomed out).
pub fn max_level(level: Int) -> MapOption {
  MaxLevel(level:)
}

// --- View ---

/// Renders the map container div element.
///
/// ```gleam
/// kakaomap.map(id: "mymap", attributes: [
///   attribute.style([#("width", "100%"), #("height", "400px")]),
/// ])
/// ```
pub fn map(
  id id: String,
  attributes attributes: List(Attribute(msg)),
) -> Element(msg) {
  element.element("div", [attribute.id(id), ..attributes], [])
}

/// Generates a script element to load the KakaoMap SDK.
///
/// ```gleam
/// kakaomap.script(app_key: "YOUR_APP_KEY")
/// ```
pub fn script(app_key app_key: String) -> Element(msg) {
  element.element(
    "script",
    [
      attribute.attribute("type", "text/javascript"),
      attribute.attribute(
        "src",
        "//dapi.kakao.com/v2/maps/sdk.js?appkey=" <> app_key,
      ),
    ],
    [],
  )
}

/// Generates a script element to load the KakaoMap SDK with additional libraries.
///
/// ```gleam
/// kakaomap.script_with_libraries(
///   app_key: "YOUR_KEY",
///   libraries: ["services", "clusterer"],
/// )
/// ```
pub fn script_with_libraries(
  app_key app_key: String,
  libraries libraries: List(String),
) -> Element(msg) {
  let libs = case libraries {
    [] -> ""
    _ -> "&libraries=" <> join_strings(libraries, ",")
  }
  element.element(
    "script",
    [
      attribute.attribute("type", "text/javascript"),
      attribute.attribute(
        "src",
        "//dapi.kakao.com/v2/maps/sdk.js?appkey=" <> app_key <> libs,
      ),
    ],
    [],
  )
}

// --- Initialization ---

/// Initializes the KakaoMap instance on the container with the given id.
///
/// ```gleam
/// kakaomap.init(id: "mymap", options: [
///   kakaomap.center(coords.seoul()),
///   kakaomap.level(3),
///   kakaomap.draggable(True),
/// ])
/// ```
pub fn init(id id: String, options options: List(MapOption)) -> Effect(msg) {
  let center_lat =
    options.find_float_default(
      options,
      fn(o) {
        case o {
          Center(lat, _) -> Ok(lat)
          _ -> Error(Nil)
        }
      },
      33.450701,
    )

  let center_lng =
    options.find_float_default(
      options,
      fn(o) {
        case o {
          Center(_, lng) -> Ok(lng)
          _ -> Error(Nil)
        }
      },
      126.570667,
    )

  let lvl =
    list.find_map(options, fn(o) {
      case o {
        Level(n) -> Ok(n)
        _ -> Error(Nil)
      }
    })
    |> result.unwrap(3)

  let mt =
    options.find_string(options, fn(o) {
      case o {
        MapType(s) -> Ok(s)
        _ -> Error(Nil)
      }
    })

  let drag =
    options.find_int(options, fn(o) {
      case o {
        Draggable(f) -> Ok(f)
        _ -> Error(Nil)
      }
    })
  let scroll =
    options.find_int(options, fn(o) {
      case o {
        Scrollwheel(f) -> Ok(f)
        _ -> Error(Nil)
      }
    })
  let dbl_click =
    options.find_int(options, fn(o) {
      case o {
        DisableDoubleClick(f) -> Ok(f)
        _ -> Error(Nil)
      }
    })
  let dbl_click_zoom =
    options.find_int(options, fn(o) {
      case o {
        DisableDoubleClickZoom(f) -> Ok(f)
        _ -> Error(Nil)
      }
    })
  let tile_anim =
    options.find_int(options, fn(o) {
      case o {
        TileAnimation(f) -> Ok(f)
        _ -> Error(Nil)
      }
    })
  let kbd =
    options.find_int(options, fn(o) {
      case o {
        KeyboardShortcuts(f) -> Ok(f)
        _ -> Error(Nil)
      }
    })
  let min_lvl =
    options.find_int(options, fn(o) {
      case o {
        MinLevel(n) -> Ok(n)
        _ -> Error(Nil)
      }
    })
  let max_lvl =
    options.find_int(options, fn(o) {
      case o {
        MaxLevel(n) -> Ok(n)
        _ -> Error(Nil)
      }
    })

  use _dispatch <- effect.from
  do_create_map(
    id,
    center_lat,
    center_lng,
    lvl,
    mt,
    drag,
    scroll,
    dbl_click,
    dbl_click_zoom,
    tile_anim,
    kbd,
    min_lvl,
    max_lvl,
  )
}

/// Destroys the map instance and cleans up all resources.
pub fn destroy(id id: String) -> Effect(msg) {
  use _dispatch <- effect.from
  do_destroy_map(id)
}

// --- Map Control Effects ---

/// Sets the center coordinate of the map.
pub fn set_center(id id: String, position position: LatLng) -> Effect(msg) {
  use _dispatch <- effect.from
  do_set_center(id, coords.lat(position), coords.lng(position))
}

/// Pans smoothly to the given coordinate.
pub fn pan_to(id id: String, position position: LatLng) -> Effect(msg) {
  use _dispatch <- effect.from
  do_pan_to(id, coords.lat(position), coords.lng(position))
}

/// Pans the map by the given pixel offset.
pub fn pan_by(id id: String, dx dx: Int, dy dy: Int) -> Effect(msg) {
  use _dispatch <- effect.from
  do_pan_by(id, dx, dy)
}

/// Jumps to a center and zoom level.
pub fn jump(
  id id: String,
  position position: LatLng,
  level lvl: Int,
) -> Effect(msg) {
  use _dispatch <- effect.from
  do_jump(id, coords.lat(position), coords.lng(position), lvl)
}

/// Sets the zoom level.
pub fn set_level(id id: String, level lvl: Int) -> Effect(msg) {
  use _dispatch <- effect.from
  do_set_level(id, lvl)
}

/// Adjusts the map to fit the given bounds.
pub fn set_bounds(id id: String, bounds bounds: LatLngBounds) -> Effect(msg) {
  let sw = coords.south_west(bounds)
  let ne = coords.north_east(bounds)
  use _dispatch <- effect.from
  do_set_bounds(
    id,
    coords.lat(sw),
    coords.lng(sw),
    coords.lat(ne),
    coords.lng(ne),
  )
}

/// Sets the map type (Roadmap, Skyview, Hybrid).
pub fn set_map_type(
  id id: String,
  map_type map_type_id: MapTypeId,
) -> Effect(msg) {
  use _dispatch <- effect.from
  do_set_map_type(id, types.map_type_id_to_string(map_type_id))
}

/// Adds an overlay tile layer.
pub fn add_overlay_map_type(
  id id: String,
  overlay overlay: OverlayMapTypeId,
) -> Effect(msg) {
  use _dispatch <- effect.from
  do_add_overlay_map_type(id, types.overlay_map_type_id_to_string(overlay))
}

/// Removes an overlay tile layer.
pub fn remove_overlay_map_type(
  id id: String,
  overlay overlay: OverlayMapTypeId,
) -> Effect(msg) {
  use _dispatch <- effect.from
  do_remove_overlay_map_type(id, types.overlay_map_type_id_to_string(overlay))
}

/// Adds a built-in control to the map.
pub fn add_control(
  id id: String,
  control control: ControlType,
  position position: ControlPosition,
) -> Effect(msg) {
  use _dispatch <- effect.from
  do_add_control(
    id,
    types.control_type_to_string(control),
    types.control_position_to_string(position),
  )
}

/// Sets whether the map is draggable.
pub fn set_draggable(id id: String, enabled enabled: Bool) -> Effect(msg) {
  use _dispatch <- effect.from
  do_set_draggable(id, enabled)
}

/// Sets whether the map is zoomable via scroll wheel.
pub fn set_zoomable(id id: String, enabled enabled: Bool) -> Effect(msg) {
  use _dispatch <- effect.from
  do_set_zoomable(id, enabled)
}

/// Triggers a map relayout (call after container resize).
pub fn relayout(id id: String) -> Effect(msg) {
  use _dispatch <- effect.from
  do_relayout(id)
}

// --- Map Getters ---

/// Gets the current center position of the map.
///
/// ```gleam
/// kakaomap.get_center(id: "map", handler: GotCenter)
/// ```
pub fn get_center(
  id id: String,
  handler handler: fn(LatLng) -> msg,
) -> Effect(msg) {
  use dispatch <- effect.from
  do_get_center(id, fn(lat, lng) {
    dispatch(handler(coords.lat_lng(lat:, lng:)))
  })
}

/// Gets the current zoom level of the map.
pub fn get_level(id id: String, handler handler: fn(Int) -> msg) -> Effect(msg) {
  use dispatch <- effect.from
  do_get_level(id, fn(level) { dispatch(handler(level)) })
}

/// Gets the current visible bounds of the map.
pub fn get_bounds(
  id id: String,
  handler handler: fn(LatLngBounds) -> msg,
) -> Effect(msg) {
  use dispatch <- effect.from
  do_get_bounds(id, fn(sw_lat, sw_lng, ne_lat, ne_lng) {
    dispatch(
      handler(coords.lat_lng_bounds(
        sw: coords.lat_lng(lat: sw_lat, lng: sw_lng),
        ne: coords.lat_lng(lat: ne_lat, lng: ne_lng),
      )),
    )
  })
}

/// Gets the current map type.
pub fn get_map_type(
  id id: String,
  handler handler: fn(MapTypeId) -> msg,
) -> Effect(msg) {
  use dispatch <- effect.from
  do_get_map_type(id, fn(type_str) {
    dispatch(handler(types.parse_map_type_id(type_str)))
  })
}

// --- Internal helpers ---

fn join_strings(items: List(String), separator: String) -> String {
  case items {
    [] -> ""
    [first, ..rest] ->
      list.fold(rest, first, fn(acc, item) { acc <> separator <> item })
  }
}

// --- FFI Bindings ---

@external(javascript, "./lustre_kakaomap_ffi.mjs", "do_create_map")
fn do_create_map(
  id: String,
  center_lat: Float,
  center_lng: Float,
  level: Int,
  map_type_id: String,
  draggable: Int,
  scrollwheel: Int,
  disable_dbl_click: Int,
  disable_dbl_click_zoom: Int,
  tile_animation: Int,
  keyboard_shortcuts: Int,
  min_level: Int,
  max_level: Int,
) -> Nil

@external(javascript, "./lustre_kakaomap_ffi.mjs", "do_destroy_map")
fn do_destroy_map(id: String) -> Nil

@external(javascript, "./lustre_kakaomap_ffi.mjs", "do_set_center")
fn do_set_center(id: String, lat: Float, lng: Float) -> Nil

@external(javascript, "./lustre_kakaomap_ffi.mjs", "do_pan_to")
fn do_pan_to(id: String, lat: Float, lng: Float) -> Nil

@external(javascript, "./lustre_kakaomap_ffi.mjs", "do_pan_by")
fn do_pan_by(id: String, dx: Int, dy: Int) -> Nil

@external(javascript, "./lustre_kakaomap_ffi.mjs", "do_jump")
fn do_jump(id: String, lat: Float, lng: Float, level: Int) -> Nil

@external(javascript, "./lustre_kakaomap_ffi.mjs", "do_set_level")
fn do_set_level(id: String, level: Int) -> Nil

@external(javascript, "./lustre_kakaomap_ffi.mjs", "do_set_bounds")
fn do_set_bounds(
  id: String,
  sw_lat: Float,
  sw_lng: Float,
  ne_lat: Float,
  ne_lng: Float,
) -> Nil

@external(javascript, "./lustre_kakaomap_ffi.mjs", "do_set_map_type")
fn do_set_map_type(id: String, type_str: String) -> Nil

@external(javascript, "./lustre_kakaomap_ffi.mjs", "do_add_overlay_map_type")
fn do_add_overlay_map_type(id: String, type_str: String) -> Nil

@external(javascript, "./lustre_kakaomap_ffi.mjs", "do_remove_overlay_map_type")
fn do_remove_overlay_map_type(id: String, type_str: String) -> Nil

@external(javascript, "./lustre_kakaomap_ffi.mjs", "do_add_control")
fn do_add_control(id: String, control_type: String, position: String) -> Nil

@external(javascript, "./lustre_kakaomap_ffi.mjs", "do_set_draggable")
fn do_set_draggable(id: String, enabled: Bool) -> Nil

@external(javascript, "./lustre_kakaomap_ffi.mjs", "do_set_zoomable")
fn do_set_zoomable(id: String, enabled: Bool) -> Nil

@external(javascript, "./lustre_kakaomap_ffi.mjs", "do_relayout")
fn do_relayout(id: String) -> Nil

@external(javascript, "./lustre_kakaomap_ffi.mjs", "do_get_center")
fn do_get_center(id: String, callback: fn(Float, Float) -> Nil) -> Nil

@external(javascript, "./lustre_kakaomap_ffi.mjs", "do_get_level")
fn do_get_level(id: String, callback: fn(Int) -> Nil) -> Nil

@external(javascript, "./lustre_kakaomap_ffi.mjs", "do_get_bounds")
fn do_get_bounds(
  id: String,
  callback: fn(Float, Float, Float, Float) -> Nil,
) -> Nil

@external(javascript, "./lustre_kakaomap_ffi.mjs", "do_get_map_type")
fn do_get_map_type(id: String, callback: fn(String) -> Nil) -> Nil
