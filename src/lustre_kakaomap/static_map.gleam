//// Static map (non-interactive image) for KakaoMap.
////
//// Displays a static map image. Useful for thumbnails or previews.
//// Does not support overlays or events like the interactive Map.

import lustre/attribute.{type Attribute}
import lustre/effect.{type Effect}
import lustre/element.{type Element}
import lustre_kakaomap/coords.{type LatLng}
import lustre_kakaomap/internal/options
import lustre_kakaomap/types.{type MapTypeId}

/// Options for creating a static map.
pub opaque type StaticMapOption {
  Center(lat: Float, lng: Float)
  Level(level: Int)
  MapType(map_type: String)
  ShowMarker(flag: Int)
  MarkerText(text: String)
}

/// Sets the center coordinate. Required.
pub fn center(pos: LatLng) -> StaticMapOption {
  Center(lat: coords.lat(pos), lng: coords.lng(pos))
}

/// Sets the zoom level (default: 3).
pub fn level(lvl: Int) -> StaticMapOption {
  Level(level: lvl)
}

/// Sets the map type.
pub fn map_type(id: MapTypeId) -> StaticMapOption {
  MapType(map_type: types.map_type_id_to_string(id))
}

/// Shows a marker at the center position.
pub fn show_marker(enabled: Bool) -> StaticMapOption {
  ShowMarker(flag: options.bool_to_int(enabled))
}

/// Sets the marker tooltip text (only visible if show_marker is True).
pub fn marker_text(text: String) -> StaticMapOption {
  MarkerText(text:)
}

// --- View ---

/// Renders the static map container div.
pub fn static_map_view(
  id id: String,
  attributes attributes: List(Attribute(msg)),
) -> Element(msg) {
  element.element("div", [attribute.id(id), ..attributes], [])
}

// --- Effects ---

/// Initializes a StaticMap on the container element.
pub fn init(id id: String, options opts: List(StaticMapOption)) -> Effect(msg) {
  let lat =
    options.find_float_default(
      opts,
      fn(o) {
        case o {
          Center(l, _) -> Ok(l)
          _ -> Error(Nil)
        }
      },
      33.450701,
    )
  let lng =
    options.find_float_default(
      opts,
      fn(o) {
        case o {
          Center(_, l) -> Ok(l)
          _ -> Error(Nil)
        }
      },
      126.570667,
    )
  let lvl =
    options.find_int(opts, fn(o) {
      case o {
        Level(n) -> Ok(n)
        _ -> Error(Nil)
      }
    })
  let mt =
    options.find_string(opts, fn(o) {
      case o {
        MapType(s) -> Ok(s)
        _ -> Error(Nil)
      }
    })
  let marker =
    options.find_int(opts, fn(o) {
      case o {
        ShowMarker(f) -> Ok(f)
        _ -> Error(Nil)
      }
    })
  let mtext =
    options.find_string(opts, fn(o) {
      case o {
        MarkerText(s) -> Ok(s)
        _ -> Error(Nil)
      }
    })
  use _dispatch <- effect.from
  do_create_static_map(id, lat, lng, lvl, mt, marker, mtext)
}

/// Sets the center of a static map.
pub fn set_center(id id: String, position pos: LatLng) -> Effect(msg) {
  use _dispatch <- effect.from
  do_set_static_map_center(id, coords.lat(pos), coords.lng(pos))
}

/// Sets the zoom level of a static map.
pub fn set_level(id id: String, level lvl: Int) -> Effect(msg) {
  use _dispatch <- effect.from
  do_set_static_map_level(id, lvl)
}

// --- FFI ---

@external(javascript, "../lustre_kakaomap_ffi.mjs", "do_create_static_map")
fn do_create_static_map(
  id: String,
  lat: Float,
  lng: Float,
  level: Int,
  map_type: String,
  show_marker: Int,
  marker_text: String,
) -> Nil

@external(javascript, "../lustre_kakaomap_ffi.mjs", "do_set_static_map_center")
fn do_set_static_map_center(id: String, lat: Float, lng: Float) -> Nil

@external(javascript, "../lustre_kakaomap_ffi.mjs", "do_set_static_map_level")
fn do_set_static_map_level(id: String, level: Int) -> Nil
