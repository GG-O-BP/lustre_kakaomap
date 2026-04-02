# lustre_kakaomap

[![Package Version](https://img.shields.io/hexpm/v/lustre_kakaomap)](https://hex.pm/packages/lustre_kakaomap)
[![Hex Docs](https://img.shields.io/badge/hex-docs-ffaff3)](https://hexdocs.pm/lustre_kakaomap/)

[Gleam](https://gleam.run/) / [Lustre](https://hexdocs.pm/lustre/) 애플리케이션을 위한 선언적 [카카오맵](https://apis.map.kakao.com/) 래퍼 라이브러리.

```sh
gleam add lustre_kakaomap@1
```

## 시작하기

### 1. 카카오맵 SDK 로드

HTML 파일에 카카오맵 JavaScript SDK 스크립트를 추가합니다.
API 키는 [카카오 개발자사이트](https://developers.kakao.com)에서 발급받으세요.

```html
<script src="//dapi.kakao.com/v2/maps/sdk.js?appkey=발급받은_APP_KEY"></script>
```

서비스(장소 검색, 주소 변환)나 클러스터러를 사용하려면 라이브러리를 함께 로드합니다:

```html
<script src="//dapi.kakao.com/v2/maps/sdk.js?appkey=APP_KEY&libraries=services,clusterer,drawing"></script>
```

### 2. Lustre 앱에서 사용

```gleam
import lustre/attribute
import lustre/effect
import lustre/element/html
import lustre_kakaomap as kakao
import lustre_kakaomap/coords
import lustre_kakaomap/events
import lustre_kakaomap/marker

type Msg {
  MapClicked(coords.LatLng)
  MapIdle
}

// View — 지도 컨테이너 렌더링
fn view(model) {
  html.div([], [
    kakao.map(id: "mymap", attributes: [
      attribute.style([#("width", "100%"), #("height", "400px")]),
    ]),
  ])
}

// Init — 지도 초기화 + 이벤트 구독
fn init(_) {
  #(model, effect.batch([
    kakao.init(id: "mymap", options: [
      kakao.center(coords.seoul()),
      kakao.level(3),
    ]),
    events.on_click(id: "mymap", handler: MapClicked),
    events.on_idle(id: "mymap", handler: fn() { MapIdle }),
  ]))
}

// Update — 클릭 시 마커 추가
fn update(model, msg) {
  case msg {
    MapClicked(pos) -> #(
      model,
      marker.add(id: "mymap", marker_id: "m1", options: [
        marker.position(pos),
        marker.title("클릭!"),
      ]),
    )
    MapIdle -> #(model, effect.none())
  }
}
```

## 모듈 목록

### 핵심 (Stage 1)

| 모듈 | 설명 |
|---|---|
| `lustre_kakaomap` | 지도 초기화, 뷰 렌더링, 지도 제어 (center, zoom, pan, bounds) |
| `lustre_kakaomap/coords` | LatLng, LatLngBounds, Point, Size + 한국 도시 프리셋 + Haversine 거리 계산 |
| `lustre_kakaomap/types` | MapTypeId, ControlPosition, StrokeStyle 열거형 |
| `lustre_kakaomap/events` | 지도, 마커, 도형 이벤트 구독 |
| `lustre_kakaomap/marker` | 마커 오버레이 + 선언적 마커 동기화 (`marker.sync`) |
| `lustre_kakaomap/info_window` | 인포윈도우 팝업 |
| `lustre_kakaomap/custom_overlay` | HTML 기반 커스텀 오버레이 |

### 도형 (Stage 2)

| 모듈 | 설명 |
|---|---|
| `lustre_kakaomap/polyline` | 폴리라인 (파이프라인 API) |
| `lustre_kakaomap/polygon` | 다각형 |
| `lustre_kakaomap/circle` | 원 |
| `lustre_kakaomap/ellipse` | 타원 |
| `lustre_kakaomap/rectangle` | 사각형 |

### 고급 기능 (Stage 3)

| 모듈 | 설명 | 필요 라이브러리 |
|---|---|---|
| `lustre_kakaomap/roadview` | 로드뷰 (스트리트뷰) | 기본 SDK |
| `lustre_kakaomap/services/places` | 장소 검색 (키워드, 카테고리) | `services` |
| `lustre_kakaomap/services/geocoder` | 주소↔좌표 변환 | `services` |
| `lustre_kakaomap/clusterer` | 마커 클러스터링 | `clusterer` |

### 유틸리티 (Stage 4)

| 모듈 | 설명 | 필요 라이브러리 |
|---|---|---|
| `lustre_kakaomap/static_map` | 정적 지도 (비인터랙티브 이미지) | 기본 SDK |
| `lustre_kakaomap/drawing` | 그리기 도구 (DrawingManager) | `drawing` |
| `lustre_kakaomap/geojson` | GeoJSON 좌표 변환 헬퍼 (순수 Gleam, FFI 불필요) | 없음 |
| `lustre_kakaomap/url` | 카카오맵 URL 빌더 (순수 Gleam, FFI 불필요) | 없음 |

## 파이프라인 친화적 도형 API

```gleam
import lustre_kakaomap/polyline
import lustre_kakaomap/coords
import lustre_kakaomap/types

polyline.from([coords.seoul(), coords.busan()])
|> polyline.color("#FF0000")
|> polyline.weight(3)
|> polyline.style(types.Dash)
|> polyline.draw(id: "mymap", shape_id: "route")
```

## 거리 계산

```gleam
import lustre_kakaomap/coords

// 서울↔부산 직선거리 (Haversine 공식, 미터 단위)
let distance = coords.distance(from: coords.seoul(), to: coords.busan())
// 약 325,000.0 (325km)
```

## 선언적 마커 동기화

```gleam
import lustre_kakaomap/marker
import lustre_kakaomap/coords

// 모델의 마커 리스트와 지도를 자동 동기화
// 새 마커 추가, 사라진 마커 제거, 변경된 마커 업데이트를 자동 처리
marker.sync(id: "mymap", markers: [
  #("seoul", coords.seoul(), "서울시청"),
  #("busan", coords.busan(), "부산역"),
])
```

## GeoJSON 좌표 변환

```gleam
import lustre_kakaomap/geojson
import lustre_kakaomap/polyline

// GeoJSON은 [경도, 위도] 순서 — 이 모듈이 자동으로 LatLng(위도, 경도)로 변환
let path = geojson.line_coords([
  #(126.978, 37.566),   // 서울 (경도, 위도)
  #(129.042, 35.114),   // 부산
])

// 바로 폴리라인으로 그리기
geojson.draw_line_string(path,
  id: "mymap", shape_id: "route",
  options: [polyline.stroke_color("#FF0000")],
)
```

## URL 빌더 (FFI 불필요)

```gleam
import lustre_kakaomap/url
import lustre_kakaomap/coords

// 지도 바로가기 링크
url.map_link_named(name: "서울시청", position: coords.seoul())
// -> "https://map.kakao.com/link/map/서울시청,37.5665,126.978"

// 자동차 경로 링크
let from = url.named_location(name: "서울역", position: coords.seoul())
let to = url.named_location(name: "부산역", position: coords.busan())
url.route_by(mode: url.Car, from:, to:)

// 지하철 경로
url.subway_route(region: url.SeoulSubway, from: "판교역", to: "강남역")

// 검색 결과
url.search(query: "강남 카페")
```

## 한국 도시 좌표 프리셋

```gleam
coords.seoul()      // 서울시청
coords.busan()      // 부산역
coords.daegu()      // 대구역
coords.incheon()    // 인천시청
coords.gwangju()    // 광주역
coords.daejeon()    // 대전역
coords.ulsan()      // 울산시청
coords.sejong()     // 세종정부청사
coords.jeju()       // 제주시청
coords.pangyo()     // 판교 카카오 본사
```

## 장소 검색

```gleam
import lustre_kakaomap/services/places

// 키워드 검색 (SDK에 &libraries=services 필요)
places.keyword_search(
  keyword: "강남 맛집",
  options: [places.size(15), places.sort(status.Accuracy)],
  handler: fn(search_status, results) { GotPlaces(search_status, results) },
)
```

## 주소↔좌표 변환

```gleam
import lustre_kakaomap/services/geocoder

// 주소 → 좌표
geocoder.address_search(
  address: "서울시 강남구 역삼동",
  handler: fn(status, results) { GotAddress(status, results) },
)

// 좌표 → 주소
geocoder.coord2_address(
  pos: coords.seoul(),
  handler: fn(status, addr, road_addr) { GotReverseGeocode(status, addr, road_addr) },
)
```

## 마커 클러스터링

```gleam
import lustre_kakaomap/clusterer

// 클러스터러 초기화 (SDK에 &libraries=clusterer 필요)
clusterer.init(id: "mymap", clusterer_id: "c1", options: [
  clusterer.grid_size(60),
  clusterer.min_cluster_size(2),
])

// 마커를 클러스터러에 추가
clusterer.add_marker(id: "mymap", clusterer_id: "c1", marker_id: "m1")
```

## 로드뷰

```gleam
import lustre_kakaomap/roadview

// 로드뷰 초기화
roadview.init(id: "rv", options: [
  roadview.init_pan(0.0),
  roadview.init_tilt(0.0),
])

// 가장 가까운 파노라마 찾기
roadview.get_nearest_pano_id(
  position: coords.seoul(),
  radius: 50,
  handler: fn(pano_id) { GotPanoId(pano_id) },
)
```

## 그리기 도구

```gleam
import lustre_kakaomap/drawing

// 그리기 매니저 초기화 (SDK에 &libraries=drawing 필요)
drawing.init(
  map_id: "mymap",
  drawing_id: "draw1",
  modes: [drawing.DrawPolyline, drawing.DrawPolygon, drawing.DrawCircle],
  options: [drawing.stroke_color("#FF0000"), drawing.removable(True)],
)

// 그리기 모드 선택
drawing.select(map_id: "mymap", drawing_id: "draw1", mode: drawing.DrawPolygon)
```

자세한 API 문서는 <https://hexdocs.pm/lustre_kakaomap>에서 확인할 수 있습니다.

## 개발

```sh
gleam deps download   # 의존성 다운로드
gleam build           # 빌드
gleam test            # 테스트 실행
gleam format          # 코드 포맷팅
gleam docs build      # 문서 생성
```

## 라이선스

[MIT](LICENSE)
