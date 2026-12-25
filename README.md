# tazadubai (R Package)

Offline R toolkit for Dubai geospatial addressing (10-digit Makani codes ⇄ WGS 84 / MGRS Zone 40R) and UAE real estate finance (Dubai apartment gross-to-net rental yields, building service charges, CBUAE Base Rate history, and EIBOR mortgage rate sensitivity).

## Installation

```r
# From R-Universe
install.packages("tazadubai", repos = c("https://taza-ae.r-universe.dev", "https://cloud.r-project.org"))
```

## Quick Start

```r
library(tazadubai)

# 1. Offline Makani geocoding
makani_encode(25.1972, 55.2744)          # "26132 87899"
makani_decode("30032 95320")             # lat 25.2646384, lon 55.3121655, 40R CN 30032 95320
makani_decode("11054 43089")$candidates  # mainland Dubai (CN) + Hatta (DN) ~100 km collision

# 2. Dubai net yields & UAE Base Rate / EIBOR
dubai_net_yield(price_aed = 1500000, annual_rent_aed = 110000, area_sqft = 950, service_charge_aed_sqft = 17.55)
uae_eibor_sensitivity(principal = 1000000, rates_pct = c(4.5, 5.0, 6.0))
head(dubai_areas_yields())
tail(uae_base_rate())
```

## Open Data & Documentation

Maintained by **Taza** (`info@taza.ae`):

- [Taza Open Data Portal](https://taza.ae/open-data/)
- [Dubai Net Rental Yields 2026](https://taza.ae/research/dubai-net-yields-2026/)
- [UAE EIBOR & Mortgage Payment Analysis](https://taza.ae/research/uae-eibor-mortgage-payment/)

## License

MIT — Copyright (c) 2026 Taza (<https://taza.ae/>).
