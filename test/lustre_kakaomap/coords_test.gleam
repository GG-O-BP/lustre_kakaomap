import gleam/string
import lustre_kakaomap/coords

pub fn lat_lng_round_trip_test() {
  let pos = coords.lat_lng(lat: 37.5665, lng: 126.978)
  assert coords.lat(pos) == 37.5665
  assert coords.lng(pos) == 126.978
}

pub fn lat_lng_equals_test() {
  let a = coords.lat_lng(lat: 37.5, lng: 126.9)
  let b = coords.lat_lng(lat: 37.5, lng: 126.9)
  let c = coords.lat_lng(lat: 37.6, lng: 126.9)
  assert coords.lat_lng_equals(a, b) == True
  assert coords.lat_lng_equals(a, c) == False
}

pub fn lat_lng_to_string_test() {
  let pos = coords.lat_lng(lat: 37.0, lng: 127.0)
  let result = coords.lat_lng_to_string(pos)
  assert string.contains(result, "37")
  assert string.contains(result, "127")
}

pub fn bounds_round_trip_test() {
  let sw = coords.lat_lng(lat: 36.0, lng: 127.0)
  let ne = coords.lat_lng(lat: 37.0, lng: 128.0)
  let bounds = coords.lat_lng_bounds(sw:, ne:)
  assert coords.lat_lng_equals(coords.south_west(bounds), sw) == True
  assert coords.lat_lng_equals(coords.north_east(bounds), ne) == True
}

pub fn bounds_contains_test() {
  let sw = coords.lat_lng(lat: 36.0, lng: 127.0)
  let ne = coords.lat_lng(lat: 37.0, lng: 128.0)
  let bounds = coords.lat_lng_bounds(sw:, ne:)
  let inside = coords.lat_lng(lat: 36.5, lng: 127.5)
  let outside = coords.lat_lng(lat: 38.0, lng: 129.0)
  let on_sw = coords.lat_lng(lat: 36.0, lng: 127.0)
  let on_ne = coords.lat_lng(lat: 37.0, lng: 128.0)
  assert coords.contains(bounds, inside) == True
  assert coords.contains(bounds, outside) == False
  assert coords.contains(bounds, on_sw) == True
  assert coords.contains(bounds, on_ne) == False
}

pub fn bounds_extend_test() {
  let sw = coords.lat_lng(lat: 36.0, lng: 127.0)
  let ne = coords.lat_lng(lat: 37.0, lng: 128.0)
  let bounds = coords.lat_lng_bounds(sw:, ne:)
  let extra = coords.lat_lng(lat: 35.0, lng: 129.0)
  let extended = coords.extend(bounds, extra)
  assert coords.lat(coords.south_west(extended)) == 35.0
  assert coords.lng(coords.north_east(extended)) == 129.0
}

pub fn bounds_equals_test() {
  let sw = coords.lat_lng(lat: 36.0, lng: 127.0)
  let ne = coords.lat_lng(lat: 37.0, lng: 128.0)
  let a = coords.lat_lng_bounds(sw:, ne:)
  let b = coords.lat_lng_bounds(sw:, ne:)
  assert coords.bounds_equals(a, b) == True
}

pub fn bounds_is_empty_test() {
  let p = coords.lat_lng(lat: 37.0, lng: 127.0)
  let empty = coords.lat_lng_bounds(sw: p, ne: p)
  let non_empty =
    coords.lat_lng_bounds(sw: p, ne: coords.lat_lng(lat: 38.0, lng: 128.0))
  assert coords.is_empty(empty) == True
  assert coords.is_empty(non_empty) == False
}

pub fn point_round_trip_test() {
  let p = coords.point(x: 100.0, y: 200.0)
  assert coords.point_x(p) == 100.0
  assert coords.point_y(p) == 200.0
}

pub fn size_round_trip_test() {
  let s = coords.size(width: 500.0, height: 400.0)
  assert coords.size_width(s) == 500.0
  assert coords.size_height(s) == 400.0
}

pub fn seoul_preset_test() {
  let seoul = coords.seoul()
  assert coords.lat(seoul) >=. 37.0
  assert coords.lat(seoul) <=. 38.0
  assert coords.lng(seoul) >=. 126.0
  assert coords.lng(seoul) <=. 127.5
}

pub fn jeju_preset_test() {
  let jeju = coords.jeju()
  assert coords.lat(jeju) >=. 33.0
  assert coords.lat(jeju) <=. 34.0
  assert coords.lng(jeju) >=. 126.0
  assert coords.lng(jeju) <=. 127.0
}

pub fn pangyo_preset_test() {
  let pangyo = coords.pangyo()
  assert coords.lat(pangyo) >=. 37.0
  assert coords.lng(pangyo) >=. 127.0
}

pub fn bounds_from_list_test() {
  let bounds =
    coords.bounds_from_list([coords.seoul(), coords.busan(), coords.jeju()])
  // Jeju is southernmost, Seoul is northernmost
  assert coords.lat(coords.south_west(bounds)) <=. 34.0
  // Busan is easternmost
  assert coords.lng(coords.north_east(bounds)) >=. 129.0
  // Daejeon (middle of Korea) should be contained
  assert coords.contains(bounds, coords.daejeon()) == True
}

pub fn bounds_from_list_empty_test() {
  let bounds = coords.bounds_from_list([])
  assert coords.is_empty(bounds) == True
}

pub fn bounds_from_list_single_test() {
  let bounds = coords.bounds_from_list([coords.seoul()])
  assert coords.is_empty(bounds) == True
}

pub fn midpoint_test() {
  let mid = coords.midpoint(coords.seoul(), coords.busan())
  // Midpoint should be roughly between Seoul (37.5) and Busan (35.1)
  assert coords.lat(mid) >=. 35.0
  assert coords.lat(mid) <=. 37.0
  // Longitude between Seoul (126.9) and Busan (129.0)
  assert coords.lng(mid) >=. 127.0
  assert coords.lng(mid) <=. 129.0
}

pub fn midpoint_same_point_test() {
  let mid = coords.midpoint(coords.seoul(), coords.seoul())
  assert coords.lat_lng_equals(mid, coords.seoul()) == True
}

pub fn distance_seoul_busan_test() {
  let d = coords.distance(from: coords.seoul(), to: coords.busan())
  // Seoul to Busan is approximately 325 km
  assert d >=. 300_000.0
  assert d <=. 350_000.0
}

pub fn distance_same_point_test() {
  let d = coords.distance(from: coords.seoul(), to: coords.seoul())
  assert d == 0.0
}

pub fn distance_seoul_jeju_test() {
  let d = coords.distance(from: coords.seoul(), to: coords.jeju())
  // Seoul to Jeju is approximately 450 km
  assert d >=. 430_000.0
  assert d <=. 480_000.0
}

// --- bounds_center ---

pub fn bounds_center_test() {
  let bounds = coords.lat_lng_bounds(sw: coords.seoul(), ne: coords.busan())
  let center = coords.bounds_center(bounds)
  let mid = coords.midpoint(coords.seoul(), coords.busan())
  assert coords.lat_lng_equals(center, mid) == True
}

pub fn bounds_center_same_point_test() {
  let bounds = coords.lat_lng_bounds(sw: coords.seoul(), ne: coords.seoul())
  let center = coords.bounds_center(bounds)
  assert coords.lat_lng_equals(center, coords.seoul()) == True
}

// --- bounds_overlap ---

pub fn bounds_overlap_true_test() {
  // Two overlapping bounds
  let a =
    coords.lat_lng_bounds(
      sw: coords.lat_lng(lat: 35.0, lng: 126.0),
      ne: coords.lat_lng(lat: 38.0, lng: 130.0),
    )
  let b =
    coords.lat_lng_bounds(
      sw: coords.lat_lng(lat: 36.0, lng: 127.0),
      ne: coords.lat_lng(lat: 37.0, lng: 129.0),
    )
  assert coords.bounds_overlap(a, b) == True
}

pub fn bounds_overlap_false_test() {
  // Two non-overlapping bounds
  let a =
    coords.lat_lng_bounds(
      sw: coords.lat_lng(lat: 37.0, lng: 126.0),
      ne: coords.lat_lng(lat: 38.0, lng: 127.0),
    )
  let b =
    coords.lat_lng_bounds(
      sw: coords.lat_lng(lat: 33.0, lng: 126.0),
      ne: coords.lat_lng(lat: 34.0, lng: 127.0),
    )
  assert coords.bounds_overlap(a, b) == False
}

// --- offset ---

pub fn offset_positive_test() {
  let pos = coords.offset(coords.seoul(), lat_offset: 0.01, lng_offset: 0.02)
  assert coords.lat(pos) == coords.lat(coords.seoul()) +. 0.01
  assert coords.lng(pos) == coords.lng(coords.seoul()) +. 0.02
}

pub fn offset_negative_test() {
  let pos = coords.offset(coords.seoul(), lat_offset: -0.01, lng_offset: -0.02)
  assert coords.lat(pos) == coords.lat(coords.seoul()) -. 0.01
  assert coords.lng(pos) == coords.lng(coords.seoul()) -. 0.02
}

// --- bearing ---

pub fn bearing_seoul_busan_test() {
  // Seoul to Busan is roughly south-southeast (~160 degrees)
  let deg = coords.bearing(from: coords.seoul(), to: coords.busan())
  assert deg >=. 140.0
  assert deg <=. 180.0
}

pub fn bearing_north_test() {
  // Going straight north should be ~0 degrees
  let from = coords.lat_lng(lat: 37.0, lng: 127.0)
  let to = coords.lat_lng(lat: 38.0, lng: 127.0)
  let deg = coords.bearing(from:, to:)
  assert deg >=. 0.0
  assert deg <=. 1.0
}

// --- destination ---

pub fn destination_north_test() {
  // 1km north of Seoul
  let dest =
    coords.destination(
      from: coords.seoul(),
      bearing_deg: 0.0,
      distance_m: 1000.0,
    )
  // Latitude should increase (north), longitude should stay ~same
  assert coords.lat(dest) >. coords.lat(coords.seoul())
  let lng_diff = coords.lng(dest) -. coords.lng(coords.seoul())
  assert lng_diff >. -0.001
  assert lng_diff <. 0.001
}

pub fn destination_round_trip_test() {
  // Go 10km east, then check distance is approximately 10km
  let dest =
    coords.destination(
      from: coords.seoul(),
      bearing_deg: 90.0,
      distance_m: 10_000.0,
    )
  let d = coords.distance(from: coords.seoul(), to: dest)
  assert d >=. 9900.0
  assert d <=. 10_100.0
}
