//// Marker clusterer for KakaoMap.
////
//// Groups nearby markers into clusters for better performance
//// and visual clarity at lower zoom levels.
//// Requires the "clusterer" library in the KakaoMap SDK script tag.

import lustre/effect.{type Effect}
import lustre_kakaomap/coords.{type LatLng}
import lustre_kakaomap/internal/options

// --- Clusterer Options ---

/// Options for clusterer initialization.
pub opaque type ClustererOption {
  GridSize(size: Int)
  AverageCenter(flag: Int)
  MinLevel(level: Int)
  MinClusterSize(size: Int)
  DisableClickZoom(flag: Int)
}

/// Sets the grid size in pixels for clustering.
pub fn grid_size(size: Int) -> ClustererOption {
  GridSize(size:)
}

/// Sets whether to use the average center of clustered markers.
pub fn average_center(enabled: Bool) -> ClustererOption {
  AverageCenter(flag: options.bool_to_int(enabled))
}

/// Sets the minimum zoom level at which clustering is applied.
pub fn min_level(level: Int) -> ClustererOption {
  MinLevel(level:)
}

/// Sets the minimum number of markers to form a cluster.
pub fn min_cluster_size(size: Int) -> ClustererOption {
  MinClusterSize(size:)
}

/// Disables zoom on cluster click.
pub fn disable_click_zoom(disabled: Bool) -> ClustererOption {
  DisableClickZoom(flag: options.bool_to_int(disabled))
}

// --- Lifecycle Effects ---

/// Initializes a clusterer on the given map.
///
/// ```gleam
/// clusterer.init(id: "mymap", clusterer_id: "cl1", options: [
///   clusterer.grid_size(60),
///   clusterer.average_center(True),
///   clusterer.min_level(2),
/// ])
/// ```
pub fn init(
  id id: String,
  clusterer_id clusterer_id: String,
  options options: List(ClustererOption),
) -> Effect(msg) {
  let gs =
    options.find_int(options, fn(o) {
      case o {
        GridSize(v) -> Ok(v)
        _ -> Error(Nil)
      }
    })
  let ac =
    options.find_int(options, fn(o) {
      case o {
        AverageCenter(v) -> Ok(v)
        _ -> Error(Nil)
      }
    })
  let ml =
    options.find_int(options, fn(o) {
      case o {
        MinLevel(v) -> Ok(v)
        _ -> Error(Nil)
      }
    })
  let mcs =
    options.find_int(options, fn(o) {
      case o {
        MinClusterSize(v) -> Ok(v)
        _ -> Error(Nil)
      }
    })
  let dcz =
    options.find_int(options, fn(o) {
      case o {
        DisableClickZoom(v) -> Ok(v)
        _ -> Error(Nil)
      }
    })
  use _dispatch <- effect.from
  do_create_clusterer(id, clusterer_id, gs, ac, ml, mcs, dcz)
}

/// Destroys a clusterer and cleans up resources.
pub fn destroy(id id: String, clusterer_id clusterer_id: String) -> Effect(msg) {
  use _dispatch <- effect.from
  do_destroy_clusterer(id, clusterer_id)
}

// --- Marker Management Effects ---

/// Adds a marker to the clusterer.
pub fn add_marker(
  id id: String,
  clusterer_id clusterer_id: String,
  marker_id marker_id: String,
) -> Effect(msg) {
  use _dispatch <- effect.from
  do_clusterer_add_marker(id, clusterer_id, marker_id)
}

/// Removes a marker from the clusterer.
pub fn remove_marker(
  id id: String,
  clusterer_id clusterer_id: String,
  marker_id marker_id: String,
) -> Effect(msg) {
  use _dispatch <- effect.from
  do_clusterer_remove_marker(id, clusterer_id, marker_id)
}

/// Removes all markers from the clusterer.
pub fn clear(id id: String, clusterer_id clusterer_id: String) -> Effect(msg) {
  use _dispatch <- effect.from
  do_clusterer_clear(id, clusterer_id)
}

/// Redraws the clusterer.
pub fn redraw(id id: String, clusterer_id clusterer_id: String) -> Effect(msg) {
  use _dispatch <- effect.from
  do_clusterer_redraw(id, clusterer_id)
}

// --- Property Effects ---

/// Sets the grid size of an existing clusterer.
pub fn set_grid_size(
  id id: String,
  clusterer_id clusterer_id: String,
  size size: Int,
) -> Effect(msg) {
  use _dispatch <- effect.from
  do_clusterer_set_grid_size(id, clusterer_id, size)
}

/// Sets the minimum zoom level of an existing clusterer.
pub fn set_min_level(
  id id: String,
  clusterer_id clusterer_id: String,
  level level: Int,
) -> Effect(msg) {
  use _dispatch <- effect.from
  do_clusterer_set_min_level(id, clusterer_id, level)
}

/// Sets the minimum number of markers to form a cluster.
pub fn set_min_cluster_size(
  id id: String,
  clusterer_id clusterer_id: String,
  size size: Int,
) -> Effect(msg) {
  use _dispatch <- effect.from
  do_clusterer_set_min_cluster_size(id, clusterer_id, size)
}

// --- Events ---

/// Subscribes to cluster click events with the cluster center position.
pub fn on_cluster_click(
  id id: String,
  clusterer_id clusterer_id: String,
  handler handler: fn(LatLng) -> msg,
) -> Effect(msg) {
  use dispatch <- effect.from
  do_add_clusterer_click_listener(id, clusterer_id, fn(lat, lng) {
    dispatch(handler(coords.lat_lng(lat:, lng:)))
  })
}

/// Subscribes to clustered events with the number of clusters.
pub fn on_clustered(
  id id: String,
  clusterer_id clusterer_id: String,
  handler handler: fn(Int) -> msg,
) -> Effect(msg) {
  use dispatch <- effect.from
  do_add_clusterer_clustered_listener(id, clusterer_id, fn(count) {
    dispatch(handler(count))
  })
}

/// Subscribes to cluster mouseover events.
pub fn on_cluster_over(
  id id: String,
  clusterer_id clusterer_id: String,
  handler handler: fn(LatLng) -> msg,
) -> Effect(msg) {
  use dispatch <- effect.from
  do_add_clusterer_over_listener(id, clusterer_id, fn(lat, lng) {
    dispatch(handler(coords.lat_lng(lat:, lng:)))
  })
}

/// Subscribes to cluster mouseout events.
pub fn on_cluster_out(
  id id: String,
  clusterer_id clusterer_id: String,
  handler handler: fn(LatLng) -> msg,
) -> Effect(msg) {
  use dispatch <- effect.from
  do_add_clusterer_out_listener(id, clusterer_id, fn(lat, lng) {
    dispatch(handler(coords.lat_lng(lat:, lng:)))
  })
}

// --- FFI Bindings ---

@external(javascript, "../lustre_kakaomap_ffi.mjs", "do_create_clusterer")
fn do_create_clusterer(
  map_id: String,
  clusterer_id: String,
  grid_size: Int,
  average_center: Int,
  min_level: Int,
  min_cluster_size: Int,
  disable_click_zoom: Int,
) -> Nil

@external(javascript, "../lustre_kakaomap_ffi.mjs", "do_destroy_clusterer")
fn do_destroy_clusterer(map_id: String, clusterer_id: String) -> Nil

@external(javascript, "../lustre_kakaomap_ffi.mjs", "do_clusterer_add_marker")
fn do_clusterer_add_marker(
  map_id: String,
  clusterer_id: String,
  marker_id: String,
) -> Nil

@external(javascript, "../lustre_kakaomap_ffi.mjs", "do_clusterer_remove_marker")
fn do_clusterer_remove_marker(
  map_id: String,
  clusterer_id: String,
  marker_id: String,
) -> Nil

@external(javascript, "../lustre_kakaomap_ffi.mjs", "do_clusterer_clear")
fn do_clusterer_clear(map_id: String, clusterer_id: String) -> Nil

@external(javascript, "../lustre_kakaomap_ffi.mjs", "do_clusterer_redraw")
fn do_clusterer_redraw(map_id: String, clusterer_id: String) -> Nil

@external(javascript, "../lustre_kakaomap_ffi.mjs", "do_clusterer_set_grid_size")
fn do_clusterer_set_grid_size(
  map_id: String,
  clusterer_id: String,
  size: Int,
) -> Nil

@external(javascript, "../lustre_kakaomap_ffi.mjs", "do_clusterer_set_min_level")
fn do_clusterer_set_min_level(
  map_id: String,
  clusterer_id: String,
  level: Int,
) -> Nil

@external(javascript, "../lustre_kakaomap_ffi.mjs", "do_add_clusterer_click_listener")
fn do_add_clusterer_click_listener(
  map_id: String,
  clusterer_id: String,
  callback: fn(Float, Float) -> Nil,
) -> Nil

@external(javascript, "../lustre_kakaomap_ffi.mjs", "do_add_clusterer_clustered_listener")
fn do_add_clusterer_clustered_listener(
  map_id: String,
  clusterer_id: String,
  callback: fn(Int) -> Nil,
) -> Nil

@external(javascript, "../lustre_kakaomap_ffi.mjs", "do_clusterer_set_min_cluster_size")
fn do_clusterer_set_min_cluster_size(
  map_id: String,
  clusterer_id: String,
  size: Int,
) -> Nil

@external(javascript, "../lustre_kakaomap_ffi.mjs", "do_add_clusterer_over_listener")
fn do_add_clusterer_over_listener(
  map_id: String,
  clusterer_id: String,
  callback: fn(Float, Float) -> Nil,
) -> Nil

@external(javascript, "../lustre_kakaomap_ffi.mjs", "do_add_clusterer_out_listener")
fn do_add_clusterer_out_listener(
  map_id: String,
  clusterer_id: String,
  callback: fn(Float, Float) -> Nil,
) -> Nil
