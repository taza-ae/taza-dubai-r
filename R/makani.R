# Offline Dubai Makani <-> WGS 84 coordinate converter via MGRS Zone 40R.
# Implements the Krueger Transverse Mercator series to order n^3 on WGS 84
# (error < 1 mm inside zone 40R) with Dubai mainland and Hatta enclave polygons.
# Source: Taza (https://taza.ae/open-data/), MIT License.

.MAKANI_A_AXIS <- 6378137.0
.MAKANI_F <- 1.0 / 298.257223563
.MAKANI_N <- .MAKANI_F / (2.0 - .MAKANI_F)
.MAKANI_E <- sqrt(.MAKANI_F * (2.0 - .MAKANI_F))
.MAKANI_K0 <- 0.9996
.MAKANI_FALSE_EASTING <- 500000.0
.MAKANI_LON0 <- 57.0 * pi / 180.0
.MAKANI_N2 <- .MAKANI_N^2
.MAKANI_N3 <- .MAKANI_N^3
.MAKANI_A <- (.MAKANI_A_AXIS / (1.0 + .MAKANI_N)) *
  (1.0 + .MAKANI_N2 / 4.0 + (.MAKANI_N2^2) / 64.0)

.MAKANI_ALPHA <- c(
  .MAKANI_N / 2.0 - (2.0 * .MAKANI_N2) / 3.0 + (5.0 * .MAKANI_N3) / 16.0,
  (13.0 * .MAKANI_N2) / 48.0 - (3.0 * .MAKANI_N3) / 5.0,
  (61.0 * .MAKANI_N3) / 240.0
)

.MAKANI_BETA <- c(
  .MAKANI_N / 2.0 - (2.0 * .MAKANI_N2) / 3.0 + (37.0 * .MAKANI_N3) / 96.0,
  .MAKANI_N2 / 48.0 + .MAKANI_N3 / 15.0,
  (17.0 * .MAKANI_N3) / 480.0
)

.MAKANI_DELTA <- c(
  2.0 * .MAKANI_N - (2.0 * .MAKANI_N2) / 3.0 - 2.0 * .MAKANI_N3,
  (7.0 * .MAKANI_N2) / 3.0 - (8.0 * .MAKANI_N3) / 5.0,
  (56.0 * .MAKANI_N3) / 15.0
)

.MAKANI_COL_LETTERS <- strsplit("ABCDEFGH", "")[[1]]
.MAKANI_ROW_LETTERS <- strsplit("ABCDEFGHJKLMNPQRSTUV", "")[[1]]
.MAKANI_ROW_OFFSET <- 5L

.DUBAI_REGION <- matrix(
  c(
    54.76, 25.14,
    54.84, 24.94,
    54.88, 24.90,
    55.20, 24.65,
    55.335, 24.61,
    55.53, 24.64,
    55.75, 24.75,
    55.64, 25.22,
    55.26, 25.40,
    55.20, 25.40,
    54.89, 25.26
  ),
  ncol = 2,
  byrow = TRUE
)

.HATTA_REGION <- matrix(
  c(
    56.05, 24.88,
    56.07, 24.73,
    56.115, 24.725,
    56.215, 24.78,
    56.22, 24.86
  ),
  ncol = 2,
  byrow = TRUE
)

.makani_inside <- function(poly, lon, lat) {
  n_pts <- nrow(poly)
  hit <- FALSE
  j <- n_pts
  for (i in seq_len(n_pts)) {
    xi <- poly[i, 1]
    yi <- poly[i, 2]
    xj <- poly[j, 1]
    yj <- poly[j, 2]
    if ((yi > lat) != (yj > lat) && lon < ((xj - xi) * (lat - yi)) / (yj - yi) + xi) {
      hit <- !hit
    }
    j <- i
  }
  hit
}

.makani_region <- function(lat, lon) {
  if (.makani_inside(.DUBAI_REGION, lon, lat)) return("dubai")
  if (.makani_inside(.HATTA_REGION, lon, lat)) return("hatta")
  NA_character_
}

.makani_square <- function(easting, northing) {
  col <- as.integer(floor(easting / 100000))
  row <- as.integer(floor(northing / 100000))
  paste0(.MAKANI_COL_LETTERS[col], .MAKANI_ROW_LETTERS[((row + .MAKANI_ROW_OFFSET) %% 20L) + 1L])
}

.makani_western_digits <- function(x) {
  arabic <- "\u0660\u0661\u0662\u0663\u0664\u0665\u0666\u0667\u0668\u0669\u06f0\u06f1\u06f2\u06f3\u06f4\u06f5\u06f6\u06f7\u06f8\u06f9"
  ascii <- "01234567890123456789"
  chartr(arabic, ascii, as.character(x))
}

#' Convert WGS 84 Coordinates to UTM Zone 40N Metres
#'
#' @param lat Numeric scalar latitude in WGS 84 degrees (-80 to 84).
#' @param lon Numeric scalar longitude in WGS 84 degrees (-180 to 180).
#' @return Named numeric vector `c(easting = ..., northing = ...)` in metres.
#' @export
makani_to_utm <- function(lat, lon) {
  if (!is.finite(lat) || !is.finite(lon) || lat < -80 || lat > 84 || lon < -180 || lon > 180) {
    stop("latitude or longitude out of range", call. = FALSE)
  }
  phi <- lat * pi / 180.0
  lam <- lon * pi / 180.0 - .MAKANI_LON0
  s <- sin(phi)
  t_val <- sinh(atanh(s) - .MAKANI_E * atanh(.MAKANI_E * s))
  xi_p <- atan2(t_val, cos(lam))
  eta_p <- atanh(sin(lam) / sqrt(1.0 + t_val * t_val))
  xi <- xi_p
  eta <- eta_p
  for (j in 1:3) {
    a_j <- .MAKANI_ALPHA[j]
    xi <- xi + a_j * sin(2 * j * xi_p) * cosh(2 * j * eta_p)
    eta <- eta + a_j * cos(2 * j * xi_p) * sinh(2 * j * eta_p)
  }
  c(
    easting = .MAKANI_FALSE_EASTING + .MAKANI_K0 * .MAKANI_A * eta,
    northing = .MAKANI_K0 * .MAKANI_A * xi
  )
}

#' Convert UTM Zone 40N Metres to WGS 84 Coordinates
#'
#' @param easting Numeric scalar UTM Zone 40N easting in metres.
#' @param northing Numeric scalar UTM Zone 40N northing in metres.
#' @return Named numeric vector `c(lat = ..., lon = ...)` in WGS 84 degrees.
#' @export
makani_from_utm <- function(easting, northing) {
  xi <- northing / (.MAKANI_K0 * .MAKANI_A)
  eta <- (easting - .MAKANI_FALSE_EASTING) / (.MAKANI_K0 * .MAKANI_A)
  xi_p <- xi
  eta_p <- eta
  for (j in 1:3) {
    b_j <- .MAKANI_BETA[j]
    xi_p <- xi_p - b_j * sin(2 * j * xi) * cosh(2 * j * eta)
    eta_p <- eta_p - b_j * cos(2 * j * xi) * sinh(2 * j * eta)
  }
  chi <- asin(sin(xi_p) / cosh(eta_p))
  phi <- chi
  for (j in 1:3) {
    phi <- phi + .MAKANI_DELTA[j] * sin(2 * j * chi)
  }
  lam <- atan2(sinh(eta_p), cos(xi_p))
  c(lat = phi * 180.0 / pi, lon = (lam + .MAKANI_LON0) * 180.0 / pi)
}

#' Check Whether a Point Falls Inside the Dubai or Hatta Decode Region
#'
#' @param lat Numeric latitude in WGS 84 degrees.
#' @param lon Numeric longitude in WGS 84 degrees.
#' @return Logical scalar.
#' @export
makani_in_dubai <- function(lat, lon) {
  .makani_inside(.DUBAI_REGION, lon, lat) || .makani_inside(.HATTA_REGION, lon, lat)
}

#' Parse a Dubai Makani String into Easting and Northing 5-Digit Halves
#'
#' @param text Character scalar Makani number (Western or Arabic-Indic digits).
#' @return Named integer vector `c(easting = ..., northing = ...)`.
#' @export
makani_parse <- function(text) {
  if (is.null(text) || length(text) != 1L || is.na(text)) {
    stop("a Makani number is a string of 10 digits", call. = FALSE)
  }
  s <- trimws(.makani_western_digits(text))
  s <- sub("^(makani|\u0645\u0643\u0627\u0646\u064a)\\s*(no\\.?|number|\u0631\u0642\u0645)?\\s*:?\\s*", "", s, ignore.case = TRUE, perl = TRUE)
  s <- gsub("[\\s\u00a0\u200f\u200e\\-_.,/]+", "", s, perl = TRUE)
  if (!grepl("^[0-9]{10}$", s)) {
    stop("a Makani number has exactly 10 digits, e.g. 26036 71492", call. = FALSE)
  }
  c(
    easting = as.integer(substr(s, 1L, 5L)),
    northing = as.integer(substr(s, 6L, 10L))
  )
}

#' Format a Makani Number to Canonical "EEEEE NNNNN" Form
#'
#' @param text Character scalar Makani number.
#' @return Character scalar formatted as `"EEEEE NNNNN"`.
#' @export
makani_format <- function(text) {
  p <- makani_parse(text)
  sprintf("%05d %05d", p[["easting"]], p[["northing"]])
}

.makani_round_metres <- function(lat, lon) {
  if (!is.finite(lat) || !is.finite(lon) || lon < 54 || lon >= 60 || lat < 24 || lat >= 32) {
    stop("point is outside grid zone 40R (54-60 E, 24-32 N)", call. = FALSE)
  }
  utm <- makani_to_utm(lat, lon)
  c(
    easting = as.integer(floor(utm[["easting"]] + 0.5)),
    northing = as.integer(floor(utm[["northing"]] + 0.5))
  )
}

#' Encode WGS 84 Coordinates into a 10-Digit Dubai Makani Code
#'
#' @param lat Numeric scalar latitude in WGS 84 degrees (24 to <32 N).
#' @param lon Numeric scalar longitude in WGS 84 degrees (54 to <60 E).
#' @return Character scalar `"EEEEE NNNNN"`.
#' @export
makani_encode <- function(lat, lon) {
  m <- .makani_round_metres(lat, lon)
  sprintf("%05d %05d", m[["easting"]] %% 100000L, m[["northing"]] %% 100000L)
}

.makani_build_candidate <- function(ed, nd, col, row) {
  e <- col * 100000L + ed
  n <- row * 100000L + nd
  ll <- makani_from_utm(as.numeric(e), as.numeric(n))
  sq <- .makani_square(e, n)
  list(
    lat = round(ll[["lat"]], 7L),
    lon = round(ll[["lon"]], 7L),
    square = sq,
    mgrs = sprintf("40R %s %05d %05d", sq, ed, nd),
    easting = e,
    northing = n,
    region = .makani_region(ll[["lat"]], ll[["lon"]])
  )
}

#' Return All Six 100 km Square Readings of a Makani Code Around Dubai
#'
#' @param text Character scalar Makani number.
#' @return A `data.frame` of 6 candidate readings ranked best first.
#' @export
makani_decode_all <- function(text) {
  p <- makani_parse(text)
  ed <- p[["easting"]]
  nd <- p[["northing"]]
  rows <- list()
  idx <- 1L
  for (row in c(27L, 28L)) {
    for (col in c(2L, 3L, 4L)) {
      rows[[idx]] <- .makani_build_candidate(ed, nd, col, row)
      idx <- idx + 1L
    }
  }
  df <- data.frame(
    lat = vapply(rows, `[[`, numeric(1L), "lat"),
    lon = vapply(rows, `[[`, numeric(1L), "lon"),
    square = vapply(rows, `[[`, character(1L), "square"),
    mgrs = vapply(rows, `[[`, character(1L), "mgrs"),
    easting = vapply(rows, `[[`, integer(1L), "easting"),
    northing = vapply(rows, `[[`, integer(1L), "northing"),
    region = vapply(rows, `[[`, character(1L), "region"),
    stringsAsFactors = FALSE
  )
  rank_val <- ifelse(is.na(df$region), 2L, ifelse(df$region == "dubai", 0L, 1L))
  row_pen <- ifelse(df$northing %/% 100000L != 27L, 1L, 0L)
  col_pen <- ifelse(df$easting %/% 100000L != 3L, 1L, 0L)
  ord <- order(rank_val, row_pen, col_pen, seq_len(nrow(df)))
  out <- df[ord, , drop = FALSE]
  rownames(out) <- NULL
  out
}

#' Decode a 10-Digit Dubai Makani Number to WGS 84 Coordinates and MGRS 40R
#'
#' Handles the ~100 km overlap between mainland Dubai (`CN`) and Hatta (`DN`),
#' setting `ambiguous = TRUE` and returning both rows in `candidates` (mainland first).
#'
#' @param text Character scalar Makani number.
#' @return Named list with `makani`, `lat`, `lon`, `square`, `mgrs`, `easting`,
#'   `northing`, `region`, `ambiguous`, and `candidates` (`data.frame`).
#' @export
makani_decode <- function(text) {
  all_cands <- makani_decode_all(text)
  hits <- all_cands[!is.na(all_cands$region), , drop = FALSE]
  if (nrow(hits) == 0L) {
    stop(sprintf("no reading of %s falls inside Dubai", makani_format(text)), call. = FALSE)
  }
  rownames(hits) <- NULL
  best <- hits[1L, , drop = FALSE]
  list(
    makani = makani_format(text),
    lat = best$lat[[1L]],
    lon = best$lon[[1L]],
    square = best$square[[1L]],
    mgrs = best$mgrs[[1L]],
    easting = best$easting[[1L]],
    northing = best$northing[[1L]],
    region = best$region[[1L]],
    ambiguous = nrow(hits) > 1L,
    candidates = hits
  )
}

#' Validate Whether Text is a 10-Digit Makani Number Inside Dubai or Hatta
#'
#' @param text Character scalar Makani number.
#' @return Logical scalar.
#' @export
makani_is_valid <- function(text) {
  tryCatch({
    all_cands <- makani_decode_all(text)
    any(!is.na(all_cands$region))
  }, error = function(e) FALSE)
}

#' Convert Coordinates or a Makani Code to a 1 m MGRS Zone 40R String
#'
#' @param x Character Makani number, or numeric latitude when `lon` is provided.
#' @param lon Optional numeric longitude when encoding coordinates.
#' @param square Optional 2-letter MGRS square override (e.g. `"DN"`).
#' @return Character scalar MGRS string such as `"40R CN 26132 87899"`.
#' @export
makani_to_mgrs <- function(x, lon = NULL, square = NULL) {
  if (!is.null(lon)) {
    m <- .makani_round_metres(x, lon)
    sq <- .makani_square(m[["easting"]], m[["northing"]])
    return(sprintf("40R %s %05d %05d", sq, m[["easting"]] %% 100000L, m[["northing"]] %% 100000L))
  }
  p <- makani_parse(x)
  sq <- if (is.null(square)) makani_decode(x)$square else toupper(as.character(square))
  sprintf("40R %s %05d %05d", sq, p[["easting"]], p[["northing"]])
}

#' Parse a 1 m MGRS Zone 40R Reference to Coordinates and Makani Code
#'
#' @param text Character scalar MGRS string (e.g. `"40R DN 11054 43089"`).
#' @return Named list with `lat`, `lon`, and `makani`.
#' @export
makani_from_mgrs <- function(text) {
  s <- toupper(gsub("\\s+", "", .makani_western_digits(text)))
  m <- regexec("^40R([A-H])([A-V])([0-9]{5})([0-9]{5})$", s)
  parts <- regmatches(s, m)[[1L]]
  if (length(parts) != 5L) {
    stop("expected a 1 m MGRS reference in zone 40R, e.g. 40R CN 26036 71492", call. = FALSE)
  }
  col <- match(parts[2L], .MAKANI_COL_LETTERS)
  row_idx <- match(parts[3L], .MAKANI_ROW_LETTERS) - 1L
  if (is.na(col) || is.na(row_idx)) {
    stop("invalid MGRS square letters", call. = FALSE)
  }
  ed <- as.integer(parts[4L])
  nd <- as.integer(parts[5L])
  for (row in 26L:35L) {
    if ((row + .MAKANI_ROW_OFFSET) %% 20L == row_idx) {
      cnd <- .makani_build_candidate(ed, nd, col, row)
      if (cnd$lat >= 24 && cnd$lat < 32) {
        return(list(lat = cnd$lat, lon = cnd$lon, makani = sprintf("%05d %05d", ed, nd)))
      }
    }
  }
  stop(sprintf("square %s%s is not in latitude band R", parts[2L], parts[3L]), call. = FALSE)
}

#' Build Official makani.ae Lookup URL
#'
#' @param text Character scalar Makani number.
#' @return Character scalar URL.
#' @export
makani_url <- function(text) {
  paste0("https://www.makani.ae/q?l=E&m=", gsub(" ", "%20", makani_format(text), fixed = TRUE))
}

#' Build Taza Dubai Property Map URL
#'
#' @param x Character Makani number, or numeric latitude when `lon` is provided.
#' @param lon Optional numeric longitude.
#' @param zoom Integer map zoom level (default `16L`).
#' @return Character scalar URL.
#' @export
taza_url <- function(x, lon = NULL, zoom = 16L) {
  if (is.null(lon)) {
    d <- makani_decode(x)
    lat <- d$lat
    lon <- d$lon
  } else {
    lat <- as.numeric(x)
    lon <- as.numeric(lon)
  }
  sprintf("https://taza.ae/map/#@%.5f,%.5f,%dz", lat, lon, as.integer(zoom))
}
