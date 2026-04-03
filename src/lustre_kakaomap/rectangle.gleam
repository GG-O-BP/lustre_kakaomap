//// Rectangle shape for KakaoMap.
//// Supports pipeline-friendly API:
////
//// ```gleam
//// let bounds = coords.lat_lng_bounds(sw: coords.seoul(), ne: coords.busan())
//// rectangle.from(bounds)
//// |> rectangle.color("#00FF00")
//// |> rectangle.fill(color: "#88FF88", opacity: 0.3)
//// |> rectangle.draw(id: "map", shape_id: "region")
//// ```

import lustre/effect.{type Effect}
import lustre_kakaomap/coords.{type LatLngBounds}
import lustre_kakaomap/internal/options
import lustre_kakaomap/types.{type StrokeStyle}

pub opaque type RectangleOption {
  Bounds(sw_lat: Float, sw_lng: Float, ne_lat: Float, ne_lng: Float)
  StrokeWeight(weight: Int)
  StrokeColor(color: String)
  StrokeOpacity(opacity: Float)
  StrokeStyleOpt(style: String)
  FillColor(color: String)
  FillOpacity(opacity: Float)
  ZIndex(z_index: Int)
}

/// Sets the rectangle bounds. Required.
pub fn bounds(b: LatLngBounds) -> RectangleOption {
  let sw = coords.south_west(b)
  let ne = coords.north_east(b)
  Bounds(
    sw_lat: coords.lat(sw),
    sw_lng: coords.lng(sw),
    ne_lat: coords.lat(ne),
    ne_lng: coords.lng(ne),
  )
}

/// Sets stroke width in pixels.
pub fn stroke_weight(weight: Int) -> RectangleOption {
  StrokeWeight(weight:)
}

/// Sets stroke color as "#xxxxxx" hex string.
pub fn stroke_color(color: String) -> RectangleOption {
  StrokeColor(color:)
}

/// Sets stroke opacity (0.0 to 1.0).
pub fn stroke_opacity(opacity: Float) -> RectangleOption {
  StrokeOpacity(opacity:)
}

/// Sets stroke style.
pub fn stroke_style(style: StrokeStyle) -> RectangleOption {
  StrokeStyleOpt(style: types.stroke_style_to_string(style))
}

/// Sets fill color as "#xxxxxx" hex string.
pub fn fill_color(color: String) -> RectangleOption {
  FillColor(color:)
}

/// Sets fill opacity (0.0 to 1.0).
pub fn fill_opacity(opacity: Float) -> RectangleOption {
  FillOpacity(opacity:)
}

/// Sets the z-index.
pub fn z_index(index: Int) -> RectangleOption {
  ZIndex(z_index: index)
}

// --- Pipeline Builder ---

/// Creates an option list from bounds. Pipeline entry point.
///
/// ```gleam
/// let bounds = coords.lat_lng_bounds(sw: coords.seoul(), ne: coords.busan())
/// rectangle.from(bounds)
/// |> rectangle.color("#00FF00")
/// |> rectangle.fill(color: "#88FF88", opacity: 0.3)
/// |> rectangle.draw(id: "map", shape_id: "region")
/// ```
pub fn from(b: LatLngBounds) -> List(RectangleOption) {
  [bounds(b)]
}

/// Adds stroke color (pipeline-friendly).
pub fn color(
  options: List(RectangleOption),
  color: String,
) -> List(RectangleOption) {
  [stroke_color(color), ..options]
}

/// Adds fill color and opacity (pipeline-friendly).
pub fn fill(
  options: List(RectangleOption),
  color color: String,
  opacity opacity: Float,
) -> List(RectangleOption) {
  [fill_color(color), fill_opacity(opacity), ..options]
}

// --- Effects ---

/// Draws a rectangle on the map.
pub fn draw(
  options options: List(RectangleOption),
  id id: String,
  shape_id shape_id: String,
) -> Effect(msg) {
  let #(sl, slg, nl, nlg) = extract_bounds(options)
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
        StrokeOpacity(v) -> Ok(v)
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
        FillOpacity(v) -> Ok(v)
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
  do_add_rectangle(id, shape_id, sl, slg, nl, nlg, sw, sc, so, ss, fc, fo, zi)
}

/// Removes a rectangle from the map.
pub fn remove(id id: String, shape_id shape_id: String) -> Effect(msg) {
  use _dispatch <- effect.from
  do_remove_shape(id, shape_id)
}

/// Removes all shapes from the map.
pub fn clear(id id: String) -> Effect(msg) {
  use _dispatch <- effect.from
  do_clear_shapes(id)
}

/// Updates the rectangle bounds.
pub fn set_bounds(
  id id: String,
  shape_id shape_id: String,
  b b: LatLngBounds,
) -> Effect(msg) {
  let sw = coords.south_west(b)
  let ne = coords.north_east(b)
  use _dispatch <- effect.from
  do_set_rectangle_bounds(
    id,
    shape_id,
    coords.lat(sw),
    coords.lng(sw),
    coords.lat(ne),
    coords.lng(ne),
  )
}

// --- Internal ---

fn extract_bounds(
  options: List(RectangleOption),
) -> #(Float, Float, Float, Float) {
  case options {
    [] -> #(0.0, 0.0, 0.0, 0.0)
    [Bounds(sl, slg, nl, nlg), ..] -> #(sl, slg, nl, nlg)
    [_, ..rest] -> extract_bounds(rest)
  }
}

// --- FFI ---

@external(javascript, "../lustre_kakaomap_ffi.mjs", "do_add_rectangle")
fn do_add_rectangle(
  id: String,
  shape_id: String,
  sw_lat: Float,
  sw_lng: Float,
  ne_lat: Float,
  ne_lng: Float,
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

@external(javascript, "../lustre_kakaomap_ffi.mjs", "do_set_rectangle_bounds")
fn do_set_rectangle_bounds(
  id: String,
  shape_id: String,
  sw_lat: Float,
  sw_lng: Float,
  ne_lat: Float,
  ne_lng: Float,
) -> Nil
