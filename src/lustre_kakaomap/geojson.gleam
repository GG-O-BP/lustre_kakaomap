//// GeoJSON coordinate helpers for KakaoMap shapes.
////
//// Converts GeoJSON [longitude, latitude] coordinate pairs to LatLng.
//// GeoJSON uses [lng, lat] order — this module handles the swap automatically.
//// Pure Gleam, no FFI required.

import gleam/list
import lustre/effect.{type Effect}
import lustre_kakaomap/coords.{type LatLng}
import lustre_kakaomap/polygon
import lustre_kakaomap/polyline

/// Converts a GeoJSON [lng, lat] pair to LatLng.
/// GeoJSON uses longitude-first order; LatLng uses latitude-first.
///
/// ```gleam
/// geojson.coord_pair(lng: 126.978, lat: 37.5665)
/// // -> coords.lat_lng(lat: 37.5665, lng: 126.978)
/// ```
pub fn coord_pair(lng lng: Float, lat lat: Float) -> LatLng {
  coords.lat_lng(lat:, lng:)
}

/// Converts a list of GeoJSON [lng, lat] tuples to a LatLng list.
/// Useful for LineString and Polygon ring coordinates.
///
/// ```gleam
/// geojson.line_coords([#(126.978, 37.566), #(129.042, 35.114)])
/// ```
pub fn line_coords(pairs: List(#(Float, Float))) -> List(LatLng) {
  list.map(pairs, fn(pair) { coord_pair(lng: pair.0, lat: pair.1) })
}

/// Draws GeoJSON LineString coordinates as a polyline on the map.
///
/// ```gleam
/// let coords = geojson.line_coords([#(126.978, 37.566), #(129.042, 35.114)])
/// geojson.draw_line_string(coords,
///   id: "map", shape_id: "route",
///   options: [polyline.stroke_color("#FF0000")],
/// )
/// ```
pub fn draw_line_string(
  coordinates coordinates: List(LatLng),
  id id: String,
  shape_id shape_id: String,
  options extra_options: List(polyline.PolylineOption),
) -> Effect(msg) {
  [polyline.path(coordinates), ..extra_options]
  |> polyline.draw(id:, shape_id:)
}

/// Draws GeoJSON Polygon coordinates as a polygon on the map.
/// The first ring is the outer boundary.
///
/// ```gleam
/// let ring = geojson.line_coords([#(127.0, 37.0), #(127.1, 37.0), #(127.05, 37.1), #(127.0, 37.0)])
/// geojson.draw_polygon_ring(ring,
///   id: "map", shape_id: "area",
///   options: [polygon.fill_color("#00FF00"), polygon.fill_opacity(0.3)],
/// )
/// ```
pub fn draw_polygon_ring(
  coordinates coordinates: List(LatLng),
  id id: String,
  shape_id shape_id: String,
  options extra_options: List(polygon.PolygonOption),
) -> Effect(msg) {
  [polygon.path(coordinates), ..extra_options]
  |> polygon.draw(id:, shape_id:)
}
