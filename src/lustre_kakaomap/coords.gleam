//// Coordinate types for KakaoMap.
////
//// Provides WGS84 coordinates (LatLng), rectangular bounds (LatLngBounds),
//// pixel coordinates (Point), and size values (Size).
//// All types are opaque with constructor functions and accessors.
//// Includes preset coordinates for major Korean cities.
////
//// ```gleam
//// // Create coordinates and compute distance
//// let pos = coords.lat_lng(lat: 37.5665, lng: 126.978)
//// let d = coords.distance(from: coords.seoul(), to: coords.busan())
////
//// // Bounds utilities
//// let bounds = coords.bounds_from_list([coords.seoul(), coords.busan(), coords.jeju()])
//// let center = coords.bounds_center(bounds)
////
//// // Navigation helpers
//// let bearing = coords.bearing(from: coords.seoul(), to: coords.busan())
//// let dest = coords.destination(from: coords.seoul(), bearing_deg: 90.0, distance_m: 1000.0)
//// ```

import gleam/float

// --- LatLng ---

/// A WGS84 coordinate with latitude and longitude.
pub opaque type LatLng {
  LatLng(lat: Float, lng: Float)
}

/// Creates a LatLng from latitude and longitude values.
pub fn lat_lng(lat lat: Float, lng lng: Float) -> LatLng {
  LatLng(lat:, lng:)
}

/// Returns the latitude.
pub fn lat(position: LatLng) -> Float {
  position.lat
}

/// Returns the longitude.
pub fn lng(position: LatLng) -> Float {
  position.lng
}

/// Tests structural equality of two LatLng values.
pub fn lat_lng_equals(a: LatLng, b: LatLng) -> Bool {
  a.lat == b.lat && a.lng == b.lng
}

/// Returns a string representation: "(lat, lng)".
pub fn lat_lng_to_string(position: LatLng) -> String {
  "("
  <> float.to_string(position.lat)
  <> ", "
  <> float.to_string(position.lng)
  <> ")"
}

// --- LatLngBounds ---

/// A rectangular bounds defined by southwest and northeast corners.
pub opaque type LatLngBounds {
  LatLngBounds(sw: LatLng, ne: LatLng)
}

/// Creates bounds from southwest and northeast coordinates.
pub fn lat_lng_bounds(sw sw: LatLng, ne ne: LatLng) -> LatLngBounds {
  LatLngBounds(sw:, ne:)
}

/// Returns the southwest corner.
pub fn south_west(bounds: LatLngBounds) -> LatLng {
  bounds.sw
}

/// Returns the northeast corner.
pub fn north_east(bounds: LatLngBounds) -> LatLng {
  bounds.ne
}

/// Returns True if the position is within the bounds.
/// The southwest corner is inclusive, the northeast corner is exclusive.
pub fn contains(bounds: LatLngBounds, position: LatLng) -> Bool {
  position.lat >=. bounds.sw.lat
  && position.lat <. bounds.ne.lat
  && position.lng >=. bounds.sw.lng
  && position.lng <. bounds.ne.lng
}

/// Extends the bounds to include the given position.
pub fn extend(bounds: LatLngBounds, position: LatLng) -> LatLngBounds {
  let new_sw_lat = float_min(bounds.sw.lat, position.lat)
  let new_sw_lng = float_min(bounds.sw.lng, position.lng)
  let new_ne_lat = float_max(bounds.ne.lat, position.lat)
  let new_ne_lng = float_max(bounds.ne.lng, position.lng)
  LatLngBounds(
    sw: LatLng(lat: new_sw_lat, lng: new_sw_lng),
    ne: LatLng(lat: new_ne_lat, lng: new_ne_lng),
  )
}

/// Tests structural equality of two LatLngBounds values.
pub fn bounds_equals(a: LatLngBounds, b: LatLngBounds) -> Bool {
  lat_lng_equals(a.sw, b.sw) && lat_lng_equals(a.ne, b.ne)
}

/// Returns a string representation: "((sw_lat, sw_lng), (ne_lat, ne_lng))".
pub fn bounds_to_string(bounds: LatLngBounds) -> String {
  "("
  <> lat_lng_to_string(bounds.sw)
  <> ", "
  <> lat_lng_to_string(bounds.ne)
  <> ")"
}

/// Returns True if the bounds has no area.
pub fn is_empty(bounds: LatLngBounds) -> Bool {
  bounds.sw.lat == bounds.ne.lat && bounds.sw.lng == bounds.ne.lng
}

// --- Point ---

/// A pixel coordinate on the screen.
pub opaque type Point {
  Point(x: Float, y: Float)
}

/// Creates a Point from x and y pixel coordinates.
pub fn point(x x: Float, y y: Float) -> Point {
  Point(x:, y:)
}

/// Returns the x coordinate.
pub fn point_x(p: Point) -> Float {
  p.x
}

/// Returns the y coordinate.
pub fn point_y(p: Point) -> Float {
  p.y
}

// --- Size ---

/// A size in pixels.
pub opaque type Size {
  Size(width: Float, height: Float)
}

/// Creates a Size from width and height values.
pub fn size(width width: Float, height height: Float) -> Size {
  Size(width:, height:)
}

/// Returns the width.
pub fn size_width(s: Size) -> Float {
  s.width
}

/// Returns the height.
pub fn size_height(s: Size) -> Float {
  s.height
}

// --- Korean City Presets ---

/// Seoul City Hall (서울시청).
pub fn seoul() -> LatLng {
  LatLng(lat: 37.5665, lng: 126.978)
}

/// Busan Station (부산역).
pub fn busan() -> LatLng {
  LatLng(lat: 35.1146, lng: 129.0422)
}

/// Daegu Station (대구역).
pub fn daegu() -> LatLng {
  LatLng(lat: 35.8768, lng: 128.5963)
}

/// Incheon City Hall (인천시청).
pub fn incheon() -> LatLng {
  LatLng(lat: 37.4563, lng: 126.7052)
}

/// Gwangju Station (광주역).
pub fn gwangju() -> LatLng {
  LatLng(lat: 35.1595, lng: 126.8526)
}

/// Daejeon Station (대전역).
pub fn daejeon() -> LatLng {
  LatLng(lat: 36.3504, lng: 127.3845)
}

/// Ulsan City Hall (울산시청).
pub fn ulsan() -> LatLng {
  LatLng(lat: 35.5384, lng: 129.3114)
}

/// Sejong Government Complex (세종정부청사).
pub fn sejong() -> LatLng {
  LatLng(lat: 36.48, lng: 127.259)
}

/// Jeju City Hall (제주시청).
pub fn jeju() -> LatLng {
  LatLng(lat: 33.4996, lng: 126.5312)
}

/// Pangyo Kakao Headquarters (판교 카카오 본사).
pub fn pangyo() -> LatLng {
  LatLng(lat: 37.3952, lng: 127.1104)
}

// --- Utilities ---

/// Creates bounds that contain all positions in a list.
/// Returns bounds with (0,0)-(0,0) for an empty list.
///
/// ```gleam
/// let bounds = coords.bounds_from_list([coords.seoul(), coords.busan(), coords.jeju()])
/// ```
pub fn bounds_from_list(positions: List(LatLng)) -> LatLngBounds {
  case positions {
    [] ->
      LatLngBounds(
        sw: LatLng(lat: 0.0, lng: 0.0),
        ne: LatLng(lat: 0.0, lng: 0.0),
      )
    [first, ..rest] -> {
      let initial = LatLngBounds(sw: first, ne: first)
      do_bounds_from_list(rest, initial)
    }
  }
}

fn do_bounds_from_list(
  positions: List(LatLng),
  acc: LatLngBounds,
) -> LatLngBounds {
  case positions {
    [] -> acc
    [pos, ..rest] -> do_bounds_from_list(rest, extend(acc, pos))
  }
}

/// Returns the midpoint between two coordinates.
///
/// ```gleam
/// let mid = coords.midpoint(coords.seoul(), coords.busan())
/// ```
pub fn midpoint(a: LatLng, b: LatLng) -> LatLng {
  LatLng(lat: { a.lat +. b.lat } /. 2.0, lng: { a.lng +. b.lng } /. 2.0)
}

/// Returns the center point of bounds.
///
/// ```gleam
/// let bounds = coords.lat_lng_bounds(sw: coords.seoul(), ne: coords.busan())
/// let center = coords.bounds_center(bounds)
/// ```
pub fn bounds_center(bounds: LatLngBounds) -> LatLng {
  midpoint(bounds.sw, bounds.ne)
}

/// Returns True if two bounds overlap (share any area).
///
/// ```gleam
/// let a = coords.lat_lng_bounds(sw: coords.seoul(), ne: coords.busan())
/// let b = coords.lat_lng_bounds(sw: coords.daejeon(), ne: coords.daegu())
/// coords.bounds_overlap(a, b)  // True
/// ```
pub fn bounds_overlap(a: LatLngBounds, b: LatLngBounds) -> Bool {
  a.sw.lat <. b.ne.lat
  && a.ne.lat >. b.sw.lat
  && a.sw.lng <. b.ne.lng
  && a.ne.lng >. b.sw.lng
}

/// Shifts a position by latitude/longitude offset (in degrees).
///
/// ```gleam
/// let shifted = coords.offset(coords.seoul(), lat_offset: 0.01, lng_offset: -0.01)
/// ```
pub fn offset(
  position: LatLng,
  lat_offset lat_offset: Float,
  lng_offset lng_offset: Float,
) -> LatLng {
  LatLng(lat: position.lat +. lat_offset, lng: position.lng +. lng_offset)
}

/// Returns the initial bearing (degrees, 0-360) from one position to another.
///
/// ```gleam
/// let deg = coords.bearing(from: coords.seoul(), to: coords.busan())
/// // approximately 165 degrees (south-southeast)
/// ```
pub fn bearing(from from: LatLng, to to: LatLng) -> Float {
  let lat1 = to_radians(from.lat)
  let lat2 = to_radians(to.lat)
  let d_lng = to_radians(to.lng -. from.lng)
  let y = math_sin(d_lng) *. math_cos(lat2)
  let x =
    math_cos(lat1)
    *. math_sin(lat2)
    -. math_sin(lat1)
    *. math_cos(lat2)
    *. math_cos(d_lng)
  let theta = math_atan2(y, x)
  let degrees = theta *. 180.0 /. 3.14159265358979323846
  mod_float(degrees +. 360.0, 360.0)
}

/// Calculates a destination point given bearing (degrees) and distance (meters).
///
/// ```gleam
/// let dest = coords.destination(from: coords.seoul(), bearing_deg: 0.0, distance_m: 1000.0)
/// // ~1km north of Seoul
/// ```
pub fn destination(
  from from: LatLng,
  bearing_deg bearing_deg: Float,
  distance_m distance_m: Float,
) -> LatLng {
  let earth_radius = 6_371_000.0
  let d = distance_m /. earth_radius
  let brng = to_radians(bearing_deg)
  let lat1 = to_radians(from.lat)
  let lng1 = to_radians(from.lng)

  let lat2 =
    math_asin(
      math_sin(lat1)
      *. math_cos(d)
      +. math_cos(lat1)
      *. math_sin(d)
      *. math_cos(brng),
    )
  let lng2 =
    lng1
    +. math_atan2(
      math_sin(brng) *. math_sin(d) *. math_cos(lat1),
      math_cos(d) -. math_sin(lat1) *. math_sin(lat2),
    )

  LatLng(
    lat: lat2 *. 180.0 /. 3.14159265358979323846,
    lng: lng2 *. 180.0 /. 3.14159265358979323846,
  )
}

// --- Distance ---

/// Returns the distance in meters between two coordinates (Haversine formula).
///
/// ```gleam
/// let d = coords.distance(from: coords.seoul(), to: coords.busan())
/// // approximately 325,000 meters
/// ```
pub fn distance(from from: LatLng, to to: LatLng) -> Float {
  let earth_radius = 6_371_000.0
  let d_lat = to_radians(to.lat -. from.lat)
  let d_lng = to_radians(to.lng -. from.lng)
  let lat1_rad = to_radians(from.lat)
  let lat2_rad = to_radians(to.lat)

  let a =
    math_sin(d_lat /. 2.0)
    *. math_sin(d_lat /. 2.0)
    +. math_cos(lat1_rad)
    *. math_cos(lat2_rad)
    *. math_sin(d_lng /. 2.0)
    *. math_sin(d_lng /. 2.0)

  let c = 2.0 *. math_atan2(math_sqrt(a), math_sqrt(1.0 -. a))
  earth_radius *. c
}

fn to_radians(degrees: Float) -> Float {
  degrees *. 3.14159265358979323846 /. 180.0
}

@external(javascript, "../lustre_kakaomap_ffi.mjs", "math_sin")
fn math_sin(x: Float) -> Float

@external(javascript, "../lustre_kakaomap_ffi.mjs", "math_cos")
fn math_cos(x: Float) -> Float

@external(javascript, "../lustre_kakaomap_ffi.mjs", "math_atan2")
fn math_atan2(y: Float, x: Float) -> Float

@external(javascript, "../lustre_kakaomap_ffi.mjs", "math_sqrt")
fn math_sqrt(x: Float) -> Float

@external(javascript, "../lustre_kakaomap_ffi.mjs", "math_asin")
fn math_asin(x: Float) -> Float

// --- Internal helpers ---

fn mod_float(a: Float, b: Float) -> Float {
  let n = float_floor(a /. b)
  a -. n *. b
}

@external(javascript, "../lustre_kakaomap_ffi.mjs", "math_floor")
fn float_floor(x: Float) -> Float

fn float_min(a: Float, b: Float) -> Float {
  case a <=. b {
    True -> a
    False -> b
  }
}

fn float_max(a: Float, b: Float) -> Float {
  case a >=. b {
    True -> a
    False -> b
  }
}
