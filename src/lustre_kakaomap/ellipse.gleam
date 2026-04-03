//// Ellipse shape for KakaoMap.
//// Supports pipeline-friendly API:
////
//// ```gleam
//// ellipse.from(coords.seoul(), rx: 500.0, ry: 300.0)
//// |> ellipse.color("#0000FF")
//// |> ellipse.fill(color: "#8888FF", opacity: 0.3)
//// |> ellipse.draw(id: "map", shape_id: "zone")
//// ```

import lustre/effect.{type Effect}
import lustre_kakaomap/coords.{type LatLng}
import lustre_kakaomap/internal/options
import lustre_kakaomap/types.{type StrokeStyle}

pub opaque type EllipseOption {
  Center(lat: Float, lng: Float)
  RadiusX(rx: Float)
  RadiusY(ry: Float)
  StrokeWeight(weight: Int)
  StrokeColor(color: String)
  StrokeOpacity(opacity: Float)
  StrokeStyleOpt(style: String)
  FillColor(color: String)
  FillOpacity(opacity: Float)
  ZIndex(z_index: Int)
}

/// Sets the ellipse center position. Required.
pub fn center(pos: LatLng) -> EllipseOption {
  Center(lat: coords.lat(pos), lng: coords.lng(pos))
}

/// Sets the x-axis radius in meters. Required.
pub fn rx(meters: Float) -> EllipseOption {
  RadiusX(rx: meters)
}

/// Sets the y-axis radius in meters. Required.
pub fn ry(meters: Float) -> EllipseOption {
  RadiusY(ry: meters)
}

/// Sets stroke width in pixels.
pub fn stroke_weight(weight: Int) -> EllipseOption {
  StrokeWeight(weight:)
}

/// Sets stroke color as "#xxxxxx" hex string.
pub fn stroke_color(color: String) -> EllipseOption {
  StrokeColor(color:)
}

/// Sets stroke opacity (0.0 to 1.0).
pub fn stroke_opacity(opacity: Float) -> EllipseOption {
  StrokeOpacity(opacity:)
}

/// Sets stroke style.
pub fn stroke_style(style: StrokeStyle) -> EllipseOption {
  StrokeStyleOpt(style: types.stroke_style_to_string(style))
}

/// Sets fill color as "#xxxxxx" hex string.
pub fn fill_color(color: String) -> EllipseOption {
  FillColor(color:)
}

/// Sets fill opacity (0.0 to 1.0).
pub fn fill_opacity(opacity: Float) -> EllipseOption {
  FillOpacity(opacity:)
}

/// Sets the z-index.
pub fn z_index(index: Int) -> EllipseOption {
  ZIndex(z_index: index)
}

// --- Pipeline Builder ---

/// Creates an option list from center and radii. Pipeline entry point.
///
/// ```gleam
/// ellipse.from(coords.seoul(), rx: 500.0, ry: 300.0)
/// |> ellipse.color("#0000FF")
/// |> ellipse.fill(color: "#8888FF", opacity: 0.3)
/// |> ellipse.draw(id: "map", shape_id: "zone")
/// ```
pub fn from(
  center_pos: LatLng,
  rx rx_meters: Float,
  ry ry_meters: Float,
) -> List(EllipseOption) {
  [center(center_pos), rx(rx_meters), ry(ry_meters)]
}

/// Adds stroke color (pipeline-friendly).
pub fn color(options: List(EllipseOption), color: String) -> List(EllipseOption) {
  [stroke_color(color), ..options]
}

/// Adds fill color and opacity (pipeline-friendly).
pub fn fill(
  options: List(EllipseOption),
  color color: String,
  opacity opacity: Float,
) -> List(EllipseOption) {
  [fill_color(color), fill_opacity(opacity), ..options]
}

// --- Effects ---

/// Draws an ellipse on the map.
pub fn draw(
  options options: List(EllipseOption),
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
  let r_x =
    options.find_float_default(
      options,
      fn(o) {
        case o {
          RadiusX(v) -> Ok(v)
          _ -> Error(Nil)
        }
      },
      0.0,
    )
  let r_y =
    options.find_float_default(
      options,
      fn(o) {
        case o {
          RadiusY(v) -> Ok(v)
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
  do_add_ellipse(id, shape_id, lat, lng, r_x, r_y, sw, sc, so, ss, fc, fo, zi)
}

/// Removes an ellipse from the map.
pub fn remove(id id: String, shape_id shape_id: String) -> Effect(msg) {
  use _dispatch <- effect.from
  do_remove_shape(id, shape_id)
}

/// Removes all shapes from the map.
pub fn clear(id id: String) -> Effect(msg) {
  use _dispatch <- effect.from
  do_clear_shapes(id)
}

/// Updates the ellipse center position.
pub fn set_position(
  id id: String,
  shape_id shape_id: String,
  pos pos: LatLng,
) -> Effect(msg) {
  use _dispatch <- effect.from
  do_set_ellipse_position(id, shape_id, coords.lat(pos), coords.lng(pos))
}

/// Updates the ellipse radii.
pub fn set_radius(
  id id: String,
  shape_id shape_id: String,
  rx_meters rx: Float,
  ry_meters ry: Float,
) -> Effect(msg) {
  use _dispatch <- effect.from
  do_set_ellipse_radius(id, shape_id, rx, ry)
}

@external(javascript, "../lustre_kakaomap_ffi.mjs", "do_add_ellipse")
fn do_add_ellipse(
  id: String,
  shape_id: String,
  lat: Float,
  lng: Float,
  rx: Float,
  ry: Float,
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

@external(javascript, "../lustre_kakaomap_ffi.mjs", "do_set_ellipse_position")
fn do_set_ellipse_position(
  id: String,
  shape_id: String,
  lat: Float,
  lng: Float,
) -> Nil

@external(javascript, "../lustre_kakaomap_ffi.mjs", "do_set_ellipse_radius")
fn do_set_ellipse_radius(
  id: String,
  shape_id: String,
  rx: Float,
  ry: Float,
) -> Nil
