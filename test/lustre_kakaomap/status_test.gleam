import lustre_kakaomap/services/status

pub fn parse_status_ok_test() {
  assert status.parse_status("OK") == status.Ok
}

pub fn parse_status_zero_result_test() {
  assert status.parse_status("ZERO_RESULT") == status.ZeroResult
}

pub fn parse_status_error_test() {
  assert status.parse_status("ERROR") == status.SearchError
}

pub fn parse_status_unknown_test() {
  assert status.parse_status("SOMETHING_ELSE") == status.SearchError
}

pub fn sort_by_accuracy_test() {
  assert status.sort_by_to_string(status.Accuracy) == "ACCURACY"
}

pub fn sort_by_distance_test() {
  assert status.sort_by_to_string(status.Distance) == "DISTANCE"
}

pub fn coord_system_wgs84_test() {
  assert status.coord_system_to_string(status.WGS84) == "WGS84"
}

pub fn coord_system_wcongnamul_test() {
  assert status.coord_system_to_string(status.WCongnamul) == "WCONGNAMUL"
}

pub fn coord_system_congnamul_test() {
  assert status.coord_system_to_string(status.Congnamul) == "CONGNAMUL"
}

pub fn coord_system_wtm_test() {
  assert status.coord_system_to_string(status.WTM) == "WTM"
}

pub fn coord_system_tm_test() {
  assert status.coord_system_to_string(status.TM) == "TM"
}
