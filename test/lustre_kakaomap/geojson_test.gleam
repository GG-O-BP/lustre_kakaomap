import lustre_kakaomap/coords
import lustre_kakaomap/geojson

pub fn coord_pair_swaps_order_test() {
  // GeoJSON: [lng, lat] → LatLng(lat, lng)
  let pos = geojson.coord_pair(lng: 126.978, lat: 37.5665)
  assert coords.lat(pos) == 37.5665
  assert coords.lng(pos) == 126.978
}

pub fn line_coords_test() {
  let coords_list =
    geojson.line_coords([#(126.978, 37.566), #(129.042, 35.114)])
  assert case coords_list {
    [a, b] -> {
      coords.lat(a) == 37.566
      && coords.lng(a) == 126.978
      && coords.lat(b) == 35.114
      && coords.lng(b) == 129.042
    }
    _ -> False
  }
}

pub fn line_coords_empty_test() {
  let result = geojson.line_coords([])
  assert result == []
}
