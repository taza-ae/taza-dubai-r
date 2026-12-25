# UAE Base Rate, EIBOR Mortgage Sensitivity, and Dubai Net Rental Yield Tools
# Source: Taza Open Data (https://taza.ae/open-data/), MIT License.

#' UAE Mortgage Monthly Payment Calculator
#'
#' Computes the fixed monthly mortgage payment in AED using standard
#' level-payment amortization.
#'
#' @param principal Numeric vector. Loan principal in AED (positive).
#' @param annual_rate_pct Numeric vector. Annual interest rate in percent
#'   (e.g., `5.0` for 5.0% p.a.).
#' @param term_years Numeric vector. Amortization term in years (e.g., `25`).
#'
#' @return Numeric vector of monthly payments in AED.
#' @export
uae_mortgage_payment <- function(principal, annual_rate_pct, term_years = 25) {
  r <- (annual_rate_pct / 100) / 12
  n <- term_years * 12
  ifelse(r == 0, principal / n, principal * (r * (1 + r)^n) / ((1 + r)^n - 1))
}

#' EIBOR Rate-Shock Payment Sensitivity Table
#'
#' Computes monthly payments and incremental cash-flow impact across a grid
#' of annual mortgage rates.
#'
#' @param principal Numeric scalar. Loan principal in AED.
#' @param rates_pct Numeric vector of annual interest rates in percent.
#' @param base_rate_pct Numeric scalar. Reference rate in percent for delta calculation.
#' @param term_years Numeric scalar. Loan term in years (default `25`).
#'
#' @return A `data.frame` with rate, monthly payment, monthly delta, and percent change.
#' @export
uae_eibor_sensitivity <- function(principal = 1000000,
                                  rates_pct = seq(4.0, 7.0, by = 0.5),
                                  base_rate_pct = 5.0,
                                  term_years = 25) {
  base_pmt <- uae_mortgage_payment(principal, base_rate_pct, term_years)
  pmts <- uae_mortgage_payment(principal, rates_pct, term_years)
  data.frame(
    annual_rate_pct = rates_pct,
    monthly_payment_aed = round(pmts, 2),
    delta_aed = round(pmts - base_pmt, 2),
    delta_pct = round((pmts / base_pmt - 1) * 100, 2)
  )
}

#' Dubai Net Rental Yield After Building Service Charges
#'
#' Computes gross yield, net yield after annual building service charges,
#' service-charge drag in percentage points, and service-charge share of rent.
#'
#' @param price_aed Numeric. Purchase price in AED.
#' @param annual_rent_aed Numeric. Gross annual rent in AED.
#' @param area_sqft Numeric. Property area in square feet.
#' @param service_charge_aed_sqft Numeric. Annual service charge per sq ft in AED.
#' @param vacancy_pct Numeric. Optional vacancy allowance in percent (default `0`).
#'
#' @return A named list with `gross_yield_pct`, `net_yield_pct`,
#'   `service_charge_drag_pp`, `service_charge_share_pct`, and `annual_service_charge_aed`.
#' @export
dubai_net_yield <- function(price_aed,
                            annual_rent_aed,
                            area_sqft,
                            service_charge_aed_sqft = 17.55,
                            vacancy_pct = 0) {
  sc_total <- area_sqft * service_charge_aed_sqft
  eff_rent <- annual_rent_aed * (1 - vacancy_pct / 100)
  gross_y <- (annual_rent_aed / price_aed) * 100
  net_y <- ((eff_rent - sc_total) / price_aed) * 100
  list(
    gross_yield_pct = round(gross_y, 2),
    net_yield_pct = round(net_y, 2),
    service_charge_drag_pp = round(gross_y - net_y, 2),
    service_charge_share_pct = round((sc_total / annual_rent_aed) * 100, 1),
    annual_service_charge_aed = round(sc_total, 2)
  )
}

#' Load Official CBUAE Base Rate History (2020-2026)
#'
#' @return A `data.frame` of official UAE Base Rate changes.
#' @export
uae_base_rate <- function() {
  path <- system.file("extdata", "uae_base_rate.csv", package = "tazadubai")
  utils::read.csv(path, stringsAsFactors = FALSE)
}

#' Load Dubai Apartment Net Rental Yields by Area (26 Areas)
#'
#' @return A `data.frame` of area-level gross/net yields and service charges.
#' @export
dubai_areas_yields <- function() {
  path <- system.file("extdata", "dubai_net_yields_areas.csv", package = "tazadubai")
  utils::read.csv(path, stringsAsFactors = FALSE)
}
