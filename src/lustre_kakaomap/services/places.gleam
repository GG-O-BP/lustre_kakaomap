//// Place search service for KakaoMap.
////
//// Provides keyword and category-based place searches using the
//// KakaoMap Services API. Requires `&libraries=services` in the SDK script tag.
////
//// ```gleam
//// // Keyword search
//// places.keyword_search(keyword: "cafe", options: [
////   places.location(coords.seoul()),
////   places.radius(1000),
////   places.sort(status.Distance),
//// ], handler: GotPlaces)
////
//// // Category search with type-safe category code
//// places.category_search_by(
////   category: places.Cafe,
////   options: [places.location(coords.gangnam())],
////   handler: GotCafes,
//// )
//// ```

import gleam/float
import gleam/result
import lustre/effect.{type Effect}
import lustre_kakaomap/coords.{type LatLng}
import lustre_kakaomap/services/status.{type SearchStatus, type SortBy}

// --- PlaceResult ---

/// A single place result from a keyword or category search.
pub opaque type PlaceResult {
  PlaceResult(
    id: String,
    place_name: String,
    address_name: String,
    road_address_name: String,
    phone: String,
    lat: Float,
    lng: Float,
    category_name: String,
    place_url: String,
  )
}

/// Returns the place ID.
pub fn id(result: PlaceResult) -> String {
  result.id
}

/// Returns the place name.
pub fn place_name(result: PlaceResult) -> String {
  result.place_name
}

/// Returns the address name.
pub fn address_name(result: PlaceResult) -> String {
  result.address_name
}

/// Returns the road address name.
pub fn road_address_name(result: PlaceResult) -> String {
  result.road_address_name
}

/// Returns the phone number.
pub fn phone(result: PlaceResult) -> String {
  result.phone
}

/// Returns the latitude.
pub fn lat(result: PlaceResult) -> Float {
  result.lat
}

/// Returns the longitude.
pub fn lng(result: PlaceResult) -> Float {
  result.lng
}

/// Returns the category name.
pub fn category_name(result: PlaceResult) -> String {
  result.category_name
}

/// Returns the place URL.
pub fn place_url(result: PlaceResult) -> String {
  result.place_url
}

/// Returns the position as a LatLng.
pub fn position(result: PlaceResult) -> LatLng {
  coords.lat_lng(lat: result.lat, lng: result.lng)
}

// --- CategoryCode ---

/// Category codes for KakaoMap place search.
/// Use with `category_search_by` for type-safe category filtering.
pub type CategoryCode {
  /// MT1 - Large mart (대형마트)
  Mart
  /// CS2 - Convenience store (편의점)
  ConvStore
  /// SC4 - School (학교)
  School
  /// AC5 - Academy (학원)
  Academy
  /// PK6 - Parking (주차장)
  Parking
  /// OL7 - Gas station / charging (주유소/충전소)
  GasStation
  /// SW8 - Subway station (지하철역)
  Subway
  /// BK9 - Bank (은행)
  Bank
  /// CT1 - Cultural facility (문화시설)
  Culture
  /// AG2 - Real estate agency (중개업소)
  Brokerage
  /// PO3 - Public institution (공공기관)
  PublicInst
  /// AT4 - Tourist attraction (관광명소)
  Attraction
  /// AD5 - Accommodation (숙박)
  Lodge
  /// FD6 - Restaurant (음식점)
  Restaurant
  /// CE7 - Cafe (카페)
  Cafe
  /// HP8 - Hospital (병원)
  Hospital
  /// PM9 - Pharmacy (약국)
  Pharmacy
}

/// Converts a CategoryCode to its KakaoMap API string.
pub fn category_code_to_string(code: CategoryCode) -> String {
  case code {
    Mart -> "MT1"
    ConvStore -> "CS2"
    School -> "SC4"
    Academy -> "AC5"
    Parking -> "PK6"
    GasStation -> "OL7"
    Subway -> "SW8"
    Bank -> "BK9"
    Culture -> "CT1"
    Brokerage -> "AG2"
    PublicInst -> "PO3"
    Attraction -> "AT4"
    Lodge -> "AD5"
    Restaurant -> "FD6"
    Cafe -> "CE7"
    Hospital -> "HP8"
    Pharmacy -> "PM9"
  }
}

// --- SearchOption ---

/// Options for place search requests.
pub opaque type SearchOption {
  Location(lat: Float, lng: Float)
  Radius(meters: Int)
  Size(count: Int)
  Page(num: Int)
  Sort(sort_str: String)
  CategoryGroupCode(code: String)
}

/// Sets the center location for the search.
pub fn location(pos: LatLng) -> SearchOption {
  Location(lat: coords.lat(pos), lng: coords.lng(pos))
}

/// Sets the search radius in meters.
pub fn radius(meters: Int) -> SearchOption {
  Radius(meters:)
}

/// Sets the number of results per page.
pub fn size(count: Int) -> SearchOption {
  Size(count:)
}

/// Sets the page number.
pub fn page(num: Int) -> SearchOption {
  Page(num:)
}

/// Sets the sort order for results.
pub fn sort(by: SortBy) -> SearchOption {
  Sort(sort_str: status.sort_by_to_string(by))
}

/// Sets the category group code filter (raw string).
pub fn category_group_code(code: String) -> SearchOption {
  CategoryGroupCode(code:)
}

/// Sets the category group code filter (type-safe).
///
/// ```gleam
/// places.keyword_search(keyword: "food", options: [
///   places.category(places.Restaurant),
/// ], handler: GotPlaces)
/// ```
pub fn category(code: CategoryCode) -> SearchOption {
  CategoryGroupCode(code: category_code_to_string(code))
}

// --- Search Functions ---

/// Searches for places by keyword.
pub fn keyword_search(
  keyword keyword: String,
  options options: List(SearchOption),
  handler handler: fn(SearchStatus, List(PlaceResult)) -> msg,
) -> Effect(msg) {
  let #(o_lat, o_lng) = extract_location(options)
  let o_radius = extract_radius(options)
  let o_size = extract_size(options)
  let o_page = extract_page(options)
  let o_sort = extract_sort(options)
  let o_category = extract_category(options)

  use dispatch <- effect.from
  do_keyword_search(
    keyword,
    o_lat,
    o_lng,
    o_radius,
    o_size,
    o_page,
    o_sort,
    o_category,
    fn(status_str, flat) {
      let s = status.parse_status(status_str)
      let results = parse_results(flat)
      dispatch(handler(s, results))
    },
  )
}

/// Searches for places by category (raw string code).
pub fn category_search(
  code code: String,
  options options: List(SearchOption),
  handler handler: fn(SearchStatus, List(PlaceResult)) -> msg,
) -> Effect(msg) {
  let #(o_lat, o_lng) = extract_location(options)
  let o_radius = extract_radius(options)
  let o_size = extract_size(options)
  let o_page = extract_page(options)
  let o_sort = extract_sort(options)

  use dispatch <- effect.from
  do_category_search(
    code,
    o_lat,
    o_lng,
    o_radius,
    o_size,
    o_page,
    o_sort,
    fn(status_str, flat) {
      let s = status.parse_status(status_str)
      let results = parse_results(flat)
      dispatch(handler(s, results))
    },
  )
}

/// Searches for places by category (type-safe).
///
/// ```gleam
/// places.category_search_by(
///   category: places.Cafe,
///   options: [places.location(coords.seoul()), places.radius(1000)],
///   handler: GotCafes,
/// )
/// ```
pub fn category_search_by(
  category category: CategoryCode,
  options options: List(SearchOption),
  handler handler: fn(SearchStatus, List(PlaceResult)) -> msg,
) -> Effect(msg) {
  category_search(code: category_code_to_string(category), options:, handler:)
}

// --- Internal Helpers ---

fn parse_results(flat: List(String)) -> List(PlaceResult) {
  parse_results_loop(flat, [])
}

fn parse_results_loop(
  flat: List(String),
  acc: List(PlaceResult),
) -> List(PlaceResult) {
  case flat {
    [
      id_val,
      name,
      addr,
      road_addr,
      phone_val,
      lat_str,
      lng_str,
      cat,
      url,
      ..rest
    ] -> {
      let lat_val = float.parse(lat_str) |> result.unwrap(0.0)
      let lng_val = float.parse(lng_str) |> result.unwrap(0.0)
      let r =
        PlaceResult(
          id: id_val,
          place_name: name,
          address_name: addr,
          road_address_name: road_addr,
          phone: phone_val,
          lat: lat_val,
          lng: lng_val,
          category_name: cat,
          place_url: url,
        )
      parse_results_loop(rest, [r, ..acc])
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

fn extract_location(options: List(SearchOption)) -> #(Float, Float) {
  case options {
    [] -> #(-1.0, -1.0)
    [Location(lat, lng), ..] -> #(lat, lng)
    [_, ..rest] -> extract_location(rest)
  }
}

fn extract_radius(options: List(SearchOption)) -> Int {
  case options {
    [] -> -1
    [Radius(m), ..] -> m
    [_, ..rest] -> extract_radius(rest)
  }
}

fn extract_size(options: List(SearchOption)) -> Int {
  case options {
    [] -> -1
    [Size(c), ..] -> c
    [_, ..rest] -> extract_size(rest)
  }
}

fn extract_page(options: List(SearchOption)) -> Int {
  case options {
    [] -> -1
    [Page(n), ..] -> n
    [_, ..rest] -> extract_page(rest)
  }
}

fn extract_sort(options: List(SearchOption)) -> String {
  case options {
    [] -> ""
    [Sort(s), ..] -> s
    [_, ..rest] -> extract_sort(rest)
  }
}

fn extract_category(options: List(SearchOption)) -> String {
  case options {
    [] -> ""
    [CategoryGroupCode(c), ..] -> c
    [_, ..rest] -> extract_category(rest)
  }
}

// --- FFI Bindings ---

@external(javascript, "../../lustre_kakaomap_ffi.mjs", "do_keyword_search")
fn do_keyword_search(
  keyword: String,
  lat: Float,
  lng: Float,
  radius: Int,
  size: Int,
  page: Int,
  sort: String,
  category: String,
  callback: fn(String, List(String)) -> Nil,
) -> Nil

@external(javascript, "../../lustre_kakaomap_ffi.mjs", "do_category_search")
fn do_category_search(
  code: String,
  lat: Float,
  lng: Float,
  radius: Int,
  size: Int,
  page: Int,
  sort: String,
  callback: fn(String, List(String)) -> Nil,
) -> Nil
