import lustre_kakaomap/internal/options

// --- Test helpers ---

type TestOption {
  Name(String)
  Age(Int)
  Score(Float)
  Other
}

// --- bool_to_int ---

pub fn bool_to_int_true_test() {
  assert options.bool_to_int(True) == 1
}

pub fn bool_to_int_false_test() {
  assert options.bool_to_int(False) == 0
}

// --- find_string ---

pub fn find_string_found_test() {
  let opts = [Name("Alice"), Age(30), Other]
  let result =
    options.find_string(opts, fn(o) {
      case o {
        Name(n) -> Ok(n)
        _ -> Error(Nil)
      }
    })
  assert result == "Alice"
}

pub fn find_string_not_found_test() {
  let opts = [Age(30), Other]
  let result =
    options.find_string(opts, fn(o) {
      case o {
        Name(n) -> Ok(n)
        _ -> Error(Nil)
      }
    })
  assert result == ""
}

pub fn find_string_empty_test() {
  let opts: List(TestOption) = []
  let result =
    options.find_string(opts, fn(o) {
      case o {
        Name(n) -> Ok(n)
        _ -> Error(Nil)
      }
    })
  assert result == ""
}

// --- find_int ---

pub fn find_int_found_test() {
  let opts = [Name("Bob"), Age(25), Other]
  let result =
    options.find_int(opts, fn(o) {
      case o {
        Age(a) -> Ok(a)
        _ -> Error(Nil)
      }
    })
  assert result == 25
}

pub fn find_int_not_found_test() {
  let opts = [Name("Bob"), Other]
  let result =
    options.find_int(opts, fn(o) {
      case o {
        Age(a) -> Ok(a)
        _ -> Error(Nil)
      }
    })
  assert result == -1
}

// --- find_float ---

pub fn find_float_found_test() {
  let opts = [Name("Eve"), Score(95.5), Other]
  let result =
    options.find_float(opts, fn(o) {
      case o {
        Score(s) -> Ok(s)
        _ -> Error(Nil)
      }
    })
  assert result == 95.5
}

pub fn find_float_not_found_test() {
  let opts = [Name("Eve"), Other]
  let result =
    options.find_float(opts, fn(o) {
      case o {
        Score(s) -> Ok(s)
        _ -> Error(Nil)
      }
    })
  assert result == -1.0
}

// --- find_float_default ---

pub fn find_float_default_found_test() {
  let opts = [Score(88.0), Other]
  let result =
    options.find_float_default(
      opts,
      fn(o) {
        case o {
          Score(s) -> Ok(s)
          _ -> Error(Nil)
        }
      },
      0.0,
    )
  assert result == 88.0
}

pub fn find_float_default_not_found_test() {
  let opts = [Name("X"), Other]
  let result =
    options.find_float_default(
      opts,
      fn(o) {
        case o {
          Score(s) -> Ok(s)
          _ -> Error(Nil)
        }
      },
      42.0,
    )
  assert result == 42.0
}
