//// Polyline shape for KakaoMap.
//// Supports pipeline-friendly API: `polyline.from(path) |> polyline.color("#F00") |> polyline.draw(id:, shape_id:)`

import gleam/list
import lustre/effect.{type Effect}
import lustre_kakaomap/coords.{type LatLng}
import lustre_kakaomap/internal/options
import lustre_kakaomap/types.{type StrokeStyle}

/// Options for creating a polyline.
pub opaque type PolylineOption {
  Path(coords: List(#(Float, Float)))
  StrokeWeight(weight: Int)
  StrokeColor(color: String)
  StrokeOpacity(opacity: Float)
  StrokeStyleOpt(style: String)
  EndArrow(flag: Int)
  ZIndex(z_index: Int)
}

/// Sets the polyline path. Required.
pub fn path(coordinates: List(LatLng)) -> PolylineOption {
  Path(
    coords: list.map(coordinates, fn(pos) {
      #(coords.lat(pos), coords.lng(pos))
    }),
  )
}

/// Sets stroke width in pixels (default: 3).
pub fn stroke_weight(weight: Int) -> PolylineOption {
  StrokeWeight(weight:)
}

/// Sets stroke color as "#xxxxxx" hex string.
pub fn stroke_color(color: String) -> PolylineOption {
  StrokeColor(color:)
}

/// Sets stroke opacity (0.0 to 1.0).
pub fn stroke_opacity(opacity: Float) -> PolylineOption {
  StrokeOpacity(opacity:)
}

/// Sets stroke style.
pub fn stroke_style(style: StrokeStyle) -> PolylineOption {
  StrokeStyleOpt(style: types.stroke_style_to_string(style))
}

/// Shows an arrow at the end of the line.
pub fn end_arrow(enabled: Bool) -> PolylineOption {
  EndArrow(flag: options.bool_to_int(enabled))
}

/// Sets the z-index.
pub fn z_index(index: Int) -> PolylineOption {
  ZIndex(z_index: index)
}

// --- Pipeline Builder ---

/// Creates an option list from a path. Pipeline entry point.
///
/// ```gleam
/// polyline.from([coords.seoul(), coords.busan()])
/// |> polyline.color("#FF0000")
/// |> polyline.weight(3)
/// |> polyline.draw(id: "map", shape_id: "route")
/// ```
pub fn from(coordinates: List(LatLng)) -> List(PolylineOption) {
  [path(coordinates)]
}

/// Adds stroke color (pipeline-friendly).
pub fn color(
  options: List(PolylineOption),
  color: String,
) -> List(PolylineOption) {
  [stroke_color(color), ..options]
}

/// Adds stroke weight (pipeline-friendly).
pub fn weight(
  options: List(PolylineOption),
  weight: Int,
) -> List(PolylineOption) {
  [stroke_weight(weight), ..options]
}

/// Adds stroke style (pipeline-friendly).
pub fn style(
  options: List(PolylineOption),
  style: StrokeStyle,
) -> List(PolylineOption) {
  [stroke_style(style), ..options]
}

/// Adds stroke opacity (pipeline-friendly).
pub fn opacity(
  options: List(PolylineOption),
  opacity: Float,
) -> List(PolylineOption) {
  [stroke_opacity(opacity), ..options]
}

/// Adds an end arrow (pipeline-friendly).
pub fn arrow(options: List(PolylineOption)) -> List(PolylineOption) {
  [end_arrow(True), ..options]
}

// --- Effects ---

/// Draws a polyline on the map.
pub fn draw(
  options options: List(PolylineOption),
  id id: String,
  shape_id shape_id: String,
) -> Effect(msg) {
  let flat = extract_path_flat(options)
  let sw =
    options.find_int(options, fn(o) {
      case o {
        StrokeWeight(w) -> Ok(w)
        _ -> Error(Nil)
      }
    })
  let sc =
    options.find_string(options, fn(o) {
      case o {
        StrokeColor(c) -> Ok(c)
        _ -> Error(Nil)
      }
    })
  let so =
    options.find_float(options, fn(o) {
      case o {
        StrokeOpacity(op) -> Ok(op)
        _ -> Error(Nil)
      }
    })
  let ss =
    options.find_string(options, fn(o) {
      case o {
        StrokeStyleOpt(s) -> Ok(s)
        _ -> Error(Nil)
      }
    })
  let ea =
    options.find_int(options, fn(o) {
      case o {
        EndArrow(f) -> Ok(f)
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
  do_add_polyline(id, shape_id, flat, sw, sc, so, ss, ea, zi)
}

/// Removes a polyline from the map.
pub fn remove(id id: String, shape_id shape_id: String) -> Effect(msg) {
  use _dispatch <- effect.from
  do_remove_shape(id, shape_id)
}

/// Removes all shapes from the map.
pub fn clear(id id: String) -> Effect(msg) {
  use _dispatch <- effect.from
  do_clear_shapes(id)
}

/// Updates the polyline path.
pub fn set_path(
  id id: String,
  shape_id shape_id: String,
  coordinates coordinates: List(LatLng),
) -> Effect(msg) {
  let flat = latlng_list_to_flat(coordinates)
  use _dispatch <- effect.from
  do_set_polyline_path(id, shape_id, flat)
}

// --- Internal ---

fn extract_path_flat(options: List(PolylineOption)) -> List(Float) {
  case options {
    [] -> []
    [Path(coords_list), ..] ->
      list.flat_map(coords_list, fn(pair) { [pair.0, pair.1] })
    [_, ..rest] -> extract_path_flat(rest)
  }
}

fn latlng_list_to_flat(coordinates: List(LatLng)) -> List(Float) {
  list.flat_map(coordinates, fn(pos) { [coords.lat(pos), coords.lng(pos)] })
}

// --- FFI ---

@external(javascript, "../lustre_kakaomap_ffi.mjs", "do_add_polyline")
fn do_add_polyline(
  id: String,
  shape_id: String,
  path_flat: List(Float),
  stroke_weight: Int,
  stroke_color: String,
  stroke_opacity: Float,
  stroke_style: String,
  end_arrow: Int,
  z_index: Int,
) -> Nil

@external(javascript, "../lustre_kakaomap_ffi.mjs", "do_remove_shape")
fn do_remove_shape(id: String, shape_id: String) -> Nil

@external(javascript, "../lustre_kakaomap_ffi.mjs", "do_clear_shapes")
fn do_clear_shapes(id: String) -> Nil

@external(javascript, "../lustre_kakaomap_ffi.mjs", "do_set_polyline_path")
fn do_set_polyline_path(
  id: String,
  shape_id: String,
  path_flat: List(Float),
) -> Nil
