//// InfoWindow overlay for KakaoMap.

import gleam/float
import gleam/list
import lustre/effect.{type Effect}
import lustre/element.{type Element}
import lustre_kakaomap/coords.{type LatLng}
import lustre_kakaomap/internal/options

/// Options for creating an info window.
pub opaque type InfoWindowOption {
  Content(content: String)
  InfoPosition(lat: Float, lng: Float)
  DisableAutoPan(flag: Int)
  Removable(flag: Int)
  ZIndex(z_index: Int)
}

/// Sets the HTML content. Required.
pub fn content(html: String) -> InfoWindowOption {
  Content(content: html)
}

/// Sets content from a Lustre Element (type-safe alternative to content/1).
///
/// ```gleam
/// info_window.content_element(
///   html.div([], [element.text("Info!")])
/// )
/// ```
pub fn content_element(el: Element(msg)) -> InfoWindowOption {
  Content(content: element.to_string(el))
}

/// Sets the position.
pub fn position(pos: LatLng) -> InfoWindowOption {
  InfoPosition(lat: coords.lat(pos), lng: coords.lng(pos))
}

/// Disables auto-panning when the info window opens.
pub fn disable_auto_pan(disabled: Bool) -> InfoWindowOption {
  DisableAutoPan(flag: options.bool_to_int(disabled))
}

/// Makes the info window user-closable.
pub fn removable(enabled: Bool) -> InfoWindowOption {
  Removable(flag: options.bool_to_int(enabled))
}

/// Sets the z-index.
pub fn z_index(index: Int) -> InfoWindowOption {
  ZIndex(z_index: index)
}

// --- Effects ---

/// Opens an info window on the map.
pub fn open(
  id id: String,
  info_window_id iw_id: String,
  options options: List(InfoWindowOption),
) -> Effect(msg) {
  let c =
    options.find_string(options, fn(o) {
      case o {
        Content(s) -> Ok(s)
        _ -> Error(Nil)
      }
    })
  let lat =
    options.find_float(options, fn(o) {
      case o {
        InfoPosition(l, _) -> Ok(l)
        _ -> Error(Nil)
      }
    })
  let lng =
    options.find_float(options, fn(o) {
      case o {
        InfoPosition(_, l) -> Ok(l)
        _ -> Error(Nil)
      }
    })
  let dap =
    options.find_int(options, fn(o) {
      case o {
        DisableAutoPan(f) -> Ok(f)
        _ -> Error(Nil)
      }
    })
  let rem =
    options.find_int(options, fn(o) {
      case o {
        Removable(f) -> Ok(f)
        _ -> Error(Nil)
      }
    })
  let zi =
    options.find_int(options, fn(o) {
      case o {
        ZIndex(z) -> Ok(z)
        _ -> Error(Nil)
      }
    })
  use _dispatch <- effect.from
  do_open_info_window(id, iw_id, c, lat, lng, dap, rem, zi)
}

/// Opens an info window anchored to a marker.
pub fn open_on_marker(
  id id: String,
  info_window_id iw_id: String,
  marker_id marker_id: String,
  options options: List(InfoWindowOption),
) -> Effect(msg) {
  let c =
    options.find_string(options, fn(o) {
      case o {
        Content(s) -> Ok(s)
        _ -> Error(Nil)
      }
    })
  let dap =
    options.find_int(options, fn(o) {
      case o {
        DisableAutoPan(f) -> Ok(f)
        _ -> Error(Nil)
      }
    })
  let rem =
    options.find_int(options, fn(o) {
      case o {
        Removable(f) -> Ok(f)
        _ -> Error(Nil)
      }
    })
  let zi =
    options.find_int(options, fn(o) {
      case o {
        ZIndex(z) -> Ok(z)
        _ -> Error(Nil)
      }
    })
  use _dispatch <- effect.from
  do_open_info_window_on_marker(id, iw_id, marker_id, c, dap, rem, zi)
}

/// Closes and removes an info window.
pub fn close(id id: String, info_window_id iw_id: String) -> Effect(msg) {
  use _dispatch <- effect.from
  do_close_info_window(id, iw_id)
}

/// Updates the content.
pub fn set_content(
  id id: String,
  info_window_id iw_id: String,
  html html: String,
) -> Effect(msg) {
  use _dispatch <- effect.from
  do_set_info_window_content(id, iw_id, html)
}

/// Updates the position.
pub fn set_position(
  id id: String,
  info_window_id iw_id: String,
  pos pos: LatLng,
) -> Effect(msg) {
  use _dispatch <- effect.from
  do_set_info_window_position(id, iw_id, coords.lat(pos), coords.lng(pos))
}

// --- Sync ---

/// Synchronizes info windows on the map with a desired list.
/// Adds new, removes missing, and updates changed content/positions.
///
/// ```gleam
/// info_window.sync(id: "map", info_windows: [
///   #("iw1", "<div>Seoul</div>", coords.seoul()),
///   #("iw2", "<div>Busan</div>", coords.busan()),
/// ])
/// ```
pub fn sync(
  id id: String,
  info_windows info_windows: List(#(String, String, LatLng)),
) -> Effect(msg) {
  let flat =
    list.flat_map(info_windows, fn(iw) {
      let #(iw_id, html, pos) = iw
      [
        iw_id,
        html,
        float.to_string(coords.lat(pos)),
        float.to_string(coords.lng(pos)),
      ]
    })
  use _dispatch <- effect.from
  do_sync_info_windows(id, flat)
}

// --- FFI ---

@external(javascript, "../lustre_kakaomap_ffi.mjs", "do_sync_info_windows")
fn do_sync_info_windows(id: String, flat_data: List(String)) -> Nil

@external(javascript, "../lustre_kakaomap_ffi.mjs", "do_open_info_window")
fn do_open_info_window(
  id: String,
  iw_id: String,
  content: String,
  lat: Float,
  lng: Float,
  disable_auto_pan: Int,
  removable: Int,
  z_index: Int,
) -> Nil

@external(javascript, "../lustre_kakaomap_ffi.mjs", "do_open_info_window_on_marker")
fn do_open_info_window_on_marker(
  id: String,
  iw_id: String,
  marker_id: String,
  content: String,
  disable_auto_pan: Int,
  removable: Int,
  z_index: Int,
) -> Nil

@external(javascript, "../lustre_kakaomap_ffi.mjs", "do_close_info_window")
fn do_close_info_window(id: String, iw_id: String) -> Nil

@external(javascript, "../lustre_kakaomap_ffi.mjs", "do_set_info_window_content")
fn do_set_info_window_content(id: String, iw_id: String, content: String) -> Nil

@external(javascript, "../lustre_kakaomap_ffi.mjs", "do_set_info_window_position")
fn do_set_info_window_position(
  id: String,
  iw_id: String,
  lat: Float,
  lng: Float,
) -> Nil
