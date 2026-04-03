//// Drawing tools for KakaoMap (DrawingManager).
////
//// Provides drawing mode for creating shapes interactively on the map.
//// Requires `&libraries=drawing` in the SDK script tag.

import lustre/effect.{type Effect}
import lustre_kakaomap/internal/options

/// Drawing overlay types.
pub type OverlayType {
  DrawMarker
  DrawPolyline
  DrawArrow
  DrawRectangle
  DrawCircle
  DrawEllipse
  DrawPolygon
}

/// Options for creating a DrawingManager.
pub opaque type DrawingOption {
  StrokeColor(color: String)
  FillColor(color: String)
  FillOpacity(opacity: Float)
  StrokeWeight(weight: Int)
  Draggable(flag: Int)
  Removable(flag: Int)
  Editable(flag: Int)
}

/// Sets the default stroke color for drawn shapes.
pub fn stroke_color(color: String) -> DrawingOption {
  StrokeColor(color:)
}

/// Sets the default fill color.
pub fn fill_color(color: String) -> DrawingOption {
  FillColor(color:)
}

/// Sets the default fill opacity.
pub fn fill_opacity(opacity: Float) -> DrawingOption {
  FillOpacity(opacity:)
}

/// Sets the default stroke weight.
pub fn stroke_weight(weight: Int) -> DrawingOption {
  StrokeWeight(weight:)
}

/// Makes drawn shapes draggable.
pub fn draggable(enabled: Bool) -> DrawingOption {
  Draggable(flag: options.bool_to_int(enabled))
}

/// Shows remove button on drawn shapes.
pub fn removable(enabled: Bool) -> DrawingOption {
  Removable(flag: options.bool_to_int(enabled))
}

/// Makes drawn shapes editable.
pub fn editable(enabled: Bool) -> DrawingOption {
  Editable(flag: options.bool_to_int(enabled))
}

// --- Lifecycle ---

/// Creates a DrawingManager on the map.
/// Specify which overlay types to enable as a list.
///
/// ```gleam
/// drawing.init(
///   map_id: "mymap",
///   drawing_id: "draw1",
///   modes: [drawing.DrawPolyline, drawing.DrawPolygon, drawing.DrawCircle],
///   options: [drawing.stroke_color("#FF0000"), drawing.removable(True)],
/// )
/// ```
pub fn init(
  map_id map_id: String,
  drawing_id drawing_id: String,
  modes modes: List(OverlayType),
  options opts: List(DrawingOption),
) -> Effect(msg) {
  let mode_str = overlay_types_to_string(modes, "")
  let sc =
    options.find_string(opts, fn(o) {
      case o {
        StrokeColor(c) -> Ok(c)
        _ -> Error(Nil)
      }
    })
  let fc =
    options.find_string(opts, fn(o) {
      case o {
        FillColor(c) -> Ok(c)
        _ -> Error(Nil)
      }
    })
  let fo =
    options.find_float(opts, fn(o) {
      case o {
        FillOpacity(v) -> Ok(v)
        _ -> Error(Nil)
      }
    })
  let sw =
    options.find_int(opts, fn(o) {
      case o {
        StrokeWeight(w) -> Ok(w)
        _ -> Error(Nil)
      }
    })
  let drag =
    options.find_int(opts, fn(o) {
      case o {
        Draggable(f) -> Ok(f)
        _ -> Error(Nil)
      }
    })
  let rem =
    options.find_int(opts, fn(o) {
      case o {
        Removable(f) -> Ok(f)
        _ -> Error(Nil)
      }
    })
  let edit =
    options.find_int(opts, fn(o) {
      case o {
        Editable(f) -> Ok(f)
        _ -> Error(Nil)
      }
    })
  use _dispatch <- effect.from
  do_create_drawing(
    map_id,
    drawing_id,
    mode_str,
    sc,
    fc,
    fo,
    sw,
    drag,
    rem,
    edit,
  )
}

/// Destroys a DrawingManager.
pub fn destroy(
  map_id map_id: String,
  drawing_id drawing_id: String,
) -> Effect(msg) {
  use _dispatch <- effect.from
  do_destroy_drawing(map_id, drawing_id)
}

// --- Controls ---

/// Selects a drawing mode.
pub fn select(
  map_id map_id: String,
  drawing_id drawing_id: String,
  mode mode: OverlayType,
) -> Effect(msg) {
  use _dispatch <- effect.from
  do_drawing_select(map_id, drawing_id, overlay_type_to_string(mode))
}

/// Cancels the current drawing.
pub fn cancel(
  map_id map_id: String,
  drawing_id drawing_id: String,
) -> Effect(msg) {
  use _dispatch <- effect.from
  do_drawing_cancel(map_id, drawing_id)
}

/// Undoes the last drawing action.
pub fn undo(map_id map_id: String, drawing_id drawing_id: String) -> Effect(msg) {
  use _dispatch <- effect.from
  do_drawing_undo(map_id, drawing_id)
}

/// Redoes after undo.
pub fn redo(map_id map_id: String, drawing_id drawing_id: String) -> Effect(msg) {
  use _dispatch <- effect.from
  do_drawing_redo(map_id, drawing_id)
}

// --- Events ---

/// Subscribes to draw end events.
pub fn on_drawend(
  map_id map_id: String,
  drawing_id drawing_id: String,
  handler handler: fn(String) -> msg,
) -> Effect(msg) {
  use dispatch <- effect.from
  do_add_drawing_listener(map_id, drawing_id, "drawend", fn(overlay_type) {
    dispatch(handler(overlay_type))
  })
}

/// Subscribes to state change events (draw/edit/move/delete/undo/redo).
pub fn on_state_changed(
  map_id map_id: String,
  drawing_id drawing_id: String,
  handler handler: fn() -> msg,
) -> Effect(msg) {
  use dispatch <- effect.from
  do_add_drawing_state_listener(map_id, drawing_id, fn() { dispatch(handler()) })
}

// --- State Queries ---

/// Gets the drawing data as a JSON string for all drawn overlays.
pub fn get_data(
  map_id map_id: String,
  drawing_id drawing_id: String,
  handler handler: fn(String) -> msg,
) -> Effect(msg) {
  use dispatch <- effect.from
  do_drawing_get_data(map_id, drawing_id, fn(json) { dispatch(handler(json)) })
}

/// Checks if undo is possible.
pub fn get_undoable(
  map_id map_id: String,
  drawing_id drawing_id: String,
  handler handler: fn(Bool) -> msg,
) -> Effect(msg) {
  use dispatch <- effect.from
  do_drawing_undoable(map_id, drawing_id, fn(v) { dispatch(handler(v)) })
}

/// Checks if redo is possible.
pub fn get_redoable(
  map_id map_id: String,
  drawing_id drawing_id: String,
  handler handler: fn(Bool) -> msg,
) -> Effect(msg) {
  use dispatch <- effect.from
  do_drawing_redoable(map_id, drawing_id, fn(v) { dispatch(handler(v)) })
}

// --- Internal ---

fn overlay_type_to_string(t: OverlayType) -> String {
  case t {
    DrawMarker -> "marker"
    DrawPolyline -> "polyline"
    DrawArrow -> "arrow"
    DrawRectangle -> "rectangle"
    DrawCircle -> "circle"
    DrawEllipse -> "ellipse"
    DrawPolygon -> "polygon"
  }
}

fn overlay_types_to_string(types: List(OverlayType), acc: String) -> String {
  case types {
    [] -> acc
    [first, ..rest] -> {
      let sep = case acc {
        "" -> ""
        _ -> ","
      }
      overlay_types_to_string(rest, acc <> sep <> overlay_type_to_string(first))
    }
  }
}

// --- FFI ---

@external(javascript, "../lustre_kakaomap_ffi.mjs", "do_create_drawing")
fn do_create_drawing(
  map_id: String,
  drawing_id: String,
  modes: String,
  stroke_color: String,
  fill_color: String,
  fill_opacity: Float,
  stroke_weight: Int,
  draggable: Int,
  removable: Int,
  editable: Int,
) -> Nil

@external(javascript, "../lustre_kakaomap_ffi.mjs", "do_destroy_drawing")
fn do_destroy_drawing(map_id: String, drawing_id: String) -> Nil

@external(javascript, "../lustre_kakaomap_ffi.mjs", "do_drawing_select")
fn do_drawing_select(map_id: String, drawing_id: String, mode: String) -> Nil

@external(javascript, "../lustre_kakaomap_ffi.mjs", "do_drawing_cancel")
fn do_drawing_cancel(map_id: String, drawing_id: String) -> Nil

@external(javascript, "../lustre_kakaomap_ffi.mjs", "do_drawing_undo")
fn do_drawing_undo(map_id: String, drawing_id: String) -> Nil

@external(javascript, "../lustre_kakaomap_ffi.mjs", "do_drawing_redo")
fn do_drawing_redo(map_id: String, drawing_id: String) -> Nil

@external(javascript, "../lustre_kakaomap_ffi.mjs", "do_add_drawing_listener")
fn do_add_drawing_listener(
  map_id: String,
  drawing_id: String,
  event: String,
  callback: fn(String) -> Nil,
) -> Nil

@external(javascript, "../lustre_kakaomap_ffi.mjs", "do_add_drawing_state_listener")
fn do_add_drawing_state_listener(
  map_id: String,
  drawing_id: String,
  callback: fn() -> Nil,
) -> Nil

@external(javascript, "../lustre_kakaomap_ffi.mjs", "do_drawing_get_data")
fn do_drawing_get_data(
  map_id: String,
  drawing_id: String,
  callback: fn(String) -> Nil,
) -> Nil

@external(javascript, "../lustre_kakaomap_ffi.mjs", "do_drawing_undoable")
fn do_drawing_undoable(
  map_id: String,
  drawing_id: String,
  callback: fn(Bool) -> Nil,
) -> Nil

@external(javascript, "../lustre_kakaomap_ffi.mjs", "do_drawing_redoable")
fn do_drawing_redoable(
  map_id: String,
  drawing_id: String,
  callback: fn(Bool) -> Nil,
) -> Nil
