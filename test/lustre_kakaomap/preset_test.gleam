import gleam/list
import lustre_kakaomap/coords
import lustre_kakaomap/preset

pub fn clean_map_test() {
  let opts = preset.clean_map()
  assert list.length(opts) == 2
}

pub fn satellite_test() {
  let opts = preset.satellite()
  assert list.length(opts) == 3
}

pub fn hybrid_test() {
  let opts = preset.hybrid()
  assert list.length(opts) == 3
}

pub fn readonly_test() {
  let opts = preset.readonly()
  assert list.length(opts) == 6
}

pub fn full_control_test() {
  let opts = preset.full_control()
  assert list.length(opts) == 5
}

pub fn with_center_prepends_test() {
  let opts = preset.clean_map()
  let updated = preset.with_center(opts, coords.busan())
  assert list.length(updated) == list.length(opts) + 1
}

pub fn with_level_prepends_test() {
  let opts = preset.clean_map()
  let updated = preset.with_level(opts, 10)
  assert list.length(updated) == list.length(opts) + 1
}

pub fn pipeline_composition_test() {
  let opts =
    preset.readonly()
    |> preset.with_center(coords.jeju())
    |> preset.with_level(5)
  assert list.length(opts) == 8
}

pub fn double_override_test() {
  // Applying with_center twice should result in +2 length
  // (first match wins, so second center is ignored at init time)
  let opts =
    preset.clean_map()
    |> preset.with_center(coords.busan())
    |> preset.with_center(coords.jeju())
  assert list.length(opts) == 4
}

pub fn satellite_pipeline_test() {
  let opts =
    preset.satellite()
    |> preset.with_level(15)
  assert list.length(opts) == 4
}
