//// Event subscriptions for KakaoMap objects.
////
//// Bridges KakaoMap JavaScript events to Lustre messages via Effects.
//// Each function returns an Effect that registers an event listener.

import lustre/effect.{type Effect}
import lustre_kakaomap/coords.{type LatLng}

// --- Map Mouse Events ---

/// Subscribes to map click events.
pub fn on_click(
  id id: String,
  handler handler: fn(LatLng) -> msg,
) -> Effect(msg) {
  use dispatch <- effect.from
  do_add_map_mouse_listener(id, "click", fn(lat, lng) {
    dispatch(handler(coords.lat_lng(lat:, lng:)))
  })
}

/// Subscribes to map double-click events.
pub fn on_dblclick(
  id id: String,
  handler handler: fn(LatLng) -> msg,
) -> Effect(msg) {
  use dispatch <- effect.from
  do_add_map_mouse_listener(id, "dblclick", fn(lat, lng) {
    dispatch(handler(coords.lat_lng(lat:, lng:)))
  })
}

/// Subscribes to map right-click events.
pub fn on_rightclick(
  id id: String,
  handler handler: fn(LatLng) -> msg,
) -> Effect(msg) {
  use dispatch <- effect.from
  do_add_map_mouse_listener(id, "rightclick", fn(lat, lng) {
    dispatch(handler(coords.lat_lng(lat:, lng:)))
  })
}

/// Subscribes to map mouse move events.
pub fn on_mousemove(
  id id: String,
  handler handler: fn(LatLng) -> msg,
) -> Effect(msg) {
  use dispatch <- effect.from
  do_add_map_mouse_listener(id, "mousemove", fn(lat, lng) {
    dispatch(handler(coords.lat_lng(lat:, lng:)))
  })
}

// --- Map State Events ---

/// Subscribes to center coordinate changes.
pub fn on_center_changed(
  id id: String,
  handler handler: fn() -> msg,
) -> Effect(msg) {
  use dispatch <- effect.from
  do_add_map_listener(id, "center_changed", fn() { dispatch(handler()) })
}

/// Subscribes to zoom level changes.
pub fn on_zoom_changed(
  id id: String,
  handler handler: fn() -> msg,
) -> Effect(msg) {
  use dispatch <- effect.from
  do_add_map_listener(id, "zoom_changed", fn() { dispatch(handler()) })
}

/// Subscribes to zoom start events.
pub fn on_zoom_start(id id: String, handler handler: fn() -> msg) -> Effect(msg) {
  use dispatch <- effect.from
  do_add_map_listener(id, "zoom_start", fn() { dispatch(handler()) })
}

/// Subscribes to bounds change events.
pub fn on_bounds_changed(
  id id: String,
  handler handler: fn() -> msg,
) -> Effect(msg) {
  use dispatch <- effect.from
  do_add_map_listener(id, "bounds_changed", fn() { dispatch(handler()) })
}

/// Subscribes to drag start events.
pub fn on_dragstart(id id: String, handler handler: fn() -> msg) -> Effect(msg) {
  use dispatch <- effect.from
  do_add_map_listener(id, "dragstart", fn() { dispatch(handler()) })
}

/// Subscribes to drag events (fires continuously).
pub fn on_drag(id id: String, handler handler: fn() -> msg) -> Effect(msg) {
  use dispatch <- effect.from
  do_add_map_listener(id, "drag", fn() { dispatch(handler()) })
}

/// Subscribes to drag end events.
pub fn on_dragend(id id: String, handler handler: fn() -> msg) -> Effect(msg) {
  use dispatch <- effect.from
  do_add_map_listener(id, "dragend", fn() { dispatch(handler()) })
}

/// Subscribes to idle events (map stops moving/zooming).
pub fn on_idle(id id: String, handler handler: fn() -> msg) -> Effect(msg) {
  use dispatch <- effect.from
  do_add_map_listener(id, "idle", fn() { dispatch(handler()) })
}

/// Subscribes to tiles loaded events.
pub fn on_tilesloaded(
  id id: String,
  handler handler: fn() -> msg,
) -> Effect(msg) {
  use dispatch <- effect.from
  do_add_map_listener(id, "tilesloaded", fn() { dispatch(handler()) })
}

/// Subscribes to map type change events.
pub fn on_maptypeid_changed(
  id id: String,
  handler handler: fn() -> msg,
) -> Effect(msg) {
  use dispatch <- effect.from
  do_add_map_listener(id, "maptypeid_changed", fn() { dispatch(handler()) })
}

// --- Marker Events ---

/// Subscribes to marker click events.
pub fn on_marker_click(
  id id: String,
  marker_id marker_id: String,
  handler handler: fn() -> msg,
) -> Effect(msg) {
  use dispatch <- effect.from
  do_add_marker_listener(id, marker_id, "click", fn() { dispatch(handler()) })
}

/// Subscribes to marker mouseover events.
pub fn on_marker_mouseover(
  id id: String,
  marker_id marker_id: String,
  handler handler: fn() -> msg,
) -> Effect(msg) {
  use dispatch <- effect.from
  do_add_marker_listener(id, marker_id, "mouseover", fn() {
    dispatch(handler())
  })
}

/// Subscribes to marker mouseout events.
pub fn on_marker_mouseout(
  id id: String,
  marker_id marker_id: String,
  handler handler: fn() -> msg,
) -> Effect(msg) {
  use dispatch <- effect.from
  do_add_marker_listener(id, marker_id, "mouseout", fn() { dispatch(handler()) })
}

/// Subscribes to marker drag end events with final position.
pub fn on_marker_dragend(
  id id: String,
  marker_id marker_id: String,
  handler handler: fn(LatLng) -> msg,
) -> Effect(msg) {
  use dispatch <- effect.from
  do_add_marker_position_listener(id, marker_id, "dragend", fn(lat, lng) {
    dispatch(handler(coords.lat_lng(lat:, lng:)))
  })
}

// --- Shape Events ---

/// Subscribes to shape click events.
pub fn on_shape_click(
  id id: String,
  shape_id shape_id: String,
  handler handler: fn(LatLng) -> msg,
) -> Effect(msg) {
  use dispatch <- effect.from
  do_add_shape_mouse_listener(id, shape_id, "click", fn(lat, lng) {
    dispatch(handler(coords.lat_lng(lat:, lng:)))
  })
}

/// Subscribes to shape mouseover events.
pub fn on_shape_mouseover(
  id id: String,
  shape_id shape_id: String,
  handler handler: fn(LatLng) -> msg,
) -> Effect(msg) {
  use dispatch <- effect.from
  do_add_shape_mouse_listener(id, shape_id, "mouseover", fn(lat, lng) {
    dispatch(handler(coords.lat_lng(lat:, lng:)))
  })
}

/// Subscribes to shape mouseout events.
pub fn on_shape_mouseout(
  id id: String,
  shape_id shape_id: String,
  handler handler: fn(LatLng) -> msg,
) -> Effect(msg) {
  use dispatch <- effect.from
  do_add_shape_mouse_listener(id, shape_id, "mouseout", fn(lat, lng) {
    dispatch(handler(coords.lat_lng(lat:, lng:)))
  })
}

// --- Named Listeners (with unsubscribe support) ---

/// Subscribes to a map mouse event with a named listener ID for later removal.
/// Use with events like "click", "dblclick", "rightclick", "mousemove".
///
/// ```gleam
/// events.listen(id: "map", event: "click", listener_id: "my_click", handler: MapClicked)
/// ```
pub fn listen(
  id id: String,
  event event: String,
  listener_id listener_id: String,
  handler handler: fn(LatLng) -> msg,
) -> Effect(msg) {
  use dispatch <- effect.from
  do_add_named_map_mouse_listener(id, listener_id, event, fn(lat, lng) {
    dispatch(handler(coords.lat_lng(lat:, lng:)))
  })
}

/// Subscribes to a map state event with a named listener ID.
/// Use with events like "idle", "center_changed", "zoom_changed", "dragend".
///
/// ```gleam
/// events.listen_simple(id: "map", event: "idle", listener_id: "my_idle", handler: fn() { MapIdle })
/// ```
pub fn listen_simple(
  id id: String,
  event event: String,
  listener_id listener_id: String,
  handler handler: fn() -> msg,
) -> Effect(msg) {
  use dispatch <- effect.from
  do_add_named_map_listener(id, listener_id, event, fn() { dispatch(handler()) })
}

/// Removes a named event listener.
///
/// ```gleam
/// events.off(id: "map", listener_id: "my_click")
/// ```
pub fn off(id id: String, listener_id listener_id: String) -> Effect(msg) {
  use _dispatch <- effect.from
  do_remove_named_listener(id, listener_id)
}

/// Removes all named event listeners for a map.
pub fn off_all(id id: String) -> Effect(msg) {
  use _dispatch <- effect.from
  do_remove_all_named_listeners(id)
}

// --- FFI Bindings ---

@external(javascript, "../lustre_kakaomap_ffi.mjs", "do_add_map_mouse_listener")
fn do_add_map_mouse_listener(
  id: String,
  event_name: String,
  callback: fn(Float, Float) -> Nil,
) -> Nil

@external(javascript, "../lustre_kakaomap_ffi.mjs", "do_add_map_listener")
fn do_add_map_listener(
  id: String,
  event_name: String,
  callback: fn() -> Nil,
) -> Nil

@external(javascript, "../lustre_kakaomap_ffi.mjs", "do_add_marker_listener")
fn do_add_marker_listener(
  id: String,
  marker_id: String,
  event_name: String,
  callback: fn() -> Nil,
) -> Nil

@external(javascript, "../lustre_kakaomap_ffi.mjs", "do_add_marker_position_listener")
fn do_add_marker_position_listener(
  id: String,
  marker_id: String,
  event_name: String,
  callback: fn(Float, Float) -> Nil,
) -> Nil

@external(javascript, "../lustre_kakaomap_ffi.mjs", "do_add_shape_mouse_listener")
fn do_add_shape_mouse_listener(
  id: String,
  shape_id: String,
  event_name: String,
  callback: fn(Float, Float) -> Nil,
) -> Nil

@external(javascript, "../lustre_kakaomap_ffi.mjs", "do_add_named_map_mouse_listener")
fn do_add_named_map_mouse_listener(
  id: String,
  listener_id: String,
  event_name: String,
  callback: fn(Float, Float) -> Nil,
) -> Nil

@external(javascript, "../lustre_kakaomap_ffi.mjs", "do_add_named_map_listener")
fn do_add_named_map_listener(
  id: String,
  listener_id: String,
  event_name: String,
  callback: fn() -> Nil,
) -> Nil

@external(javascript, "../lustre_kakaomap_ffi.mjs", "do_remove_named_listener")
fn do_remove_named_listener(id: String, listener_id: String) -> Nil

@external(javascript, "../lustre_kakaomap_ffi.mjs", "do_remove_all_named_listeners")
fn do_remove_all_named_listeners(id: String) -> Nil
