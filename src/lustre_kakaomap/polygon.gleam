//// Polygon shape for KakaoMap.

import gleam/list
import lustre/effect.{type Effect}
import lustre_kakaomap/coords.{type LatLng}
import lustre_kakaomap/internal/options
import lustre_kakaomap/types.{type StrokeStyle}

/// Options for creating a polygon.
pub opaque type PolygonOption {
  Path(coords: List(#(Float, Float)))
  StrokeWeight(weight: Int)
  StrokeColor(color: String)
  StrokeOpacity(opacity: Float)
  StrokeStyleOpt(style: String)
  FillColor(color: String)
  FillOpacity(opacity: Float)
  ZIndex(z_index: Int)
}

/// Sets the polygon path coordinates. Required.
pub fn path(coordinates: List(LatLng)) -> PolygonOption {
  Path(
    coords: list.map(coordinates, fn(pos) {
      #(coords.lat(pos), coords.lng(pos))
    }),
  )
}

/// Sets stroke width in pixels.
pub fn stroke_weight(weight: Int) -> PolygonOption {
  StrokeWeight(weight:)
}

/// Sets stroke color as "#xxxxxx" hex string.
pub fn stroke_color(color: String) -> PolygonOption {
  StrokeColor(color:)
}

/// Sets stroke opacity (0.0 to 1.0).
pub fn stroke_opacity(opacity: Float) -> PolygonOption {
  StrokeOpacity(opacity:)
}

/// Sets stroke style.
pub fn stroke_style(style: StrokeStyle) -> PolygonOption {
  StrokeStyleOpt(style: types.stroke_style_to_string(style))
}

/// Sets fill color as "#xxxxxx" hex string.
pub fn fill_color(color: String) -> PolygonOption {
  FillColor(color:)
}

/// Sets fill opacity (0.0 to 1.0).
pub fn fill_opacity(opacity: Float) -> PolygonOption {
  FillOpacity(opacity:)
}

/// Sets the z-index.
pub fn z_index(index: Int) -> PolygonOption {
  ZIndex(z_index: index)
}

// --- Pipeline ---

/// Creates an option list from a path. Pipeline entry point.
pub fn from(coordinates: List(LatLng)) -> List(PolygonOption) {
  [path(coordinates)]
}

/// Adds stroke color (pipeline-friendly).
pub fn color(options: List(PolygonOption), color: String) -> List(PolygonOption) {
  [stroke_color(color), ..options]
}

/// Adds fill color and opacity (pipeline-friendly).
pub fn fill(
  options: List(PolygonOption),
  color color: String,
  opacity opacity: Float,
) -> List(PolygonOption) {
  [fill_color(color), fill_opacity(opacity), ..options]
}

/// Adds stroke style (pipeline-friendly).
pub fn style(
  options: List(PolygonOption),
  style: StrokeStyle,
) -> List(PolygonOption) {
  [stroke_style(style), ..options]
}

// --- Effects ---

/// Draws a polygon on the map.
pub fn draw(
  options options: List(PolygonOption),
  id id: String,
  shape_id shape_id: String,
) -> Effect(msg) {
  let flat = extract_path(options)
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
  let fc =
    options.find_string(options, fn(o) {
      case o {
        FillColor(c) -> Ok(c)
        _ -> Error(Nil)
      }
    })
  let fo =
    options.find_float(options, fn(o) {
      case o {
        FillOpacity(op) -> Ok(op)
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
  do_add_polygon(id, shape_id, flat, sw, sc, so, ss, fc, fo, zi)
}

/// Removes a polygon from the map.
pub fn remove(id id: String, shape_id shape_id: String) -> Effect(msg) {
  use _dispatch <- effect.from
  do_remove_shape(id, shape_id)
}

/// Removes all shapes from the map.
pub fn clear(id id: String) -> Effect(msg) {
  use _dispatch <- effect.from
  do_clear_shapes(id)
}

/// Updates the polygon path.
pub fn set_path(
  id id: String,
  shape_id shape_id: String,
  coordinates coordinates: List(LatLng),
) -> Effect(msg) {
  let flat =
    list.flat_map(coordinates, fn(pos) { [coords.lat(pos), coords.lng(pos)] })
  use _dispatch <- effect.from
  do_set_polygon_path(id, shape_id, flat)
}

// --- Internal ---

fn extract_path(options: List(PolygonOption)) -> List(Float) {
  case options {
    [] -> []
    [Path(cl), ..] -> list.flat_map(cl, fn(p) { [p.0, p.1] })
    [_, ..rest] -> extract_path(rest)
  }
}

// --- FFI ---

@external(javascript, "../lustre_kakaomap_ffi.mjs", "do_add_polygon")
fn do_add_polygon(
  id: String,
  shape_id: String,
  path_flat: List(Float),
  stroke_weight: Int,
  stroke_color: String,
  stroke_opacity: Float,
  stroke_style: String,
  fill_color: String,
  fill_opacity: Float,
  z_index: Int,
) -> Nil

@external(javascript, "../lustre_kakaomap_ffi.mjs", "do_remove_shape")
fn do_remove_shape(id: String, shape_id: String) -> Nil

@external(javascript, "../lustre_kakaomap_ffi.mjs", "do_clear_shapes")
fn do_clear_shapes(id: String) -> Nil

@external(javascript, "../lustre_kakaomap_ffi.mjs", "do_set_polygon_path")
fn do_set_polygon_path(
  id: String,
  shape_id: String,
  path_flat: List(Float),
) -> Nil
