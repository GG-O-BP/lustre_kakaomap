//// Geocoding service for KakaoMap.
////
//// Provides address search, reverse geocoding (coord to address/region),
//// and coordinate transformation using the KakaoMap Services API.
//// Requires `&libraries=services` in the SDK script tag.

import gleam/float
import gleam/result
import lustre/effect.{type Effect}
import lustre_kakaomap/coords.{type LatLng}
import lustre_kakaomap/services/status.{type CoordSystem, type SearchStatus}

// --- AddressResult ---

/// A single result from an address search.
pub opaque type AddressResult {
  AddressResult(
    address_name: String,
    lat: Float,
    lng: Float,
    address_type: String,
  )
}

/// Returns the address name.
pub fn address_name(result: AddressResult) -> String {
  result.address_name
}

/// Returns the latitude.
pub fn address_lat(result: AddressResult) -> Float {
  result.lat
}

/// Returns the longitude.
pub fn address_lng(result: AddressResult) -> Float {
  result.lng
}

/// Returns the address type.
pub fn address_type(result: AddressResult) -> String {
  result.address_type
}

/// Returns the position as a LatLng.
pub fn address_position(result: AddressResult) -> LatLng {
  coords.lat_lng(lat: result.lat, lng: result.lng)
}

// --- RegionResult ---

/// A single result from a coord-to-region-code lookup.
pub opaque type RegionResult {
  RegionResult(
    region_type: String,
    address_name: String,
    code: String,
    lat: Float,
    lng: Float,
  )
}

/// Returns the region type.
pub fn region_type(result: RegionResult) -> String {
  result.region_type
}

/// Returns the region address name.
pub fn region_address_name(result: RegionResult) -> String {
  result.address_name
}

/// Returns the region code.
pub fn region_code(result: RegionResult) -> String {
  result.code
}

/// Returns the region latitude.
pub fn region_lat(result: RegionResult) -> Float {
  result.lat
}

/// Returns the region longitude.
pub fn region_lng(result: RegionResult) -> Float {
  result.lng
}

/// Returns the region position as a LatLng.
pub fn region_position(result: RegionResult) -> LatLng {
  coords.lat_lng(lat: result.lat, lng: result.lng)
}

// --- Search Functions ---

/// Searches for addresses by query string.
pub fn address_search(
  address address: String,
  handler handler: fn(SearchStatus, List(AddressResult)) -> msg,
) -> Effect(msg) {
  use dispatch <- effect.from
  do_address_search(address, -1, -1, fn(status_str, flat) {
    let s = status.parse_status(status_str)
    let results = parse_address_results(flat)
    dispatch(handler(s, results))
  })
}

/// Converts coordinates to a street address and road address.
pub fn coord2_address(
  position position: LatLng,
  handler handler: fn(SearchStatus, String, String) -> msg,
) -> Effect(msg) {
  use dispatch <- effect.from
  do_coord2_address(
    coords.lng(position),
    coords.lat(position),
    fn(status_str, addr, road) {
      let s = status.parse_status(status_str)
      dispatch(handler(s, addr, road))
    },
  )
}

/// Converts coordinates to region codes.
pub fn coord2_region_code(
  position position: LatLng,
  handler handler: fn(SearchStatus, List(RegionResult)) -> msg,
) -> Effect(msg) {
  use dispatch <- effect.from
  do_coord2_region_code(
    coords.lng(position),
    coords.lat(position),
    fn(status_str, flat) {
      let s = status.parse_status(status_str)
      let results = parse_region_results(flat)
      dispatch(handler(s, results))
    },
  )
}

/// Transforms coordinates between different coordinate systems.
pub fn trans_coord(
  position position: LatLng,
  from from: CoordSystem,
  to to: CoordSystem,
  handler handler: fn(SearchStatus, LatLng) -> msg,
) -> Effect(msg) {
  let from_str = status.coord_system_to_string(from)
  let to_str = status.coord_system_to_string(to)

  use dispatch <- effect.from
  do_trans_coord(
    coords.lng(position),
    coords.lat(position),
    from_str,
    to_str,
    fn(status_str, rlat, rlng) {
      let s = status.parse_status(status_str)
      dispatch(handler(s, coords.lat_lng(lat: rlat, lng: rlng)))
    },
  )
}

// --- Internal Helpers ---

fn parse_address_results(flat: List(String)) -> List(AddressResult) {
  parse_address_loop(flat, [])
}

fn parse_address_loop(
  flat: List(String),
  acc: List(AddressResult),
) -> List(AddressResult) {
  case flat {
    [addr, lat_str, lng_str, addr_type, ..rest] -> {
      let lat_val = float.parse(lat_str) |> result.unwrap(0.0)
      let lng_val = float.parse(lng_str) |> result.unwrap(0.0)
      let r =
        AddressResult(
          address_name: addr,
          lat: lat_val,
          lng: lng_val,
          address_type: addr_type,
        )
      parse_address_loop(rest, [r, ..acc])
    }
    _ -> list_reverse(acc)
  }
}

fn parse_region_results(flat: List(String)) -> List(RegionResult) {
  parse_region_loop(flat, [])
}

fn parse_region_loop(
  flat: List(String),
  acc: List(RegionResult),
) -> List(RegionResult) {
  case flat {
    [rtype, addr, code_val, lat_str, lng_str, ..rest] -> {
      let lat_val = float.parse(lat_str) |> result.unwrap(0.0)
      let lng_val = float.parse(lng_str) |> result.unwrap(0.0)
      let r =
        RegionResult(
          region_type: rtype,
          address_name: addr,
          code: code_val,
          lat: lat_val,
          lng: lng_val,
        )
      parse_region_loop(rest, [r, ..acc])
    }
    _ -> list_reverse(acc)
  }
}

fn list_reverse(list: List(a)) -> List(a) {
  list_reverse_loop(list, [])
}

fn list_reverse_loop(list: List(a), acc: List(a)) -> List(a) {
  case list {
    [] -> acc
    [first, ..rest] -> list_reverse_loop(rest, [first, ..acc])
  }
}

// --- FFI Bindings ---

@external(javascript, "../../lustre_kakaomap_ffi.mjs", "do_address_search")
fn do_address_search(
  address: String,
  page: Int,
  size: Int,
  callback: fn(String, List(String)) -> Nil,
) -> Nil

@external(javascript, "../../lustre_kakaomap_ffi.mjs", "do_coord2_address")
fn do_coord2_address(
  lng: Float,
  lat: Float,
  callback: fn(String, String, String) -> Nil,
) -> Nil

@external(javascript, "../../lustre_kakaomap_ffi.mjs", "do_coord2_region_code")
fn do_coord2_region_code(
  lng: Float,
  lat: Float,
  callback: fn(String, List(String)) -> Nil,
) -> Nil

@external(javascript, "../../lustre_kakaomap_ffi.mjs", "do_trans_coord")
fn do_trans_coord(
  lng: Float,
  lat: Float,
  from_coord: String,
  to_coord: String,
  callback: fn(String, Float, Float) -> Nil,
) -> Nil
