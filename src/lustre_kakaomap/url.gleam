//// KakaoMap URL builder — pure functions, no FFI required.
////
//// Generates URLs for KakaoMap links: map view, route finding,
//// roadview, and search. These URLs work on both PC and mobile.

import gleam/float
import gleam/list
import gleam/string
import lustre_kakaomap/coords.{type LatLng}

const base_url = "https://map.kakao.com/link"

/// Transport mode for route URLs.
pub type TransportMode {
  Car
  Transit
  Walk
  Bicycle
}

/// Subway region for subway route URLs.
pub type SubwayRegion {
  SeoulSubway
  BusanSubway
  DaeguSubway
  GwangjuSubway
  DaejeonSubway
}

/// A named location with coordinates, used in route building.
pub opaque type NamedLocation {
  NamedLocation(name: String, position: LatLng)
}

/// Creates a named location for URL building.
pub fn named_location(
  name name: String,
  position position: LatLng,
) -> NamedLocation {
  NamedLocation(name:, position:)
}

// --- Map Links ---

/// Generates a map link URL showing a specific coordinate.
///
/// ```gleam
/// url.map_link(coords.seoul())
/// // -> "https://map.kakao.com/link/map/37.5665,126.978"
/// ```
pub fn map_link(position: LatLng) -> String {
  base_url <> "/map/" <> latlng_pair(position)
}

/// Generates a named map link URL.
///
/// ```gleam
/// url.map_link_named(name: "서울시청", position: coords.seoul())
/// // -> "https://map.kakao.com/link/map/서울시청,37.5665,126.978"
/// ```
pub fn map_link_named(name name: String, position position: LatLng) -> String {
  base_url <> "/map/" <> name <> "," <> latlng_pair(position)
}

/// Generates a map link URL by place ID.
pub fn map_link_by_id(place_id place_id: String) -> String {
  base_url <> "/map/" <> place_id
}

// --- Route Links ---

/// Generates a destination-only route URL.
///
/// ```gleam
/// let dest = url.named_location(name: "카카오", position: coords.pangyo())
/// url.route_to(dest)
/// ```
pub fn route_to(destination: NamedLocation) -> String {
  base_url <> "/to/" <> named_location_pair(destination)
}

/// Generates a route URL with origin and destination.
pub fn route_from_to(from from: NamedLocation, to to: NamedLocation) -> String {
  base_url
  <> "/from/"
  <> named_location_pair(from)
  <> "/to/"
  <> named_location_pair(to)
}

/// Generates a route URL with transport mode.
///
/// ```gleam
/// let from = url.named_location(name: "서울역", position: coords.seoul())
/// let to = url.named_location(name: "부산역", position: coords.busan())
/// url.route_by(mode: url.Car, from:, to:)
/// ```
pub fn route_by(
  mode mode: TransportMode,
  from from: NamedLocation,
  to to: NamedLocation,
) -> String {
  base_url
  <> "/by/"
  <> transport_to_string(mode)
  <> "/"
  <> named_location_pair(from)
  <> "/"
  <> named_location_pair(to)
}

/// Generates a route URL with transport mode and waypoints (max 5).
/// Transit mode does not support waypoints.
pub fn route_by_via(
  mode mode: TransportMode,
  from from: NamedLocation,
  via via: List(NamedLocation),
  to to: NamedLocation,
) -> String {
  let waypoints =
    via
    |> list.take(5)
    |> list.map(named_location_pair)
    |> string.join("/")

  let via_part = case waypoints {
    "" -> ""
    wp -> "/" <> wp
  }

  base_url
  <> "/by/"
  <> transport_to_string(mode)
  <> "/"
  <> named_location_pair(from)
  <> via_part
  <> "/"
  <> named_location_pair(to)
}

/// Generates a subway route URL.
///
/// ```gleam
/// url.subway_route(region: url.SeoulSubway, from: "판교역", to: "강남역")
/// ```
pub fn subway_route(
  region region: SubwayRegion,
  from from: String,
  to to: String,
) -> String {
  base_url
  <> "/by/subway/"
  <> subway_region_to_string(region)
  <> "/"
  <> from
  <> "/"
  <> to
}

// --- Roadview Links ---

/// Generates a roadview URL for a coordinate.
pub fn roadview(position: LatLng) -> String {
  base_url <> "/roadview/" <> latlng_pair(position)
}

/// Generates a roadview URL by place ID.
pub fn roadview_by_id(place_id place_id: String) -> String {
  base_url <> "/roadview/" <> place_id
}

// --- Search Links ---

/// Generates a search results URL.
///
/// ```gleam
/// url.search(query: "카카오")
/// // -> "https://map.kakao.com/link/search/카카오"
/// ```
pub fn search(query query: String) -> String {
  base_url <> "/search/" <> query
}

// --- Internal helpers ---

fn latlng_pair(position: LatLng) -> String {
  float.to_string(coords.lat(position))
  <> ","
  <> float.to_string(coords.lng(position))
}

fn named_location_pair(loc: NamedLocation) -> String {
  loc.name <> "," <> latlng_pair(loc.position)
}

fn transport_to_string(mode: TransportMode) -> String {
  case mode {
    Car -> "car"
    Transit -> "traffic"
    Walk -> "walk"
    Bicycle -> "bicycle"
  }
}

fn subway_region_to_string(region: SubwayRegion) -> String {
  case region {
    SeoulSubway -> "seoul"
    BusanSubway -> "busan"
    DaeguSubway -> "daegu"
    GwangjuSubway -> "gwangju"
    DaejeonSubway -> "daejeon"
  }
}
