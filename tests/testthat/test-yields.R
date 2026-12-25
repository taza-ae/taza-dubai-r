test_that("UAE mortgage payment and EIBOR sensitivity match standard amortization", {
  expect_equal(round(uae_mortgage_payment(1000000, 5.0, 25), 2), 5845.90)
  expect_equal(round(uae_mortgage_payment(1000000, 6.0, 25), 2), 6443.01)
  sens <- uae_eibor_sensitivity(1000000, c(5.0, 6.0), base_rate_pct = 5.0, term_years = 25)
  expect_equal(sens$delta_pct[2], 10.21)
})

test_that("Dubai net rental yield and bundled datasets load cleanly", {
  y <- dubai_net_yield(1500000, 110000, 950, 17.55)
  expect_equal(y$gross_yield_pct, 7.33)
  expect_equal(y$net_yield_pct, 6.22)

  br <- uae_base_rate()
  expect_gte(nrow(br), 20L)
  expect_true("rate_pct" %in% names(br))

  areas <- dubai_areas_yields()
  expect_equal(nrow(areas), 26L)
  expect_equal(areas$area[1], "Dubai Silicon Oasis")
})
