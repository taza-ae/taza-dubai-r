test_that("Burj Khalifa reference vector matches exactly", {
  expect_equal(makani_encode(25.1972, 55.2744), "26132 87899")
  d <- makani_decode("26132 87899")
  expect_equal(d$lat, 25.1972035, tolerance = 2e-7)
  expect_equal(d$lon, 55.2743971, tolerance = 2e-7)
  expect_equal(d$square, "CN")
  expect_equal(d$mgrs, "40R CN 26132 87899")
  expect_equal(d$region, "dubai")
  expect_false(d$ambiguous)
})

test_that("Dubai Municipality manual samples match", {
  expect_equal(makani_encode(25.2646373680001, 55.3121682890001), "30032 95320")
  expect_equal(makani_encode(25.2647474540001, 55.3115426040001), "29969 95333")
  d <- makani_decode("30032 95320")
  expect_equal(d$lat, 25.2646384, tolerance = 2e-7)
  expect_equal(d$lon, 55.3121655, tolerance = 2e-7)
})

test_that("Hatta ~100 km collision returns both mainland and Hatta candidates", {
  for (code in c("11054 43089", "10000 45000")) {
    d <- makani_decode(code)
    expect_true(d$ambiguous)
    expect_equal(nrow(d$candidates), 2L)
    expect_equal(d$candidates$region, c("dubai", "hatta"))
    expect_equal(d$candidates$square, c("CN", "DN"))
  }

  hatta <- makani_from_mgrs("40R DN 11054 43089")
  expect_equal(hatta$lat, 24.8000013, tolerance = 2e-7)
  expect_equal(hatta$lon, 56.1200003, tolerance = 2e-7)
  expect_equal(hatta$makani, "11054 43089")
})

test_that("Arabic digits, prefixes, and invalid inputs work", {
  expect_equal(makani_format("Makani No. \u0662\u0666\u0660\u0663\u0666 \u0667\u0661\u0664\u0669\u0662"), "26036 71492")
  expect_false(makani_is_valid("50000 20000"))
  expect_false(makani_is_valid("abcde fghij"))
  expect_true(makani_in_dubai(25.1972, 55.2744))
  expect_false(makani_in_dubai(24.4539, 54.3773))
  expect_equal(makani_to_mgrs(25.1972, 55.2744), "40R CN 26132 87899")
})
