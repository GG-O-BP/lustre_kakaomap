import lustre_kakaomap/services/places

pub fn category_code_mart_test() {
  assert places.category_code_to_string(places.Mart) == "MT1"
}

pub fn category_code_conv_store_test() {
  assert places.category_code_to_string(places.ConvStore) == "CS2"
}

pub fn category_code_school_test() {
  assert places.category_code_to_string(places.School) == "SC4"
}

pub fn category_code_academy_test() {
  assert places.category_code_to_string(places.Academy) == "AC5"
}

pub fn category_code_parking_test() {
  assert places.category_code_to_string(places.Parking) == "PK6"
}

pub fn category_code_gas_station_test() {
  assert places.category_code_to_string(places.GasStation) == "OL7"
}

pub fn category_code_subway_test() {
  assert places.category_code_to_string(places.Subway) == "SW8"
}

pub fn category_code_bank_test() {
  assert places.category_code_to_string(places.Bank) == "BK9"
}

pub fn category_code_culture_test() {
  assert places.category_code_to_string(places.Culture) == "CT1"
}

pub fn category_code_brokerage_test() {
  assert places.category_code_to_string(places.Brokerage) == "AG2"
}

pub fn category_code_public_inst_test() {
  assert places.category_code_to_string(places.PublicInst) == "PO3"
}

pub fn category_code_attraction_test() {
  assert places.category_code_to_string(places.Attraction) == "AT4"
}

pub fn category_code_lodge_test() {
  assert places.category_code_to_string(places.Lodge) == "AD5"
}

pub fn category_code_restaurant_test() {
  assert places.category_code_to_string(places.Restaurant) == "FD6"
}

pub fn category_code_cafe_test() {
  assert places.category_code_to_string(places.Cafe) == "CE7"
}

pub fn category_code_hospital_test() {
  assert places.category_code_to_string(places.Hospital) == "HP8"
}

pub fn category_code_pharmacy_test() {
  assert places.category_code_to_string(places.Pharmacy) == "PM9"
}
