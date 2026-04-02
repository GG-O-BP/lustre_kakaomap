import gleam/string
import lustre_kakaomap/coords
import lustre_kakaomap/url

pub fn map_link_test() {
  let result = url.map_link(coords.seoul())
  assert string.starts_with(result, "https://map.kakao.com/link/map/")
  assert string.contains(result, "37")
  assert string.contains(result, "126")
}

pub fn map_link_named_test() {
  let result = url.map_link_named(name: "서울시청", position: coords.seoul())
  assert string.starts_with(result, "https://map.kakao.com/link/map/서울시청,")
}

pub fn map_link_by_id_test() {
  let result = url.map_link_by_id(place_id: "18577297")
  assert result == "https://map.kakao.com/link/map/18577297"
}

pub fn route_to_test() {
  let dest = url.named_location(name: "카카오", position: coords.pangyo())
  let result = url.route_to(dest)
  assert string.starts_with(result, "https://map.kakao.com/link/to/카카오,")
}

pub fn route_from_to_test() {
  let from = url.named_location(name: "서울역", position: coords.seoul())
  let to = url.named_location(name: "부산역", position: coords.busan())
  let result = url.route_from_to(from:, to:)
  assert string.contains(result, "/from/서울역,")
  assert string.contains(result, "/to/부산역,")
}

pub fn route_by_car_test() {
  let from = url.named_location(name: "출발", position: coords.seoul())
  let to = url.named_location(name: "도착", position: coords.busan())
  let result = url.route_by(mode: url.Car, from:, to:)
  assert string.contains(result, "/by/car/")
}

pub fn route_by_transit_test() {
  let from = url.named_location(name: "출발", position: coords.seoul())
  let to = url.named_location(name: "도착", position: coords.busan())
  let result = url.route_by(mode: url.Transit, from:, to:)
  assert string.contains(result, "/by/traffic/")
}

pub fn route_by_via_test() {
  let from = url.named_location(name: "출발", position: coords.seoul())
  let via1 = url.named_location(name: "경유", position: coords.daejeon())
  let to = url.named_location(name: "도착", position: coords.busan())
  let result = url.route_by_via(mode: url.Car, from:, via: [via1], to:)
  assert string.contains(result, "/by/car/")
  assert string.contains(result, "경유,")
}

pub fn subway_route_test() {
  let result = url.subway_route(region: url.SeoulSubway, from: "판교역", to: "강남역")
  assert result == "https://map.kakao.com/link/by/subway/seoul/판교역/강남역"
}

pub fn roadview_test() {
  let result = url.roadview(coords.pangyo())
  assert string.starts_with(result, "https://map.kakao.com/link/roadview/")
}

pub fn roadview_by_id_test() {
  let result = url.roadview_by_id(place_id: "18577297")
  assert result == "https://map.kakao.com/link/roadview/18577297"
}

pub fn search_test() {
  let result = url.search(query: "카카오")
  assert result == "https://map.kakao.com/link/search/카카오"
}
