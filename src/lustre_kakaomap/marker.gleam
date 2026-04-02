//// Marker overlay for KakaoMap.

import gleam/float
import gleam/list
import lustre/effect.{type Effect}
import lustre_kakaomap/coords.{type LatLng, type Point, type Size}
import lustre_kakaomap/internal/options

/// Options for creating a marker.
pub opaque type MarkerOption {
  Position(lat: Float, lng: Float)
  Title(title: String)
  IsDraggable(flag: Int)
  IsClickable(flag: Int)
  ZIndex(z_index: Int)
  Opacity(opacity: Float)
  ImageSrc(src: String, width: Float, height: Float)
  ImageWithOffset(
    src: String,
    width: Float,
    height: Float,
    offset_x: Float,
    offset_y: Float,
  )
}

/// Sets the marker position. Required.
pub fn position(pos: LatLng) -> MarkerOption {
  Position(lat: coords.lat(pos), lng: coords.lng(pos))
}

/// Sets the marker tooltip title.
pub fn title(text: String) -> MarkerOption {
  Title(title: text)
}

/// Sets whether the marker is draggable.
pub fn draggable(enabled: Bool) -> MarkerOption {
  IsDraggable(flag: options.bool_to_int(enabled))
}

/// Sets whether the marker is clickable.
pub fn clickable(enabled: Bool) -> MarkerOption {
  IsClickable(flag: options.bool_to_int(enabled))
}

/// Sets the marker z-index.
pub fn z_index(index: Int) -> MarkerOption {
  ZIndex(z_index: index)
}

/// Sets the marker opacity (0.0 to 1.0).
pub fn opacity(value: Float) -> MarkerOption {
  Opacity(opacity: value)
}

/// Sets a custom marker image.
pub fn image(src src: String, size s: Size) -> MarkerOption {
  ImageSrc(src:, width: coords.size_width(s), height: coords.size_height(s))
}

/// Sets a custom marker image with anchor offset.
pub fn image_with_offset(
  src src: String,
  size s: Size,
  offset o: Point,
) -> MarkerOption {
  ImageWithOffset(
    src:,
    width: coords.size_width(s),
    height: coords.size_height(s),
    offset_x: coords.point_x(o),
    offset_y: coords.point_y(o),
  )
}

// --- Effects ---

/// Adds a marker to the map.
pub fn add(
  id id: String,
  marker_id marker_id: String,
  options options: List(MarkerOption),
) -> Effect(msg) {
  let p_lat =
    options.find_float_default(
      options,
      fn(o) {
        case o {
          Position(lat, _) -> Ok(lat)
          _ -> Error(Nil)
        }
      },
      0.0,
    )
  let p_lng =
    options.find_float_default(
      options,
      fn(o) {
        case o {
          Position(_, lng) -> Ok(lng)
          _ -> Error(Nil)
        }
      },
      0.0,
    )
  let t =
    options.find_string(options, fn(o) {
      case o {
        Title(s) -> Ok(s)
        _ -> Error(Nil)
      }
    })
  let drag =
    options.find_int(options, fn(o) {
      case o {
        IsDraggable(f) -> Ok(f)
        _ -> Error(Nil)
      }
    })
  let click =
    options.find_int(options, fn(o) {
      case o {
        IsClickable(f) -> Ok(f)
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
  let op =
    options.find_float(options, fn(o) {
      case o {
        Opacity(v) -> Ok(v)
        _ -> Error(Nil)
      }
    })
  let #(isrc, iw, ih, ox, oy) = extract_image(options)

  use _dispatch <- effect.from
  do_add_marker(
    id,
    marker_id,
    p_lat,
    p_lng,
    t,
    drag,
    click,
    zi,
    op,
    isrc,
    iw,
    ih,
    ox,
    oy,
  )
}

/// Removes a marker from the map.
pub fn remove(id id: String, marker_id marker_id: String) -> Effect(msg) {
  use _dispatch <- effect.from
  do_remove_marker(id, marker_id)
}

/// Removes all markers from the map.
pub fn clear(id id: String) -> Effect(msg) {
  use _dispatch <- effect.from
  do_clear_markers(id)
}

/// Updates the position of an existing marker.
pub fn set_position(
  id id: String,
  marker_id marker_id: String,
  pos pos: LatLng,
) -> Effect(msg) {
  use _dispatch <- effect.from
  do_set_marker_position(id, marker_id, coords.lat(pos), coords.lng(pos))
}

/// Sets the visibility of a marker.
pub fn set_visible(
  id id: String,
  marker_id marker_id: String,
  visible visible: Bool,
) -> Effect(msg) {
  use _dispatch <- effect.from
  do_set_marker_visible(id, marker_id, visible)
}

/// Sets the title of a marker.
pub fn set_title(
  id id: String,
  marker_id marker_id: String,
  text text: String,
) -> Effect(msg) {
  use _dispatch <- effect.from
  do_set_marker_title(id, marker_id, text)
}

/// Sets the draggable state of a marker.
pub fn set_draggable(
  id id: String,
  marker_id marker_id: String,
  enabled enabled: Bool,
) -> Effect(msg) {
  use _dispatch <- effect.from
  do_set_marker_draggable(id, marker_id, enabled)
}

/// Sets the opacity of a marker.
pub fn set_opacity(
  id id: String,
  marker_id marker_id: String,
  value value: Float,
) -> Effect(msg) {
  use _dispatch <- effect.from
  do_set_marker_opacity(id, marker_id, value)
}

/// Synchronizes markers on the map with a desired list.
/// Adds new markers, removes missing ones, and updates changed positions/titles.
///
/// ```gleam
/// marker.sync(id: "mymap", markers: [
///   #("m1", coords.seoul(), "Seoul"),
///   #("m2", coords.busan(), "Busan"),
/// ])
/// ```
pub fn sync(
  id id: String,
  markers markers: List(#(String, LatLng, String)),
) -> Effect(msg) {
  let flat =
    list.flat_map(markers, fn(m) {
      let #(mid, pos, title) = m
      [
        mid,
        float.to_string(coords.lat(pos)),
        float.to_string(coords.lng(pos)),
        title,
      ]
    })
  use _dispatch <- effect.from
  do_sync_markers(id, flat)
}

// --- Internal helpers ---

fn extract_image(
  options: List(MarkerOption),
) -> #(String, Float, Float, Float, Float) {
  case options {
    [] -> #("", 0.0, 0.0, -1.0, -1.0)
    [ImageSrc(src, w, h), ..] -> #(src, w, h, -1.0, -1.0)
    [ImageWithOffset(src, w, h, ox, oy), ..] -> #(src, w, h, ox, oy)
    [_, ..rest] -> extract_image(rest)
  }
}

// --- FFI Bindings ---

@external(javascript, "../lustre_kakaomap_ffi.mjs", "do_add_marker")
fn do_add_marker(
  id: String,
  marker_id: String,
  lat: Float,
  lng: Float,
  title: String,
  draggable: Int,
  clickable: Int,
  z_index: Int,
  opacity: Float,
  image_src: String,
  image_w: Float,
  image_h: Float,
  offset_x: Float,
  offset_y: Float,
) -> Nil

@external(javascript, "../lustre_kakaomap_ffi.mjs", "do_remove_marker")
fn do_remove_marker(id: String, marker_id: String) -> Nil

@external(javascript, "../lustre_kakaomap_ffi.mjs", "do_clear_markers")
fn do_clear_markers(id: String) -> Nil

@external(javascript, "../lustre_kakaomap_ffi.mjs", "do_set_marker_position")
fn do_set_marker_position(
  id: String,
  marker_id: String,
  lat: Float,
  lng: Float,
) -> Nil

@external(javascript, "../lustre_kakaomap_ffi.mjs", "do_set_marker_visible")
fn do_set_marker_visible(id: String, marker_id: String, visible: Bool) -> Nil

@external(javascript, "../lustre_kakaomap_ffi.mjs", "do_set_marker_title")
fn do_set_marker_title(id: String, marker_id: String, title: String) -> Nil

@external(javascript, "../lustre_kakaomap_ffi.mjs", "do_set_marker_draggable")
fn do_set_marker_draggable(
  id: String,
  marker_id: String,
  draggable: Bool,
) -> Nil

@external(javascript, "../lustre_kakaomap_ffi.mjs", "do_set_marker_opacity")
fn do_set_marker_opacity(id: String, marker_id: String, opacity: Float) -> Nil

@external(javascript, "../lustre_kakaomap_ffi.mjs", "do_sync_markers")
fn do_sync_markers(id: String, flat_data: List(String)) -> Nil
