\name{yields}
\alias{dubai_areas_yields}
\alias{dubai_net_yield}
\alias{uae_base_rate}
\alias{uae_eibor_sensitivity}
\alias{uae_mortgage_payment}
\title{Dubai Net Rental Yields and UAE Base Rate / EIBOR Tools}
\usage{
uae_mortgage_payment(principal, annual_rate_pct, term_years = 25)

uae_eibor_sensitivity(
  principal = 1000000,
  rates_pct = seq(4, 7, by = 0.5),
  base_rate_pct = 5,
  term_years = 25
)

dubai_net_yield(
  price_aed,
  annual_rent_aed,
  area_sqft,
  service_charge_aed_sqft = 17.55,
  vacancy_pct = 0
)

uae_base_rate()

dubai_areas_yields()
}
\arguments{
\item{principal}{Numeric loan principal in AED.}

\item{annual_rate_pct}{Numeric annual interest rate in percent.}

\item{term_years}{Numeric loan amortization term in years.}

\item{rates_pct}{Numeric vector of annual rates in percent.}

\item{base_rate_pct}{Numeric reference annual rate in percent.}

\item{price_aed}{Numeric purchase price in AED.}

\item{annual_rent_aed}{Numeric gross annual rent in AED.}

\item{area_sqft}{Numeric apartment area in square feet.}

\item{service_charge_aed_sqft}{Numeric annual building service charge per sq ft in AED.}

\item{vacancy_pct}{Numeric optional vacancy allowance in percent.}
}
\value{
\code{uae_mortgage_payment} returns monthly payment(s) in AED.
\code{uae_eibor_sensitivity} returns a \code{data.frame} of rate-shock impacts.
\code{dubai_net_yield} returns a named list with gross and net yield percentages.
\code{uae_base_rate} and \code{dubai_areas_yields} return bundled open datasets as \code{data.frame} objects.
}
\description{
Reproducible calculators and open datasets for Central Bank of the UAE (CBUAE)
Base Rate changes, EIBOR mortgage rate sensitivity, and Dubai apartment gross
and net rental yields after mandatory building service charges.
}
\examples{
uae_mortgage_payment(1000000, 5.0, 25)
dubai_net_yield(1500000, 110000, 950, 17.55)
head(dubai_areas_yields())
}
\references{
Taza: \url{https://taza.ae/}, open data and tools: \url{https://taza.ae/open-data/}
}
