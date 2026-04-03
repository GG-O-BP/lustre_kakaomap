//// CustomOverlay for KakaoMap — flexible HTML-based overlay.

import gleam/float
import gleam/list
import lustre/effect.{type Effect}
import lustre/element.{type Element}
import lustre_kakaomap/coords.{type LatLng}
import lustre_kakaomap/internal/options

/// Options for creating a custom overlay.
pub opaque type CustomOverlayOption {
  Content(content: String)
  OverlayPosition(lat: Float, lng: Float)
  IsClickable(flag: Int)
  XAnchor(value: Float)
  YAnchor(value: Float)
  ZIndex(z_index: Int)
}

/// Sets the HTML content. Required.
pub fn content(html: String) -> CustomOverlayOption {
  Content(content: html)
}

/// Sets content from a Lustre Element (type-safe alternative to content/1).
///
/// ```gleam
/// custom_overlay.content_element(
///   html.div([attribute.style("padding", "8px")], [
///     element.text("Hello!"),
///   ])
/// )
/// ```
pub fn content_element(el: Element(msg)) -> CustomOverlayOption {
  Content(content: element.to_string(el))
}

/// Sets the position. Required.
pub fn position(pos: LatLng) -> CustomOverlayOption {
  OverlayPosition(lat: coords.lat(pos), lng: coords.lng(pos))
}

/// Sets whether clicks prevent map events.
pub fn clickable(enabled: Bool) -> CustomOverlayOption {
  IsClickable(flag: options.bool_to_int(enabled))
}

/// Sets the x-axis anchor (0.0 to 1.0, default 0.5).
pub fn x_anchor(value: Float) -> CustomOverlayOption {
  XAnchor(value:)
}

/// Sets the y-axis anchor (0.0 to 1.0, default 0.5).
pub fn y_anchor(value: Float) -> CustomOverlayOption {
  YAnchor(value:)
}

/// Sets the z-index.
pub fn z_index(index: Int) -> CustomOverlayOption {
  ZIndex(z_index: index)
}

// --- Effects ---

/// Adds a custom overlay to the map.
pub fn add(
  id id: String,
  overlay_id overlay_id: String,
  options options: List(CustomOverlayOption),
) -> Effect(msg) {
  let c =
    options.find_string(options, fn(o) {
      case o {
        Content(s) -> Ok(s)
        _ -> Error(Nil)
      }
    })
  let lat =
    options.find_float_default(
      options,
      fn(o) {
        case o {
          OverlayPosition(l, _) -> Ok(l)
          _ -> Error(Nil)
        }
      },
      0.0,
    )
  let lng =
    options.find_float_default(
      options,
      fn(o) {
        case o {
          OverlayPosition(_, l) -> Ok(l)
          _ -> Error(Nil)
        }
      },
      0.0,
    )
  let cl =
    options.find_int(options, fn(o) {
      case o {
        IsClickable(f) -> Ok(f)
        _ -> Error(Nil)
      }
    })
  let xa =
    options.find_float(options, fn(o) {
      case o {
        XAnchor(v) -> Ok(v)
        _ -> Error(Nil)
      }
    })
  let ya =
    options.find_float(options, fn(o) {
      case o {
        YAnchor(v) -> Ok(v)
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
  do_add_custom_overlay(id, overlay_id, c, lat, lng, cl, xa, ya, zi)
}

/// Removes a custom overlay.
pub fn remove(id id: String, overlay_id overlay_id: String) -> Effect(msg) {
  use _dispatch <- effect.from
  do_remove_custom_overlay(id, overlay_id)
}

/// Updates the content.
pub fn set_content(
  id id: String,
  overlay_id overlay_id: String,
  html html: String,
) -> Effect(msg) {
  use _dispatch <- effect.from
  do_set_custom_overlay_content(id, overlay_id, html)
}

/// Updates the position.
pub fn set_position(
  id id: String,
  overlay_id overlay_id: String,
  pos pos: LatLng,
) -> Effect(msg) {
  use _dispatch <- effect.from
  do_set_custom_overlay_position(
    id,
    overlay_id,
    coords.lat(pos),
    coords.lng(pos),
  )
}

/// Sets visibility.
pub fn set_visible(
  id id: String,
  overlay_id overlay_id: String,
  visible visible: Bool,
) -> Effect(msg) {
  use _dispatch <- effect.from
  do_set_custom_overlay_visible(id, overlay_id, visible)
}

// --- Sync ---

/// Synchronizes custom overlays on the map with a desired list.
/// Adds new, removes missing, and updates changed content/positions.
///
/// ```gleam
/// custom_overlay.sync(id: "map", overlays: [
///   #("label1", "<div>Seoul</div>", coords.seoul()),
///   #("label2", "<div>Busan</div>", coords.busan()),
/// ])
/// ```
pub fn sync(
  id id: String,
  overlays overlays: List(#(String, String, LatLng)),
) -> Effect(msg) {
  let flat =
    list.flat_map(overlays, fn(o) {
      let #(oid, html, pos) = o
      [
        oid,
        html,
        float.to_string(coords.lat(pos)),
        float.to_string(coords.lng(pos)),
      ]
    })
  use _dispatch <- effect.from
  do_sync_custom_overlays(id, flat)
}

// --- FFI ---

@external(javascript, "../lustre_kakaomap_ffi.mjs", "do_sync_custom_overlays")
fn do_sync_custom_overlays(id: String, flat_data: List(String)) -> Nil

@external(javascript, "../lustre_kakaomap_ffi.mjs", "do_add_custom_overlay")
fn do_add_custom_overlay(
  id: String,
  overlay_id: String,
  content: String,
  lat: Float,
  lng: Float,
  clickable: Int,
  x_anchor: Float,
  y_anchor: Float,
  z_index: Int,
) -> Nil

@external(javascript, "../lustre_kakaomap_ffi.mjs", "do_remove_custom_overlay")
fn do_remove_custom_overlay(id: String, overlay_id: String) -> Nil

@external(javascript, "../lustre_kakaomap_ffi.mjs", "do_set_custom_overlay_content")
fn do_set_custom_overlay_content(
  id: String,
  overlay_id: String,
  content: String,
) -> Nil

@external(javascript, "../lustre_kakaomap_ffi.mjs", "do_set_custom_overlay_position")
fn do_set_custom_overlay_position(
  id: String,
  overlay_id: String,
  lat: Float,
  lng: Float,
) -> Nil

@external(javascript, "../lustre_kakaomap_ffi.mjs", "do_set_custom_overlay_visible")
fn do_set_custom_overlay_visible(
  id: String,
  overlay_id: String,
  visible: Bool,
) -> Nil
