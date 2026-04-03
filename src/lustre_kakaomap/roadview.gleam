//// Roadview (street view) for KakaoMap.
////
//// Provides roadview initialization, viewpoint control, panorama navigation,
//// and roadview overlay on maps. All operations are Lustre Effects.

import lustre/attribute.{type Attribute}
import lustre/effect.{type Effect}
import lustre/element.{type Element}
import lustre_kakaomap/coords.{type LatLng}
import lustre_kakaomap/internal/options

// --- Viewpoint ---

/// A roadview viewpoint with pan, tilt, and zoom values.
pub opaque type Viewpoint {
  Viewpoint(pan: Float, tilt: Float, zoom: Int)
}

/// Creates a Viewpoint from pan, tilt, and zoom values.
pub fn viewpoint(pan pan: Float, tilt tilt: Float, zoom zoom: Int) -> Viewpoint {
  Viewpoint(pan:, tilt:, zoom:)
}

/// Returns the pan value of a viewpoint.
pub fn pan(vp: Viewpoint) -> Float {
  vp.pan
}

/// Returns the tilt value of a viewpoint.
pub fn tilt(vp: Viewpoint) -> Float {
  vp.tilt
}

/// Returns the zoom value of a viewpoint.
pub fn zoom(vp: Viewpoint) -> Int {
  vp.zoom
}

// --- Roadview Options ---

/// Options for roadview initialization.
pub opaque type RoadviewOption {
  PanoId(pano_id: Int)
  InitPan(pan: Float)
  InitTilt(tilt: Float)
  InitZoom(zoom: Int)
}

/// Sets the initial panorama ID.
pub fn pano_id(id: Int) -> RoadviewOption {
  PanoId(pano_id: id)
}

/// Sets the initial pan angle.
pub fn init_pan(value: Float) -> RoadviewOption {
  InitPan(pan: value)
}

/// Sets the initial tilt angle.
pub fn init_tilt(value: Float) -> RoadviewOption {
  InitTilt(tilt: value)
}

/// Sets the initial zoom level.
pub fn init_zoom(level: Int) -> RoadviewOption {
  InitZoom(zoom: level)
}

// --- View ---

/// Renders the roadview container div element.
///
/// ```gleam
/// roadview.roadview_view(id: "rv", attributes: [
///   attribute.style([#("width", "100%"), #("height", "400px")]),
/// ])
/// ```
pub fn roadview_view(
  id id: String,
  attributes attributes: List(Attribute(msg)),
) -> Element(msg) {
  element.element("div", [attribute.id(id), ..attributes], [])
}

// --- Lifecycle Effects ---

/// Initializes a roadview instance on the container with the given id.
///
/// ```gleam
/// roadview.init(id: "rv", options: [
///   roadview.pano_id(1023434522),
///   roadview.init_pan(120.0),
/// ])
/// ```
pub fn init(id id: String, options options: List(RoadviewOption)) -> Effect(msg) {
  let pid =
    options.find_int(options, fn(o) {
      case o {
        PanoId(v) -> Ok(v)
        _ -> Error(Nil)
      }
    })
  let p =
    options.find_float(options, fn(o) {
      case o {
        InitPan(v) -> Ok(v)
        _ -> Error(Nil)
      }
    })
  let t =
    options.find_float(options, fn(o) {
      case o {
        InitTilt(v) -> Ok(v)
        _ -> Error(Nil)
      }
    })
  let z =
    options.find_int(options, fn(o) {
      case o {
        InitZoom(v) -> Ok(v)
        _ -> Error(Nil)
      }
    })
  use _dispatch <- effect.from
  do_create_roadview(id, pid, p, t, z)
}

/// Destroys the roadview instance and cleans up resources.
pub fn destroy(id id: String) -> Effect(msg) {
  use _dispatch <- effect.from
  do_destroy_roadview(id)
}

// --- Control Effects ---

/// Sets the panorama ID and moves to the given position.
pub fn set_pano_id(
  id id: String,
  pano_id pid: Int,
  position pos: LatLng,
) -> Effect(msg) {
  use _dispatch <- effect.from
  do_set_pano_id(id, pid, coords.lat(pos), coords.lng(pos))
}

/// Sets the roadview viewpoint (pan, tilt, zoom).
pub fn set_viewpoint(id id: String, vp vp: Viewpoint) -> Effect(msg) {
  use _dispatch <- effect.from
  do_set_viewpoint(id, vp.pan, vp.tilt, vp.zoom)
}

/// Triggers a roadview relayout (call after container resize).
pub fn relayout(id id: String) -> Effect(msg) {
  use _dispatch <- effect.from
  do_relayout_roadview(id)
}

/// Finds the nearest panorama ID to a position within a given radius.
pub fn get_nearest_pano_id(
  position pos: LatLng,
  radius radius: Float,
  handler handler: fn(Int) -> msg,
) -> Effect(msg) {
  use dispatch <- effect.from
  do_get_nearest_pano_id(coords.lat(pos), coords.lng(pos), radius, fn(pid) {
    dispatch(handler(pid))
  })
}

// --- Roadview Getters ---

/// Gets the current panorama ID.
pub fn get_pano_id(
  id id: String,
  handler handler: fn(Int) -> msg,
) -> Effect(msg) {
  use dispatch <- effect.from
  do_get_rv_pano_id(id, fn(pid) { dispatch(handler(pid)) })
}

/// Gets the current viewpoint (pan, tilt, zoom).
pub fn get_viewpoint_state(
  id id: String,
  handler handler: fn(Viewpoint) -> msg,
) -> Effect(msg) {
  use dispatch <- effect.from
  do_get_rv_viewpoint(id, fn(p, t, z) {
    dispatch(handler(viewpoint(pan: p, tilt: t, zoom: z)))
  })
}

/// Gets the current roadview position.
pub fn get_position(
  id id: String,
  handler handler: fn(LatLng) -> msg,
) -> Effect(msg) {
  use dispatch <- effect.from
  do_get_rv_position(id, fn(lat, lng) {
    dispatch(handler(coords.lat_lng(lat:, lng:)))
  })
}

// --- Roadview Overlay on Map ---

/// Shows roadview road lines on the given map.
pub fn show_overlay(map_id map_id: String) -> Effect(msg) {
  use _dispatch <- effect.from
  do_show_roadview_overlay(map_id)
}

/// Hides roadview road lines from the given map.
pub fn hide_overlay(map_id map_id: String) -> Effect(msg) {
  use _dispatch <- effect.from
  do_hide_roadview_overlay(map_id)
}

// --- Events ---

/// Subscribes to roadview init events.
pub fn on_init(id id: String, handler handler: fn() -> msg) -> Effect(msg) {
  use dispatch <- effect.from
  do_add_roadview_listener(id, "init", fn() { dispatch(handler()) })
}

/// Subscribes to panorama ID change events.
pub fn on_panoid_changed(
  id id: String,
  handler handler: fn() -> msg,
) -> Effect(msg) {
  use dispatch <- effect.from
  do_add_roadview_listener(id, "panoid_changed", fn() { dispatch(handler()) })
}

/// Subscribes to viewpoint change events.
pub fn on_viewpoint_changed(
  id id: String,
  handler handler: fn() -> msg,
) -> Effect(msg) {
  use dispatch <- effect.from
  do_add_roadview_listener(id, "viewpoint_changed", fn() { dispatch(handler()) })
}

/// Subscribes to position change events.
pub fn on_position_changed(
  id id: String,
  handler handler: fn() -> msg,
) -> Effect(msg) {
  use dispatch <- effect.from
  do_add_roadview_listener(id, "position_changed", fn() { dispatch(handler()) })
}

// --- FFI Bindings ---

@external(javascript, "../lustre_kakaomap_ffi.mjs", "do_create_roadview")
fn do_create_roadview(
  id: String,
  pano_id: Int,
  pan: Float,
  tilt: Float,
  zoom: Int,
) -> Nil

@external(javascript, "../lustre_kakaomap_ffi.mjs", "do_destroy_roadview")
fn do_destroy_roadview(id: String) -> Nil

@external(javascript, "../lustre_kakaomap_ffi.mjs", "do_set_pano_id")
fn do_set_pano_id(id: String, pano_id: Int, lat: Float, lng: Float) -> Nil

@external(javascript, "../lustre_kakaomap_ffi.mjs", "do_set_viewpoint")
fn do_set_viewpoint(id: String, pan: Float, tilt: Float, zoom: Int) -> Nil

@external(javascript, "../lustre_kakaomap_ffi.mjs", "do_relayout_roadview")
fn do_relayout_roadview(id: String) -> Nil

@external(javascript, "../lustre_kakaomap_ffi.mjs", "do_get_nearest_pano_id")
fn do_get_nearest_pano_id(
  lat: Float,
  lng: Float,
  radius: Float,
  callback: fn(Int) -> Nil,
) -> Nil

@external(javascript, "../lustre_kakaomap_ffi.mjs", "do_show_roadview_overlay")
fn do_show_roadview_overlay(map_id: String) -> Nil

@external(javascript, "../lustre_kakaomap_ffi.mjs", "do_hide_roadview_overlay")
fn do_hide_roadview_overlay(map_id: String) -> Nil

@external(javascript, "../lustre_kakaomap_ffi.mjs", "do_add_roadview_listener")
fn do_add_roadview_listener(
  id: String,
  event_name: String,
  callback: fn() -> Nil,
) -> Nil

@external(javascript, "../lustre_kakaomap_ffi.mjs", "do_get_rv_pano_id")
fn do_get_rv_pano_id(id: String, callback: fn(Int) -> Nil) -> Nil

@external(javascript, "../lustre_kakaomap_ffi.mjs", "do_get_rv_viewpoint")
fn do_get_rv_viewpoint(
  id: String,
  callback: fn(Float, Float, Int) -> Nil,
) -> Nil

@external(javascript, "../lustre_kakaomap_ffi.mjs", "do_get_rv_position")
fn do_get_rv_position(id: String, callback: fn(Float, Float) -> Nil) -> Nil
