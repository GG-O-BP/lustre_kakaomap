import gleam/float
import gleam/int
import lustre
import lustre/attribute
import lustre/effect
import lustre/element.{type Element}
import lustre/element/html
import lustre_kakaomap as kakao
import lustre_kakaomap/circle
import lustre_kakaomap/coords
import lustre_kakaomap/custom_overlay
import lustre_kakaomap/events
import lustre_kakaomap/info_window
import lustre_kakaomap/marker
import lustre_kakaomap/polyline
import lustre_kakaomap/preset
import lustre_kakaomap/types
import lustre_kakaomap/url

type Model {
  Model(
    click_count: Int,
    last_distance: String,
    info_open: Bool,
    center_str: String,
    level: Int,
    listening: Bool,
  )
}

type Msg {
  MapClicked(coords.LatLng)
  MapIdle
  MarkerClicked(String)
  GotCenter(coords.LatLng)
  GotLevel(Int)
  QueryState
  ToggleListener
}

fn init(_) -> #(Model, effect.Effect(Msg)) {
  #(
    Model(
      click_count: 0,
      last_distance: "",
      info_open: False,
      center_str: "",
      level: 7,
      listening: True,
    ),
    effect.batch([
      // Initialize map using preset system (pipeline API)
      preset.full_control()
        |> preset.with_center(coords.seoul())
        |> preset.with_level(7)
        |> preset.apply(id: "mymap"),
      // Named event listener (can be toggled off)
      events.listen(
        id: "mymap",
        event: "click",
        listener_id: "main_click",
        handler: MapClicked,
      ),
      events.on_idle(id: "mymap", handler: fn() { MapIdle }),
      events.on_marker_click(id: "mymap", marker_id: "seoul", handler: fn() {
        MarkerClicked("seoul")
      }),
      // Markers
      marker.add(id: "mymap", marker_id: "seoul", options: [
        marker.position(coords.seoul()),
        marker.title("Seoul"),
      ]),
      marker.add(id: "mymap", marker_id: "busan", options: [
        marker.position(coords.busan()),
        marker.title("Busan"),
      ]),
      // Route line (pipeline API)
      polyline.from([coords.seoul(), coords.daejeon(), coords.busan()])
        |> polyline.color("#FF4444")
        |> polyline.weight(3)
        |> polyline.style(types.Dash)
        |> polyline.opacity(0.8)
        |> polyline.draw(id: "mymap", shape_id: "route"),
      // Circle (pipeline API)
      circle.from(coords.seoul(), radius: 5000.0)
        |> circle.color("#3366FF")
        |> circle.fill(color: "#CFE7FF", opacity: 0.3)
        |> circle.draw(id: "mymap", shape_id: "seoul_area"),
      // InfoWindow with type-safe content (content_element)
      info_window.open(id: "mymap", info_window_id: "busan_info", options: [
        info_window.content_element(
          html.div([attribute.style("padding", "5px")], [
            element.text("Busan"),
          ]),
        ),
        info_window.position(coords.busan()),
      ]),
      // Custom overlay with type-safe content
      custom_overlay.add(id: "mymap", overlay_id: "pangyo_label", options: [
        custom_overlay.content_element(
          html.div(
            [
              attribute.style("background", "#fff"),
              attribute.style("padding", "3px 8px"),
              attribute.style("border-radius", "4px"),
              attribute.style("border", "1px solid #ccc"),
              attribute.style("font-size", "12px"),
            ],
            [element.text("Kakao HQ")],
          ),
        ),
        custom_overlay.position(coords.pangyo()),
        custom_overlay.y_anchor(1.3),
      ]),
    ]),
  )
}

fn update(model: Model, msg: Msg) -> #(Model, effect.Effect(Msg)) {
  case msg {
    MapClicked(pos) -> {
      let count = model.click_count + 1
      let mid = "click_" <> int.to_string(count)
      let dist = coords.distance(from: coords.seoul(), to: pos)
      let dist_km = float.round(dist /. 1000.0) |> int.to_string
      let bearing_deg = coords.bearing(from: coords.seoul(), to: pos)
      let bearing_str = float.round(bearing_deg) |> int.to_string
      #(
        Model(
          ..model,
          click_count: count,
          last_distance: dist_km <> "km / " <> bearing_str <> "deg from Seoul",
        ),
        marker.add(id: "mymap", marker_id: mid, options: [
          marker.position(pos),
          marker.title("Click #" <> int.to_string(count)),
        ]),
      )
    }
    MarkerClicked(marker_id) -> {
      case model.info_open {
        False -> #(
          Model(..model, info_open: True),
          info_window.open(id: "mymap", info_window_id: "click_info", options: [
            info_window.content_element(
              html.div([attribute.style("padding", "5px")], [
                element.text("Clicked: " <> marker_id),
              ]),
            ),
            info_window.position(coords.seoul()),
            info_window.removable(True),
          ]),
        )
        True -> #(
          Model(..model, info_open: False),
          info_window.close(id: "mymap", info_window_id: "click_info"),
        )
      }
    }
    // Getter demo: query map state
    QueryState -> #(
      model,
      effect.batch([
        kakao.get_center(id: "mymap", handler: GotCenter),
        kakao.get_level(id: "mymap", handler: GotLevel),
      ]),
    )
    GotCenter(pos) -> #(
      Model(..model, center_str: coords.lat_lng_to_string(pos)),
      effect.none(),
    )
    GotLevel(lvl) -> #(Model(..model, level: lvl), effect.none())
    // Event toggle demo
    ToggleListener -> {
      case model.listening {
        True -> #(
          Model(..model, listening: False),
          events.off(id: "mymap", listener_id: "main_click"),
        )
        False -> #(
          Model(..model, listening: True),
          events.listen(
            id: "mymap",
            event: "click",
            listener_id: "main_click",
            handler: MapClicked,
          ),
        )
      }
    }
    MapIdle -> #(model, effect.none())
  }
}

fn view(model: Model) -> Element(Msg) {
  let route_url =
    url.route_by(
      mode: url.Car,
      from: url.named_location(name: "Seoul", position: coords.seoul()),
      to: url.named_location(name: "Busan", position: coords.busan()),
    )

  let mid = coords.midpoint(coords.seoul(), coords.busan())
  let mid_str = coords.lat_lng_to_string(mid)
  let bounds =
    coords.lat_lng_bounds(
      sw: coords.lat_lng(lat: 33.0, lng: 124.0),
      ne: coords.lat_lng(lat: 39.0, lng: 132.0),
    )
  let center = coords.bounds_center(bounds)
  let center_str = coords.lat_lng_to_string(center)

  html.div([], [
    html.h1([], [element.text("lustre_kakaomap Example")]),
    kakao.map(id: "mymap", attributes: [
      attribute.style("width", "100%"),
      attribute.style("height", "500px"),
    ]),
    html.div([attribute.style("margin-top", "12px")], [
      html.p([], [
        element.text(
          "Clicks: "
          <> int.to_string(model.click_count)
          <> " | "
          <> model.last_distance,
        ),
      ]),
      html.p([], [
        element.text(
          "Center: "
          <> model.center_str
          <> " | Level: "
          <> int.to_string(model.level),
        ),
      ]),
      html.p([], [
        element.text("Seoul-Busan midpoint: " <> mid_str),
      ]),
      html.p([], [
        element.text("Korea bounds center: " <> center_str),
      ]),
      html.p([], [
        html.a([attribute.href(route_url), attribute.target("_blank")], [
          element.text("Route: Seoul -> Busan"),
        ]),
        element.text(" | "),
        html.a(
          [
            attribute.href(url.search(query: "cafe near Gangnam")),
            attribute.target("_blank"),
          ],
          [element.text("Search: cafe near Gangnam")],
        ),
        element.text(" | "),
        html.a(
          [
            attribute.href(url.roadview(coords.seoul())),
            attribute.target("_blank"),
          ],
          [element.text("Roadview: Seoul")],
        ),
      ]),
      html.p([], [
        element.text(
          "Click listener: "
          <> case model.listening {
            True -> "ON"
            False -> "OFF"
          },
        ),
      ]),
    ]),
  ])
}

pub fn main() {
  let app = lustre.application(init, update, view)
  let assert Ok(_) = lustre.start(app, "#app", Nil)
  Nil
}
