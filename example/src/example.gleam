import gleam/int
import lustre
import lustre/attribute
import lustre/effect
import lustre/element.{type Element}
import lustre/element/html
import lustre_kakaomap as kakao
import lustre_kakaomap/coords
import lustre_kakaomap/events
import lustre_kakaomap/marker
import lustre_kakaomap/polyline
import lustre_kakaomap/types
import lustre_kakaomap/url

type Model {
  Model(click_count: Int, last_distance: String)
}

type Msg {
  MapClicked(coords.LatLng)
  MapIdle
}

fn init(_) -> #(Model, effect.Effect(Msg)) {
  #(
    Model(click_count: 0, last_distance: ""),
    effect.batch([
      kakao.init(id: "mymap", options: [
        kakao.center(coords.seoul()),
        kakao.level(7),
        kakao.draggable(True),
      ]),
      events.on_click(id: "mymap", handler: MapClicked),
      events.on_idle(id: "mymap", handler: fn() { MapIdle }),
      // Add markers for Seoul and Busan
      marker.add(id: "mymap", marker_id: "seoul", options: [
        marker.position(coords.seoul()),
        marker.title("Seoul"),
      ]),
      marker.add(id: "mymap", marker_id: "busan", options: [
        marker.position(coords.busan()),
        marker.title("Busan"),
      ]),
      // Draw a route line
      polyline.from([coords.seoul(), coords.daejeon(), coords.busan()])
        |> polyline.color("#FF4444")
        |> polyline.weight(3)
        |> polyline.style(types.Dash)
        |> polyline.draw(id: "mymap", shape_id: "route"),
    ]),
  )
}

fn update(model: Model, msg: Msg) -> #(Model, effect.Effect(Msg)) {
  case msg {
    MapClicked(pos) -> {
      let count = model.click_count + 1
      let mid = "click_" <> int.to_string(count)
      let dist = coords.distance(from: coords.seoul(), to: pos)
      let dist_km =
        { dist /. 1000.0 }
        |> gleam_float_to_int
        |> int.to_string
      #(
        Model(click_count: count, last_distance: dist_km <> "km from Seoul"),
        marker.add(id: "mymap", marker_id: mid, options: [
          marker.position(pos),
          marker.title("Click #" <> int.to_string(count)),
        ]),
      )
    }
    MapIdle -> #(model, effect.none())
  }
}

fn gleam_float_to_int(f: Float) -> Int {
  let assert Ok(i) = gleam_do_float_to_int(f)
  i
}

@external(javascript, "", "Math.round")
fn gleam_do_float_to_int(f: Float) -> Result(Int, Nil)

fn view(model: Model) -> Element(Msg) {
  let route_url =
    url.route_by(
      mode: url.Car,
      from: url.named_location(name: "Seoul", position: coords.seoul()),
      to: url.named_location(name: "Busan", position: coords.busan()),
    )

  html.div([], [
    html.h1([], [element.text("lustre_kakaomap Example")]),
    kakao.map(id: "mymap", attributes: [
      attribute.style([#("width", "100%"), #("height", "500px")]),
    ]),
    html.p([], [
      element.text(
        "Clicks: "
        <> int.to_string(model.click_count)
        <> " | "
        <> model.last_distance,
      ),
    ]),
    html.p([], [
      html.a([attribute.href(route_url), attribute.target("_blank")], [
        element.text("Open route in KakaoMap (Seoul -> Busan)"),
      ]),
    ]),
    html.p([], [
      element.text("Search: " <> url.search(query: "cafe near Gangnam")),
    ]),
  ])
}

pub fn main() {
  let app = lustre.application(init, update, view)
  let assert Ok(_) = lustre.start(app, "#app", Nil)
  Nil
}
