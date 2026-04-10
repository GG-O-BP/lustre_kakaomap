// lustre_kakaomap FFI — single file for all JS interop
// All KakaoMap SDK access goes through this file only.

import { toList } from "./gleam.mjs";

const _registry = new Map();
const _pending = new Map();
let _kakaoLoaded = false;

// DOM API로 <head>에 스크립트 주입 (React 가상 DOM <script>는 실행 안 됨)
export function inject_script(url) {
  if (typeof document === "undefined") return;
  if (document.querySelector('script[src*="dapi.kakao.com"]')) return;

  // autoload=false 필수 — 비동기 로드 시 document.write 차단됨
  var src = url + (url.includes("?") ? "&" : "?") + "autoload=false";
  var script = document.createElement("script");
  script.type = "text/javascript";
  script.src = src;
  script.onload = () => {
    kakao.maps.load(() => { _kakaoLoaded = true; });
  };
  document.head.appendChild(script);
}

function isKakaoReady() {
  return _kakaoLoaded && typeof kakao !== "undefined" && kakao.maps && kakao.maps.LatLng;
}

function whenKakaoReady(fn) {
  if (isKakaoReady()) {
    fn();
    return;
  }
  let retries = 50;
  const poll = setInterval(() => {
    if (isKakaoReady()) {
      clearInterval(poll);
      fn();
    } else if (--retries <= 0) {
      clearInterval(poll);
      console.warn("[lustre_kakaomap] KakaoMap SDK failed to load. Check your API key and script tag.");
    }
  }, 100);
}

function withMap(id, fn) {
  const entry = _registry.get(id);
  if (entry) {
    fn(entry);
    return;
  }
  const queue = _pending.get(id);
  if (queue) {
    queue.push(fn);
  }
}

// --- Map Lifecycle ---

export function do_create_map(
  id, center_lat, center_lng, level, map_type_id,
  draggable, scrollwheel, disable_dbl_click, disable_dbl_click_zoom,
  tile_animation, keyboard_shortcuts, min_level, max_level
) {
  _pending.set(id, _pending.get(id) || []);

  whenKakaoReady(() => {
    requestAnimationFrame(() => {
      const container = document.getElementById(id);
      if (!container) return;

      const options = {
        center: new kakao.maps.LatLng(center_lat, center_lng),
        level: level,
      };

      if (map_type_id !== "") options.mapTypeId = kakao.maps.MapTypeId[map_type_id];
      if (draggable !== -1) options.draggable = draggable === 1;
      if (scrollwheel !== -1) options.scrollwheel = scrollwheel === 1;
      if (disable_dbl_click !== -1) options.disableDoubleClick = disable_dbl_click === 1;
      if (disable_dbl_click_zoom !== -1) options.disableDoubleClickZoom = disable_dbl_click_zoom === 1;
      if (tile_animation !== -1) options.tileAnimation = tile_animation === 1;
      if (keyboard_shortcuts !== -1) options.keyboardShortcuts = keyboard_shortcuts === 1;

      const map = new kakao.maps.Map(container, options);

      if (min_level !== -1) map.setMinLevel(min_level);
      if (max_level !== -1) map.setMaxLevel(max_level);

      const entry = {
        map,
        markers: new Map(),
        overlays: new Map(),
        shapes: new Map(),
        clusterers: new Map(),
        listeners: [],
      };
      _registry.set(id, entry);

      const queue = _pending.get(id);
      if (queue) {
        for (const fn of queue) fn(entry);
        _pending.delete(id);
      }
    });
  });
}

export function do_destroy_map(id) {
  const entry = _registry.get(id);
  if (!entry) return;

  for (const l of entry.listeners) {
    kakao.maps.event.removeListener(l.target, l.type, l.handler);
  }
  for (const [, m] of entry.markers) m.setMap(null);
  for (const [, o] of entry.overlays) o.setMap(null);
  for (const [, s] of entry.shapes) s.setMap(null);
  for (const [, c] of entry.clusterers) c.clear();

  _registry.delete(id);
  _pending.delete(id);
}

// --- Map Getters ---

export function do_get_center(id, callback) {
  withMap(id, ({ map }) => {
    const c = map.getCenter();
    callback(c.getLat(), c.getLng());
  });
}

export function do_get_level(id, callback) {
  withMap(id, ({ map }) => { callback(map.getLevel()); });
}

export function do_get_bounds(id, callback) {
  withMap(id, ({ map }) => {
    const b = map.getBounds();
    const sw = b.getSouthWest();
    const ne = b.getNorthEast();
    callback(sw.getLat(), sw.getLng(), ne.getLat(), ne.getLng());
  });
}

export function do_get_map_type(id, callback) {
  withMap(id, ({ map }) => {
    const tid = map.getMapTypeId();
    let str = "ROADMAP";
    if (tid === kakao.maps.MapTypeId.SKYVIEW) str = "SKYVIEW";
    else if (tid === kakao.maps.MapTypeId.HYBRID) str = "HYBRID";
    callback(str);
  });
}

// --- Map Controls ---

export function do_set_center(id, lat, lng) {
  withMap(id, ({ map }) => map.setCenter(new kakao.maps.LatLng(lat, lng)));
}

export function do_pan_to(id, lat, lng) {
  withMap(id, ({ map }) => map.panTo(new kakao.maps.LatLng(lat, lng)));
}

export function do_pan_by(id, dx, dy) {
  withMap(id, ({ map }) => map.panBy(dx, dy));
}

export function do_jump(id, lat, lng, level) {
  withMap(id, ({ map }) => map.jump(new kakao.maps.LatLng(lat, lng), level));
}

export function do_set_level(id, level) {
  withMap(id, ({ map }) => map.setLevel(level));
}

export function do_set_bounds(id, sw_lat, sw_lng, ne_lat, ne_lng) {
  withMap(id, ({ map }) => {
    const bounds = new kakao.maps.LatLngBounds(
      new kakao.maps.LatLng(sw_lat, sw_lng),
      new kakao.maps.LatLng(ne_lat, ne_lng)
    );
    map.setBounds(bounds);
  });
}

export function do_set_map_type(id, type_str) {
  withMap(id, ({ map }) => map.setMapTypeId(kakao.maps.MapTypeId[type_str]));
}

export function do_add_overlay_map_type(id, type_str) {
  withMap(id, ({ map }) => map.addOverlayMapTypeId(kakao.maps.MapTypeId[type_str]));
}

export function do_remove_overlay_map_type(id, type_str) {
  withMap(id, ({ map }) => map.removeOverlayMapTypeId(kakao.maps.MapTypeId[type_str]));
}

export function do_add_control(id, control_type, position_str) {
  withMap(id, ({ map }) => {
    const control = control_type === "MapTypeControl"
      ? new kakao.maps.MapTypeControl()
      : new kakao.maps.ZoomControl();
    map.addControl(control, kakao.maps.ControlPosition[position_str]);
  });
}

export function do_set_draggable(id, enabled) {
  withMap(id, ({ map }) => map.setDraggable(enabled));
}

export function do_set_zoomable(id, enabled) {
  withMap(id, ({ map }) => map.setZoomable(enabled));
}

export function do_relayout(id) {
  withMap(id, ({ map }) => map.relayout());
}

// --- Event Listeners ---

export function do_add_map_mouse_listener(id, event_name, callback) {
  withMap(id, (entry) => {
    const handler = function(e) {
      if (e && e.latLng) {
        callback(e.latLng.getLat(), e.latLng.getLng());
      }
    };
    kakao.maps.event.addListener(entry.map, event_name, handler);
    entry.listeners.push({ target: entry.map, type: event_name, handler });
  });
}

export function do_add_map_listener(id, event_name, callback) {
  withMap(id, (entry) => {
    const handler = function() { callback(); };
    kakao.maps.event.addListener(entry.map, event_name, handler);
    entry.listeners.push({ target: entry.map, type: event_name, handler });
  });
}

// --- Named Listeners (with unsubscribe support) ---

export function do_add_named_map_mouse_listener(id, listener_id, event_name, callback) {
  withMap(id, (entry) => {
    if (!entry.named_listeners) entry.named_listeners = new Map();
    const existing = entry.named_listeners.get(listener_id);
    if (existing) {
      kakao.maps.event.removeListener(existing.target, existing.type, existing.handler);
      entry.listeners = entry.listeners.filter(l => l !== existing);
    }
    const handler = function(e) {
      if (e && e.latLng) callback(e.latLng.getLat(), e.latLng.getLng());
    };
    kakao.maps.event.addListener(entry.map, event_name, handler);
    const record = { target: entry.map, type: event_name, handler };
    entry.named_listeners.set(listener_id, record);
    entry.listeners.push(record);
  });
}

export function do_add_named_map_listener(id, listener_id, event_name, callback) {
  withMap(id, (entry) => {
    if (!entry.named_listeners) entry.named_listeners = new Map();
    const existing = entry.named_listeners.get(listener_id);
    if (existing) {
      kakao.maps.event.removeListener(existing.target, existing.type, existing.handler);
      entry.listeners = entry.listeners.filter(l => l !== existing);
    }
    const handler = function() { callback(); };
    kakao.maps.event.addListener(entry.map, event_name, handler);
    const record = { target: entry.map, type: event_name, handler };
    entry.named_listeners.set(listener_id, record);
    entry.listeners.push(record);
  });
}

export function do_remove_named_listener(id, listener_id) {
  withMap(id, (entry) => {
    if (!entry.named_listeners) return;
    const record = entry.named_listeners.get(listener_id);
    if (record) {
      kakao.maps.event.removeListener(record.target, record.type, record.handler);
      entry.named_listeners.delete(listener_id);
      entry.listeners = entry.listeners.filter(l => l !== record);
    }
  });
}

export function do_remove_all_named_listeners(id) {
  withMap(id, (entry) => {
    if (!entry.named_listeners) return;
    for (const [, record] of entry.named_listeners) {
      kakao.maps.event.removeListener(record.target, record.type, record.handler);
      entry.listeners = entry.listeners.filter(l => l !== record);
    }
    entry.named_listeners.clear();
  });
}

export function do_add_marker_listener(id, marker_id, event_name, callback) {
  withMap(id, (entry) => {
    const marker = entry.markers.get(marker_id);
    if (!marker) { console.warn(`[lustre_kakaomap] Marker ${marker_id} not found`); return; }
    const handler = function() { callback(); };
    kakao.maps.event.addListener(marker, event_name, handler);
    entry.listeners.push({ target: marker, type: event_name, handler });
  });
}

export function do_add_marker_position_listener(id, marker_id, event_name, callback) {
  withMap(id, (entry) => {
    const marker = entry.markers.get(marker_id);
    if (!marker) { console.warn(`[lustre_kakaomap] Marker ${marker_id} not found`); return; }
    const handler = function() {
      const pos = marker.getPosition();
      callback(pos.getLat(), pos.getLng());
    };
    kakao.maps.event.addListener(marker, event_name, handler);
    entry.listeners.push({ target: marker, type: event_name, handler });
  });
}

export function do_add_shape_mouse_listener(id, shape_id, event_name, callback) {
  withMap(id, (entry) => {
    const shape = entry.shapes.get(shape_id);
    if (!shape) { console.warn(`[lustre_kakaomap] Shape ${shape_id} not found`); return; }
    const handler = function(e) {
      if (e && e.latLng) {
        callback(e.latLng.getLat(), e.latLng.getLng());
      }
    };
    kakao.maps.event.addListener(shape, event_name, handler);
    entry.listeners.push({ target: shape, type: event_name, handler });
  });
}

// --- Marker ---

export function do_add_marker(
  id, marker_id, lat, lng, title, draggable, clickable,
  z_index, opacity, image_src, image_w, image_h, offset_x, offset_y
) {
  withMap(id, (entry) => {
    const options = {
      map: entry.map,
      position: new kakao.maps.LatLng(lat, lng),
    };
    if (title !== "") options.title = title;
    if (draggable !== -1) options.draggable = draggable === 1;
    if (clickable !== -1) options.clickable = clickable === 1;
    if (z_index !== -1) options.zIndex = z_index;
    if (opacity >= 0) options.opacity = opacity;
    if (image_src !== "") {
      const size = new kakao.maps.Size(image_w, image_h);
      if (offset_x >= 0 && offset_y >= 0) {
        options.image = new kakao.maps.MarkerImage(
          image_src, size, { offset: new kakao.maps.Point(offset_x, offset_y) }
        );
      } else {
        options.image = new kakao.maps.MarkerImage(image_src, size);
      }
    }
    const marker = new kakao.maps.Marker(options);
    entry.markers.set(marker_id, marker);
  });
}

export function do_remove_marker(id, marker_id) {
  withMap(id, (entry) => {
    const marker = entry.markers.get(marker_id);
    if (marker) {
      marker.setMap(null);
      entry.markers.delete(marker_id);
    }
  });
}

export function do_clear_markers(id) {
  withMap(id, (entry) => {
    for (const [, marker] of entry.markers) marker.setMap(null);
    entry.markers.clear();
  });
}

export function do_set_marker_position(id, marker_id, lat, lng) {
  withMap(id, (entry) => {
    const marker = entry.markers.get(marker_id);
    if (marker) marker.setPosition(new kakao.maps.LatLng(lat, lng));
  });
}

export function do_set_marker_visible(id, marker_id, visible) {
  withMap(id, (entry) => {
    const marker = entry.markers.get(marker_id);
    if (marker) marker.setVisible(visible);
  });
}

export function do_set_marker_title(id, marker_id, title) {
  withMap(id, (entry) => {
    const marker = entry.markers.get(marker_id);
    if (marker) marker.setTitle(title);
  });
}

export function do_set_marker_draggable(id, marker_id, draggable) {
  withMap(id, (entry) => {
    const marker = entry.markers.get(marker_id);
    if (marker) marker.setDraggable(draggable);
  });
}

export function do_set_marker_opacity(id, marker_id, opacity) {
  withMap(id, (entry) => {
    const marker = entry.markers.get(marker_id);
    if (marker) marker.setOpacity(opacity);
  });
}

// --- InfoWindow ---

export function do_open_info_window(id, iw_id, content, lat, lng, disable_auto_pan, removable, z_index) {
  withMap(id, (entry) => {
    const options = { content };
    if (lat !== -1.0 && lng !== -1.0) options.position = new kakao.maps.LatLng(lat, lng);
    if (disable_auto_pan !== -1) options.disableAutoPan = disable_auto_pan === 1;
    if (removable !== -1) options.removable = removable === 1;
    if (z_index !== -1) options.zIndex = z_index;
    const iw = new kakao.maps.InfoWindow(options);
    iw.open(entry.map);
    entry.overlays.set(iw_id, iw);
  });
}

export function do_open_info_window_on_marker(id, iw_id, marker_id, content, disable_auto_pan, removable, z_index) {
  withMap(id, (entry) => {
    const marker = entry.markers.get(marker_id);
    if (!marker) { console.warn(`[lustre_kakaomap] Marker ${marker_id} not found`); return; }
    const options = { content };
    if (disable_auto_pan !== -1) options.disableAutoPan = disable_auto_pan === 1;
    if (removable !== -1) options.removable = removable === 1;
    if (z_index !== -1) options.zIndex = z_index;
    const iw = new kakao.maps.InfoWindow(options);
    iw.open(entry.map, marker);
    entry.overlays.set(iw_id, iw);
  });
}

export function do_close_info_window(id, iw_id) {
  withMap(id, (entry) => {
    const iw = entry.overlays.get(iw_id);
    if (iw) {
      iw.close();
      entry.overlays.delete(iw_id);
    }
  });
}

export function do_set_info_window_content(id, iw_id, content) {
  withMap(id, (entry) => {
    const iw = entry.overlays.get(iw_id);
    if (iw) iw.setContent(content);
  });
}

export function do_set_info_window_position(id, iw_id, lat, lng) {
  withMap(id, (entry) => {
    const iw = entry.overlays.get(iw_id);
    if (iw) iw.setPosition(new kakao.maps.LatLng(lat, lng));
  });
}

// --- CustomOverlay ---

export function do_add_custom_overlay(id, overlay_id, content, lat, lng, clickable, x_anchor, y_anchor, z_index) {
  withMap(id, (entry) => {
    const options = {
      map: entry.map,
      content,
      position: new kakao.maps.LatLng(lat, lng),
    };
    if (clickable !== -1) options.clickable = clickable === 1;
    if (x_anchor >= 0.0) options.xAnchor = x_anchor;
    if (y_anchor >= 0.0) options.yAnchor = y_anchor;
    if (z_index !== -1) options.zIndex = z_index;
    const overlay = new kakao.maps.CustomOverlay(options);
    entry.overlays.set(overlay_id, overlay);
  });
}

export function do_remove_custom_overlay(id, overlay_id) {
  withMap(id, (entry) => {
    const overlay = entry.overlays.get(overlay_id);
    if (overlay) {
      overlay.setMap(null);
      entry.overlays.delete(overlay_id);
    }
  });
}

export function do_set_custom_overlay_content(id, overlay_id, content) {
  withMap(id, (entry) => {
    const overlay = entry.overlays.get(overlay_id);
    if (overlay) overlay.setContent(content);
  });
}

export function do_set_custom_overlay_position(id, overlay_id, lat, lng) {
  withMap(id, (entry) => {
    const overlay = entry.overlays.get(overlay_id);
    if (overlay) overlay.setPosition(new kakao.maps.LatLng(lat, lng));
  });
}

export function do_set_custom_overlay_visible(id, overlay_id, visible) {
  withMap(id, (entry) => {
    const overlay = entry.overlays.get(overlay_id);
    if (overlay) overlay.setVisible(visible);
  });
}

// --- Shapes (Polyline, Polygon, Circle, Ellipse, Rectangle) ---

function flatToPath(flat) {
  const path = [];
  for (let i = 0; i < flat.length; i += 2) {
    path.push(new kakao.maps.LatLng(flat[i], flat[i + 1]));
  }
  return path;
}

export function do_add_polyline(id, shape_id, path_flat, stroke_weight, stroke_color, stroke_opacity, stroke_style, end_arrow, z_index) {
  withMap(id, (entry) => {
    const options = { map: entry.map, path: flatToPath(path_flat) };
    if (stroke_weight !== -1) options.strokeWeight = stroke_weight;
    if (stroke_color !== "") options.strokeColor = stroke_color;
    if (stroke_opacity >= 0.0) options.strokeOpacity = stroke_opacity;
    if (stroke_style !== "") options.strokeStyle = stroke_style;
    if (end_arrow !== -1) options.endArrow = end_arrow === 1;
    if (z_index !== -1) options.zIndex = z_index;
    const shape = new kakao.maps.Polyline(options);
    entry.shapes.set(shape_id, shape);
  });
}

export function do_add_polygon(id, shape_id, path_flat, stroke_weight, stroke_color, stroke_opacity, stroke_style, fill_color, fill_opacity, z_index) {
  withMap(id, (entry) => {
    const options = { map: entry.map, path: flatToPath(path_flat) };
    if (stroke_weight !== -1) options.strokeWeight = stroke_weight;
    if (stroke_color !== "") options.strokeColor = stroke_color;
    if (stroke_opacity >= 0.0) options.strokeOpacity = stroke_opacity;
    if (stroke_style !== "") options.strokeStyle = stroke_style;
    if (fill_color !== "") options.fillColor = fill_color;
    if (fill_opacity >= 0.0) options.fillOpacity = fill_opacity;
    if (z_index !== -1) options.zIndex = z_index;
    const shape = new kakao.maps.Polygon(options);
    entry.shapes.set(shape_id, shape);
  });
}

export function do_add_circle(id, shape_id, lat, lng, radius, stroke_weight, stroke_color, stroke_opacity, stroke_style, fill_color, fill_opacity, z_index) {
  withMap(id, (entry) => {
    const options = {
      map: entry.map,
      center: new kakao.maps.LatLng(lat, lng),
      radius,
    };
    if (stroke_weight !== -1) options.strokeWeight = stroke_weight;
    if (stroke_color !== "") options.strokeColor = stroke_color;
    if (stroke_opacity >= 0.0) options.strokeOpacity = stroke_opacity;
    if (stroke_style !== "") options.strokeStyle = stroke_style;
    if (fill_color !== "") options.fillColor = fill_color;
    if (fill_opacity >= 0.0) options.fillOpacity = fill_opacity;
    if (z_index !== -1) options.zIndex = z_index;
    const shape = new kakao.maps.Circle(options);
    entry.shapes.set(shape_id, shape);
  });
}

export function do_add_ellipse(id, shape_id, lat, lng, rx, ry, stroke_weight, stroke_color, stroke_opacity, stroke_style, fill_color, fill_opacity, z_index) {
  withMap(id, (entry) => {
    const options = {
      map: entry.map,
      center: new kakao.maps.LatLng(lat, lng),
      rx, ry,
    };
    if (stroke_weight !== -1) options.strokeWeight = stroke_weight;
    if (stroke_color !== "") options.strokeColor = stroke_color;
    if (stroke_opacity >= 0.0) options.strokeOpacity = stroke_opacity;
    if (stroke_style !== "") options.strokeStyle = stroke_style;
    if (fill_color !== "") options.fillColor = fill_color;
    if (fill_opacity >= 0.0) options.fillOpacity = fill_opacity;
    if (z_index !== -1) options.zIndex = z_index;
    const shape = new kakao.maps.Ellipse(options);
    entry.shapes.set(shape_id, shape);
  });
}

export function do_add_rectangle(id, shape_id, sw_lat, sw_lng, ne_lat, ne_lng, stroke_weight, stroke_color, stroke_opacity, stroke_style, fill_color, fill_opacity, z_index) {
  withMap(id, (entry) => {
    const options = {
      map: entry.map,
      bounds: new kakao.maps.LatLngBounds(
        new kakao.maps.LatLng(sw_lat, sw_lng),
        new kakao.maps.LatLng(ne_lat, ne_lng)
      ),
    };
    if (stroke_weight !== -1) options.strokeWeight = stroke_weight;
    if (stroke_color !== "") options.strokeColor = stroke_color;
    if (stroke_opacity >= 0.0) options.strokeOpacity = stroke_opacity;
    if (stroke_style !== "") options.strokeStyle = stroke_style;
    if (fill_color !== "") options.fillColor = fill_color;
    if (fill_opacity >= 0.0) options.fillOpacity = fill_opacity;
    if (z_index !== -1) options.zIndex = z_index;
    const shape = new kakao.maps.Rectangle(options);
    entry.shapes.set(shape_id, shape);
  });
}

export function do_remove_shape(id, shape_id) {
  withMap(id, (entry) => {
    const shape = entry.shapes.get(shape_id);
    if (shape) {
      shape.setMap(null);
      entry.shapes.delete(shape_id);
    }
  });
}

export function do_clear_shapes(id) {
  withMap(id, (entry) => {
    for (const [, s] of entry.shapes) s.setMap(null);
    entry.shapes.clear();
  });
}

export function do_set_polyline_path(id, shape_id, path_flat) {
  withMap(id, (entry) => {
    const shape = entry.shapes.get(shape_id);
    if (shape) shape.setPath(flatToPath(path_flat));
  });
}

export function do_set_polygon_path(id, shape_id, path_flat) {
  withMap(id, (entry) => {
    const shape = entry.shapes.get(shape_id);
    if (shape) shape.setPath(flatToPath(path_flat));
  });
}

export function do_set_circle_position(id, shape_id, lat, lng) {
  withMap(id, (entry) => {
    const shape = entry.shapes.get(shape_id);
    if (shape) shape.setPosition(new kakao.maps.LatLng(lat, lng));
  });
}

export function do_set_circle_radius(id, shape_id, radius) {
  withMap(id, (entry) => {
    const shape = entry.shapes.get(shape_id);
    if (shape) shape.setRadius(radius);
  });
}

export function do_set_ellipse_position(id, shape_id, lat, lng) {
  withMap(id, (entry) => {
    const shape = entry.shapes.get(shape_id);
    if (shape) shape.setPosition(new kakao.maps.LatLng(lat, lng));
  });
}

export function do_set_ellipse_radius(id, shape_id, rx, ry) {
  withMap(id, (entry) => {
    const shape = entry.shapes.get(shape_id);
    if (shape) shape.setRadius(rx, ry);
  });
}

export function do_set_rectangle_bounds(id, shape_id, sw_lat, sw_lng, ne_lat, ne_lng) {
  withMap(id, (entry) => {
    const shape = entry.shapes.get(shape_id);
    if (shape) {
      shape.setBounds(new kakao.maps.LatLngBounds(
        new kakao.maps.LatLng(sw_lat, sw_lng),
        new kakao.maps.LatLng(ne_lat, ne_lng)
      ));
    }
  });
}

// --- Roadview ---

const _rv_registry = new Map();
const _rv_pending = new Map();

function withRoadview(id, fn) {
  const entry = _rv_registry.get(id);
  if (entry) {
    fn(entry);
    return;
  }
  const queue = _rv_pending.get(id);
  if (queue) {
    queue.push(fn);
  }
}

export function do_get_rv_pano_id(id, callback) {
  withRoadview(id, ({ rv }) => { callback(rv.getPanoId()); });
}

export function do_get_rv_viewpoint(id, callback) {
  withRoadview(id, ({ rv }) => {
    const vp = rv.getViewpoint();
    callback(vp.pan, vp.tilt, vp.zoom);
  });
}

export function do_get_rv_position(id, callback) {
  withRoadview(id, ({ rv }) => {
    const pos = rv.getPosition();
    callback(pos.getLat(), pos.getLng());
  });
}

export function do_create_roadview(id, pano_id, pan, tilt, zoom) {
  requestAnimationFrame(() => {
    const container = document.getElementById(id);
    if (!container) {
      console.warn(`[lustre_kakaomap] Element #${id} not found`);
      return;
    }

    const options = {};
    if (pano_id !== -1) options.panoId = pano_id;
    if (pan >= 0.0) options.pan = pan;
    if (tilt >= 0.0) options.tilt = tilt;
    if (zoom !== -1) options.zoom = zoom;

    const rv = new kakao.maps.Roadview(container, options);

    const entry = {
      rv,
      listeners: [],
    };
    _rv_registry.set(id, entry);

    const queue = _rv_pending.get(id);
    if (queue) {
      for (const fn of queue) fn(entry);
      _rv_pending.delete(id);
    }
  });

  _rv_pending.set(id, _rv_pending.get(id) || []);
}

export function do_destroy_roadview(id) {
  const entry = _rv_registry.get(id);
  if (!entry) return;

  for (const l of entry.listeners) {
    kakao.maps.event.removeListener(l.target, l.type, l.handler);
  }

  _rv_registry.delete(id);
  _rv_pending.delete(id);
}

export function do_set_pano_id(id, pano_id, lat, lng) {
  withRoadview(id, ({ rv }) => {
    rv.setPanoId(pano_id, new kakao.maps.LatLng(lat, lng));
  });
}

export function do_set_viewpoint(id, pan, tilt, zoom) {
  withRoadview(id, ({ rv }) => {
    rv.setViewpoint(new kakao.maps.Viewpoint(pan, tilt, zoom));
  });
}

export function do_relayout_roadview(id) {
  withRoadview(id, ({ rv }) => rv.relayout());
}

export function do_get_nearest_pano_id(lat, lng, radius, callback) {
  const client = new kakao.maps.RoadviewClient();
  const position = new kakao.maps.LatLng(lat, lng);
  client.getNearestPanoId(position, radius, function(panoId) {
    callback(panoId);
  });
}

const _rv_overlays = new Map();

export function do_show_roadview_overlay(map_id) {
  withMap(map_id, (entry) => {
    if (_rv_overlays.has(map_id)) return;
    const overlay = new kakao.maps.RoadviewOverlay();
    overlay.setMap(entry.map);
    _rv_overlays.set(map_id, overlay);
  });
}

export function do_hide_roadview_overlay(map_id) {
  const overlay = _rv_overlays.get(map_id);
  if (overlay) {
    overlay.setMap(null);
    _rv_overlays.delete(map_id);
  }
}

export function do_add_roadview_listener(id, event_name, callback) {
  withRoadview(id, (entry) => {
    const handler = function() { callback(); };
    kakao.maps.event.addListener(entry.rv, event_name, handler);
    entry.listeners.push({ target: entry.rv, type: event_name, handler });
  });
}

// --- Clusterer ---

export function do_create_clusterer(map_id, clusterer_id, grid_size, average_center, min_level, min_cluster_size, disable_click_zoom) {
  withMap(map_id, (entry) => {
    const options = { map: entry.map };
    if (grid_size !== -1) options.gridSize = grid_size;
    if (average_center !== -1) options.averageCenter = average_center === 1;
    if (min_level !== -1) options.minLevel = min_level;
    if (min_cluster_size !== -1) options.minClusterSize = min_cluster_size;
    if (disable_click_zoom !== -1) options.disableClickZoom = disable_click_zoom === 1;
    const clusterer = new kakao.maps.MarkerClusterer(options);
    entry.clusterers.set(clusterer_id, clusterer);
  });
}

export function do_destroy_clusterer(map_id, clusterer_id) {
  withMap(map_id, (entry) => {
    const clusterer = entry.clusterers.get(clusterer_id);
    if (clusterer) {
      clusterer.clear();
      entry.clusterers.delete(clusterer_id);
    }
  });
}

export function do_clusterer_add_marker(map_id, clusterer_id, marker_id) {
  withMap(map_id, (entry) => {
    const clusterer = entry.clusterers.get(clusterer_id);
    const marker = entry.markers.get(marker_id);
    if (!clusterer) { console.warn(`[lustre_kakaomap] Clusterer ${clusterer_id} not found`); return; }
    if (!marker) { console.warn(`[lustre_kakaomap] Marker ${marker_id} not found`); return; }
    clusterer.addMarker(marker);
  });
}

export function do_clusterer_remove_marker(map_id, clusterer_id, marker_id) {
  withMap(map_id, (entry) => {
    const clusterer = entry.clusterers.get(clusterer_id);
    const marker = entry.markers.get(marker_id);
    if (!clusterer) { console.warn(`[lustre_kakaomap] Clusterer ${clusterer_id} not found`); return; }
    if (!marker) { console.warn(`[lustre_kakaomap] Marker ${marker_id} not found`); return; }
    clusterer.removeMarker(marker);
  });
}

export function do_clusterer_clear(map_id, clusterer_id) {
  withMap(map_id, (entry) => {
    const clusterer = entry.clusterers.get(clusterer_id);
    if (clusterer) clusterer.clear();
  });
}

export function do_clusterer_redraw(map_id, clusterer_id) {
  withMap(map_id, (entry) => {
    const clusterer = entry.clusterers.get(clusterer_id);
    if (clusterer) clusterer.redraw();
  });
}

export function do_clusterer_set_grid_size(map_id, clusterer_id, size) {
  withMap(map_id, (entry) => {
    const clusterer = entry.clusterers.get(clusterer_id);
    if (clusterer) clusterer.setGridSize(size);
  });
}

export function do_clusterer_set_min_level(map_id, clusterer_id, level) {
  withMap(map_id, (entry) => {
    const clusterer = entry.clusterers.get(clusterer_id);
    if (clusterer) clusterer.setMinLevel(level);
  });
}

export function do_add_clusterer_click_listener(map_id, clusterer_id, callback) {
  withMap(map_id, (entry) => {
    const clusterer = entry.clusterers.get(clusterer_id);
    if (!clusterer) { console.warn(`[lustre_kakaomap] Clusterer ${clusterer_id} not found`); return; }
    const handler = function(cluster) {
      const center = cluster.getCenter();
      callback(center.getLat(), center.getLng());
    };
    kakao.maps.event.addListener(clusterer, "clusterclick", handler);
    entry.listeners.push({ target: clusterer, type: "clusterclick", handler });
  });
}

export function do_add_clusterer_clustered_listener(map_id, clusterer_id, callback) {
  withMap(map_id, (entry) => {
    const clusterer = entry.clusterers.get(clusterer_id);
    if (!clusterer) { console.warn(`[lustre_kakaomap] Clusterer ${clusterer_id} not found`); return; }
    const handler = function(clusters) {
      callback(clusters.length);
    };
    kakao.maps.event.addListener(clusterer, "clustered", handler);
    entry.listeners.push({ target: clusterer, type: "clustered", handler });
  });
}

export function do_clusterer_set_min_cluster_size(map_id, clusterer_id, size) {
  withMap(map_id, (entry) => {
    const clusterer = entry.clusterers.get(clusterer_id);
    if (clusterer) clusterer.setMinClusterSize(size);
  });
}

export function do_add_clusterer_over_listener(map_id, clusterer_id, callback) {
  withMap(map_id, (entry) => {
    const clusterer = entry.clusterers.get(clusterer_id);
    if (!clusterer) return;
    const handler = function(cluster) {
      const center = cluster.getCenter();
      callback(center.getLat(), center.getLng());
    };
    kakao.maps.event.addListener(clusterer, "clusterover", handler);
    entry.listeners.push({ target: clusterer, type: "clusterover", handler });
  });
}

export function do_add_clusterer_out_listener(map_id, clusterer_id, callback) {
  withMap(map_id, (entry) => {
    const clusterer = entry.clusterers.get(clusterer_id);
    if (!clusterer) return;
    const handler = function(cluster) {
      const center = cluster.getCenter();
      callback(center.getLat(), center.getLng());
    };
    kakao.maps.event.addListener(clusterer, "clusterout", handler);
    entry.listeners.push({ target: clusterer, type: "clusterout", handler });
  });
}

// --- Services: Places ---

export function do_keyword_search(keyword, lat, lng, radius, size, page, sort, category, callback) {
  const ps = new kakao.maps.services.Places();
  const opts = {};
  if (lat !== -1.0 && lng !== -1.0) opts.location = new kakao.maps.LatLng(lat, lng);
  if (radius !== -1) opts.radius = radius;
  if (size !== -1) opts.size = size;
  if (page !== -1) opts.page = page;
  if (sort !== "") opts.sort = kakao.maps.services.SortBy[sort];
  if (category !== "") opts.category_group_code = category;

  ps.keywordSearch(keyword, function(result, status) {
    const statusStr = status === kakao.maps.services.Status.OK ? "OK"
      : status === kakao.maps.services.Status.ZERO_RESULT ? "ZERO_RESULT" : "ERROR";
    const flat = [];
    if (result) {
      for (const r of result) {
        flat.push(r.id || "", r.place_name || "", r.address_name || "",
          r.road_address_name || "", r.phone || "",
          String(r.y || "0"), String(r.x || "0"),
          r.category_name || "", r.place_url || "");
      }
    }
    callback(statusStr, arrayToGleamList(flat));
  }, opts);
}

export function do_category_search(code, lat, lng, radius, size, page, sort, callback) {
  const ps = new kakao.maps.services.Places();
  const opts = {};
  if (lat !== -1.0 && lng !== -1.0) opts.location = new kakao.maps.LatLng(lat, lng);
  if (radius !== -1) opts.radius = radius;
  if (size !== -1) opts.size = size;
  if (page !== -1) opts.page = page;
  if (sort !== "") opts.sort = kakao.maps.services.SortBy[sort];

  ps.categorySearch(code, function(result, status) {
    const statusStr = status === kakao.maps.services.Status.OK ? "OK"
      : status === kakao.maps.services.Status.ZERO_RESULT ? "ZERO_RESULT" : "ERROR";
    const flat = [];
    if (result) {
      for (const r of result) {
        flat.push(r.id || "", r.place_name || "", r.address_name || "",
          r.road_address_name || "", r.phone || "",
          String(r.y || "0"), String(r.x || "0"),
          r.category_name || "", r.place_url || "");
      }
    }
    callback(statusStr, arrayToGleamList(flat));
  }, opts);
}

// --- Services: Geocoder ---

export function do_address_search(address, page, size, callback) {
  const gc = new kakao.maps.services.Geocoder();
  const opts = {};
  if (page !== -1) opts.page = page;
  if (size !== -1) opts.size = size;
  gc.addressSearch(address, function(result, status) {
    const statusStr = status === kakao.maps.services.Status.OK ? "OK"
      : status === kakao.maps.services.Status.ZERO_RESULT ? "ZERO_RESULT" : "ERROR";
    const flat = [];
    if (result) {
      for (const r of result) {
        flat.push(r.address_name || "", String(r.y || "0"), String(r.x || "0"), r.address_type || "");
      }
    }
    callback(statusStr, arrayToGleamList(flat));
  }, opts);
}

export function do_coord2_address(lng, lat, callback) {
  const gc = new kakao.maps.services.Geocoder();
  gc.coord2Address(lng, lat, function(result, status) {
    const statusStr = status === kakao.maps.services.Status.OK ? "OK"
      : status === kakao.maps.services.Status.ZERO_RESULT ? "ZERO_RESULT" : "ERROR";
    let addr = "", road = "";
    if (result && result[0]) {
      if (result[0].address) addr = result[0].address.address_name || "";
      if (result[0].road_address) road = result[0].road_address.address_name || "";
    }
    callback(statusStr, addr, road);
  });
}

export function do_coord2_region_code(lng, lat, callback) {
  const gc = new kakao.maps.services.Geocoder();
  gc.coord2RegionCode(lng, lat, function(result, status) {
    const statusStr = status === kakao.maps.services.Status.OK ? "OK"
      : status === kakao.maps.services.Status.ZERO_RESULT ? "ZERO_RESULT" : "ERROR";
    const flat = [];
    if (result) {
      for (const r of result) {
        flat.push(r.region_type || "", r.address_name || "", r.code || "", String(r.y || "0"), String(r.x || "0"));
      }
    }
    callback(statusStr, arrayToGleamList(flat));
  });
}

export function do_trans_coord(lng, lat, from_coord, to_coord, callback) {
  const gc = new kakao.maps.services.Geocoder();
  gc.transCoord(lng, lat, function(result, status) {
    const statusStr = status === kakao.maps.services.Status.OK ? "OK"
      : status === kakao.maps.services.Status.ZERO_RESULT ? "ZERO_RESULT" : "ERROR";
    let rlat = 0.0, rlng = 0.0;
    if (result && result[0]) { rlat = result[0].y; rlng = result[0].x; }
    callback(statusStr, rlat, rlng);
  }, { input_coord: kakao.maps.services.Coords[from_coord], output_coord: kakao.maps.services.Coords[to_coord] });
}

// --- StaticMap ---

const _static_maps = new Map();

export function do_create_static_map(id, lat, lng, level, map_type, show_marker, marker_text) {
  requestAnimationFrame(() => {
    const container = document.getElementById(id);
    if (!container) { console.warn(`[lustre_kakaomap] Element #${id} not found`); return; }
    const options = { center: new kakao.maps.LatLng(lat, lng) };
    if (level !== -1) options.level = level;
    if (map_type !== "") options.mapTypeId = kakao.maps.MapTypeId[map_type];
    if (show_marker === 1) {
      if (marker_text !== "") {
        options.marker = { position: new kakao.maps.LatLng(lat, lng), text: marker_text };
      } else {
        options.marker = true;
      }
    }
    const sm = new kakao.maps.StaticMap(container, options);
    _static_maps.set(id, sm);
  });
}

export function do_set_static_map_center(id, lat, lng) {
  const sm = _static_maps.get(id);
  if (sm) sm.setCenter(new kakao.maps.LatLng(lat, lng));
}

export function do_set_static_map_level(id, level) {
  const sm = _static_maps.get(id);
  if (sm) sm.setLevel(level);
}

// --- Drawing (DrawingManager) ---

export function do_create_drawing(map_id, drawing_id, modes_str, stroke_color, fill_color, fill_opacity, stroke_weight, draggable, removable, editable) {
  withMap(map_id, (entry) => {
    const modeNames = modes_str.split(",").filter(s => s);
    const overlayTypes = modeNames.map(name => {
      const key = name.toUpperCase();
      return kakao.maps.drawing.OverlayType[key];
    }).filter(Boolean);

    const commonOpts = {};
    if (draggable !== -1) commonOpts.draggable = draggable === 1;
    if (removable !== -1) commonOpts.removable = removable === 1;
    if (editable !== -1) commonOpts.editable = editable === 1;
    if (stroke_color !== "") commonOpts.strokeColor = stroke_color;
    if (stroke_weight !== -1) commonOpts.strokeWeight = stroke_weight;
    if (fill_color !== "") commonOpts.fillColor = fill_color;
    if (fill_opacity >= 0) commonOpts.fillOpacity = fill_opacity;

    const options = {
      map: entry.map,
      drawingMode: overlayTypes,
    };
    if (Object.keys(commonOpts).length > 0) {
      options.polylineOptions = { ...commonOpts };
      options.rectangleOptions = { ...commonOpts };
      options.circleOptions = { ...commonOpts };
      options.ellipseOptions = { ...commonOpts };
      options.polygonOptions = { ...commonOpts };
      options.arrowOptions = { ...commonOpts };
    }

    const dm = new kakao.maps.drawing.DrawingManager(options);
    if (!entry.drawings) entry.drawings = new Map();
    entry.drawings.set(drawing_id, dm);
  });
}

export function do_destroy_drawing(map_id, drawing_id) {
  withMap(map_id, (entry) => {
    if (entry.drawings) entry.drawings.delete(drawing_id);
  });
}

export function do_drawing_select(map_id, drawing_id, mode) {
  withMap(map_id, (entry) => {
    if (!entry.drawings) return;
    const dm = entry.drawings.get(drawing_id);
    if (dm) dm.select(kakao.maps.drawing.OverlayType[mode.toUpperCase()]);
  });
}

export function do_drawing_cancel(map_id, drawing_id) {
  withMap(map_id, (entry) => {
    if (!entry.drawings) return;
    const dm = entry.drawings.get(drawing_id);
    if (dm) dm.cancel();
  });
}

export function do_drawing_undo(map_id, drawing_id) {
  withMap(map_id, (entry) => {
    if (!entry.drawings) return;
    const dm = entry.drawings.get(drawing_id);
    if (dm) dm.undo();
  });
}

export function do_drawing_redo(map_id, drawing_id) {
  withMap(map_id, (entry) => {
    if (!entry.drawings) return;
    const dm = entry.drawings.get(drawing_id);
    if (dm) dm.redo();
  });
}

export function do_add_drawing_listener(map_id, drawing_id, event_name, callback) {
  withMap(map_id, (entry) => {
    if (!entry.drawings) return;
    const dm = entry.drawings.get(drawing_id);
    if (!dm) return;
    const handler = function(e) {
      callback(e.overlayType || "");
    };
    dm.addListener(event_name, handler);
  });
}

export function do_add_drawing_state_listener(map_id, drawing_id, callback) {
  withMap(map_id, (entry) => {
    if (!entry.drawings) return;
    const dm = entry.drawings.get(drawing_id);
    if (!dm) return;
    dm.addListener("state_changed", function() { callback(); });
  });
}

export function do_drawing_get_data(map_id, drawing_id, callback) {
  withMap(map_id, (entry) => {
    if (!entry.drawings) return;
    const dm = entry.drawings.get(drawing_id);
    if (!dm) return;
    const data = dm.getData();
    callback(JSON.stringify(data));
  });
}

export function do_drawing_undoable(map_id, drawing_id, callback) {
  withMap(map_id, (entry) => {
    if (!entry.drawings) return;
    const dm = entry.drawings.get(drawing_id);
    if (!dm) return;
    callback(dm.undoable());
  });
}

export function do_drawing_redoable(map_id, drawing_id, callback) {
  withMap(map_id, (entry) => {
    if (!entry.drawings) return;
    const dm = entry.drawings.get(drawing_id);
    if (!dm) return;
    callback(dm.redoable());
  });
}

// --- Math helpers for Haversine ---

export const math_sin = Math.sin;
export const math_cos = Math.cos;
export const math_atan2 = Math.atan2;
export const math_sqrt = Math.sqrt;
export const math_asin = Math.asin;
export const math_floor = Math.floor;

// --- Marker Sync ---

function gleamListToArray(gleam_list) {
  const result = [];
  let current = gleam_list;
  while (current && current.head !== undefined) {
    result.push(current.head);
    current = current.tail;
  }
  return result;
}

function arrayToGleamList(arr) {
  return toList(arr);
}

export function do_sync_info_windows(id, flat_data) {
  withMap(id, (entry) => {
    const arr = gleamListToArray(flat_data);
    const desired = new Map();
    for (let i = 0; i < arr.length; i += 4) {
      desired.set(arr[i], { content: arr[i+1], lat: parseFloat(arr[i+2]), lng: parseFloat(arr[i+3]) });
    }
    if (!entry._synced_iw) entry._synced_iw = new Set();
    // Remove previously synced info windows not in desired set
    for (const iw_id of entry._synced_iw) {
      if (!desired.has(iw_id)) {
        const iw = entry.overlays.get(iw_id);
        if (iw) { iw.close(); entry.overlays.delete(iw_id); }
        entry._synced_iw.delete(iw_id);
      }
    }
    // Add or update
    for (const [iw_id, info] of desired) {
      const existing = entry.overlays.get(iw_id);
      if (existing && existing.setContent) {
        existing.setContent(info.content);
        existing.setPosition(new kakao.maps.LatLng(info.lat, info.lng));
      } else {
        const iw = new kakao.maps.InfoWindow({
          content: info.content,
          position: new kakao.maps.LatLng(info.lat, info.lng),
        });
        iw.open(entry.map);
        entry.overlays.set(iw_id, iw);
      }
      entry._synced_iw.add(iw_id);
    }
  });
}

export function do_sync_custom_overlays(id, flat_data) {
  withMap(id, (entry) => {
    const arr = gleamListToArray(flat_data);
    const desired = new Map();
    for (let i = 0; i < arr.length; i += 4) {
      desired.set(arr[i], { content: arr[i+1], lat: parseFloat(arr[i+2]), lng: parseFloat(arr[i+3]) });
    }
    if (!entry._synced_co) entry._synced_co = new Set();
    // Remove previously synced custom overlays not in desired set
    for (const oid of entry._synced_co) {
      if (!desired.has(oid)) {
        const co = entry.overlays.get(oid);
        if (co) { co.setMap(null); entry.overlays.delete(oid); }
        entry._synced_co.delete(oid);
      }
    }
    // Add or update
    for (const [oid, info] of desired) {
      const existing = entry.overlays.get(oid);
      if (existing && existing.setContent) {
        existing.setContent(info.content);
        existing.setPosition(new kakao.maps.LatLng(info.lat, info.lng));
      } else {
        const co = new kakao.maps.CustomOverlay({
          map: entry.map,
          content: info.content,
          position: new kakao.maps.LatLng(info.lat, info.lng),
        });
        entry.overlays.set(oid, co);
      }
      entry._synced_co.add(oid);
    }
  });
}

export function do_sync_markers(id, flat_data) {
  withMap(id, (entry) => {
    const arr = gleamListToArray(flat_data);
    const desired = new Map();

    for (let i = 0; i < arr.length; i += 4) {
      const mid = arr[i];
      const lat = parseFloat(arr[i + 1]);
      const lng = parseFloat(arr[i + 2]);
      const title = arr[i + 3];
      desired.set(mid, { lat, lng, title });
    }

    // Remove markers not in desired set
    for (const [mid, marker] of entry.markers) {
      if (!desired.has(mid)) {
        marker.setMap(null);
        entry.markers.delete(mid);
      }
    }

    // Add or update markers
    for (const [mid, info] of desired) {
      const existing = entry.markers.get(mid);
      if (existing) {
        const pos = existing.getPosition();
        if (pos.getLat() !== info.lat || pos.getLng() !== info.lng) {
          existing.setPosition(new kakao.maps.LatLng(info.lat, info.lng));
        }
        if (existing.getTitle() !== info.title) {
          existing.setTitle(info.title);
        }
      } else {
        const opts = {
          map: entry.map,
          position: new kakao.maps.LatLng(info.lat, info.lng),
        };
        if (info.title !== "") opts.title = info.title;
        const marker = new kakao.maps.Marker(opts);
        entry.markers.set(mid, marker);
      }
    }
  });
}
