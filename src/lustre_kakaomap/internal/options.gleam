//// Internal shared helpers for option extraction.
//// Used by marker, overlay, and shape modules.
//// Not part of the public API.

/// Converts a Bool to the Int sentinel convention (1=True, 0=False).
pub fn bool_to_int(b: Bool) -> Int {
  case b {
    True -> 1
    False -> 0
  }
}

/// Finds a String value in an option list. Returns "" if not found.
pub fn find_string(
  options: List(a),
  extractor: fn(a) -> Result(String, Nil),
) -> String {
  case options {
    [] -> ""
    [first, ..rest] ->
      case extractor(first) {
        Ok(v) -> v
        _ -> find_string(rest, extractor)
      }
  }
}

/// Finds an Int value in an option list. Returns -1 if not found.
pub fn find_int(options: List(a), extractor: fn(a) -> Result(Int, Nil)) -> Int {
  case options {
    [] -> -1
    [first, ..rest] ->
      case extractor(first) {
        Ok(v) -> v
        _ -> find_int(rest, extractor)
      }
  }
}

/// Finds a Float value in an option list. Returns -1.0 if not found.
pub fn find_float(
  options: List(a),
  extractor: fn(a) -> Result(Float, Nil),
) -> Float {
  case options {
    [] -> -1.0
    [first, ..rest] ->
      case extractor(first) {
        Ok(v) -> v
        _ -> find_float(rest, extractor)
      }
  }
}

/// Finds a Float value with a custom default.
pub fn find_float_default(
  options: List(a),
  extractor: fn(a) -> Result(Float, Nil),
  default: Float,
) -> Float {
  case options {
    [] -> default
    [first, ..rest] ->
      case extractor(first) {
        Ok(v) -> v
        _ -> find_float_default(rest, extractor, default)
      }
  }
}
