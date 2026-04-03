//// Circle shape for KakaoMap.
//// Supports pipeline-friendly API:
////
//// ```gleam
//// circle.from(coords.seoul(), radius: 500.0)
//// |> circle.color("#FF0000")
//// |> circle.fill(color: "#FF8888", opacity: 0.3)
//// |> circle.draw(id: "map", shape_id: "area")
//// ```

import lustre/effect.{type Effect}
import lustre_kakaomap/coords.{type LatLng}
import lustre_kakaomap/internal/options
import lustre_kakaomap/types.{type StrokeStyle}

pub opaque type CircleOption {
  Center(lat: Float, lng: Float)
  Radius(radius: Float)
  StrokeWeight(weight: Int)
  StrokeColor(color: String)
  StrokeOpacity(opacity: Float)
  StrokeStyleOpt(style: String)
  FillColor(color: String)
  FillOpacity(opacity: Float)
  ZIndex(z_index: Int)
}

/// Sets the circle center position. Required.
pub fn center(pos: LatLng) -> CircleOption {
  Center(lat: coords.lat(pos), lng: coords.lng(pos))
}

/// Sets the circle radius in meters. Required.
pub fn radius(meters: Float) -> CircleOption {
  Radius(radius: meters)
}

/// Sets stroke width in pixels.
pub fn stroke_weight(weight: Int) -> CircleOption {
  StrokeWeight(weight:)
}

/// Sets stroke color as "#xxxxxx" hex string.
pub fn stroke_color(color: String) -> CircleOption {
  StrokeColor(color:)
}

/// Sets stroke opacity (0.0 to 1.0).
pub fn stroke_opacity(opacity: Float) -> CircleOption {
  StrokeOpacity(opacity:)
}

/// Sets stroke style.
pub fn stroke_style(style: StrokeStyle) -> CircleOption {
  StrokeStyleOpt(style: types.stroke_style_to_string(style))
}

/// Sets fill color as "#xxxxxx" hex string.
pub fn fill_color(color: String) -> CircleOption {
  FillColor(color:)
}

/// Sets fill opacity (0.0 to 1.0).
pub fn fill_opacity(opacity: Float) -> CircleOption {
  FillOpacity(opacity:)
}

/// Sets the z-index.
pub fn z_index(index: Int) -> CircleOption {
  ZIndex(z_index: index)
}

// --- Pipeline Builder ---

/// Creates an option list from center and radius. Pipeline entry point.
///
/// ```gleam
/// circle.from(coords.seoul(), radius: 500.0)
/// |> circle.color("#FF0000")
/// |> circle.fill(color: "#FF8888", opacity: 0.3)
/// |> circle.draw(id: "map", shape_id: "area")
/// ```
pub fn from(center_pos: LatLng, radius meters: Float) -> List(CircleOption) {
  [center(center_pos), radius(meters)]
}

/// Adds stroke color (pipeline-friendly).
pub fn color(options: List(CircleOption), color: String) -> List(CircleOption) {
  [stroke_color(color), ..options]
}

/// Adds fill color and opacity (pipeline-friendly).
pub fn fill(
  options: List(CircleOption),
  color color: String,
  opacity opacity: Float,
) -> List(CircleOption) {
  [fill_color(color), fill_opacity(opacity), ..options]
}

// --- Effects ---

/// Draws a circle on the map.
pub fn draw(
  options options: List(CircleOption),
  id id: String,
  shape_id shape_id: String,
) -> Effect(msg) {
  let lat =
    options.find_float_default(
      options,
      fn(o) {
        case o {
          Center(l, _) -> Ok(l)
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
          Center(_, l) -> Ok(l)
          _ -> Error(Nil)
        }
      },
      0.0,
    )
  let r =
    options.find_float_default(
      options,
      fn(o) {
        case o {
          Radius(v) -> Ok(v)
          _ -> Error(Nil)
        }
      },
      0.0,
    )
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
  do_add_circle(id, shape_id, lat, lng, r, sw, sc, so, ss, fc, fo, zi)
}

/// Removes a circle from the map.
pub fn remove(id id: String, shape_id shape_id: String) -> Effect(msg) {
  use _dispatch <- effect.from
  do_remove_shape(id, shape_id)
}

/// Removes all shapes from the map.
pub fn clear(id id: String) -> Effect(msg) {
  use _dispatch <- effect.from
  do_clear_shapes(id)
}

/// Updates the circle center position.
pub fn set_position(
  id id: String,
  shape_id shape_id: String,
  pos pos: LatLng,
) -> Effect(msg) {
  use _dispatch <- effect.from
  do_set_circle_position(id, shape_id, coords.lat(pos), coords.lng(pos))
}

/// Updates the circle radius in meters.
pub fn set_radius(
  id id: String,
  shape_id shape_id: String,
  meters meters: Float,
) -> Effect(msg) {
  use _dispatch <- effect.from
  do_set_circle_radius(id, shape_id, meters)
}

@external(javascript, "../lustre_kakaomap_ffi.mjs", "do_add_circle")
fn do_add_circle(
  id: String,
  shape_id: String,
  lat: Float,
  lng: Float,
  radius: Float,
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

@external(javascript, "../lustre_kakaomap_ffi.mjs", "do_set_circle_position")
fn do_set_circle_position(
  id: String,
  shape_id: String,
  lat: Float,
  lng: Float,
) -> Nil

@external(javascript, "../lustre_kakaomap_ffi.mjs", "do_set_circle_radius")
fn do_set_circle_radius(id: String, shape_id: String, radius: Float) -> Nil
