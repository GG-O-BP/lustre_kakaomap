//// Shared types for KakaoMap services (Places, Geocoder).

/// Response status from service API calls.
pub type SearchStatus {
  Ok
  ZeroResult
  SearchError
}

/// Sort order for search results.
pub type SortBy {
  Accuracy
  Distance
}

/// Coordinate system types.
pub type CoordSystem {
  WGS84
  WCongnamul
  Congnamul
  WTM
  TM
}

/// Converts SearchStatus from a JS status string.
pub fn parse_status(status: String) -> SearchStatus {
  case status {
    "OK" -> Ok
    "ZERO_RESULT" -> ZeroResult
    _ -> SearchError
  }
}

/// Converts SortBy to JS string.
pub fn sort_by_to_string(sort: SortBy) -> String {
  case sort {
    Accuracy -> "ACCURACY"
    Distance -> "DISTANCE"
  }
}

/// Converts CoordSystem to JS string.
pub fn coord_system_to_string(cs: CoordSystem) -> String {
  case cs {
    WGS84 -> "WGS84"
    WCongnamul -> "WCONGNAMUL"
    Congnamul -> "CONGNAMUL"
    WTM -> "WTM"
    TM -> "TM"
  }
}
