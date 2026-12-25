\name{makani}
\alias{makani_decode}
\alias{makani_decode_all}
\alias{makani_encode}
\alias{makani_format}
\alias{makani_from_mgrs}
\alias{makani_from_utm}
\alias{makani_in_dubai}
\alias{makani_is_valid}
\alias{makani_parse}
\alias{makani_to_mgrs}
\alias{makani_to_utm}
\alias{makani_url}
\alias{taza_url}
\title{Offline Dubai Makani and WGS 84 / MGRS 40R Conversion}
\usage{
makani_to_utm(lat, lon)

makani_from_utm(easting, northing)

makani_in_dubai(lat, lon)

makani_parse(text)

makani_format(text)

makani_encode(lat, lon)

makani_decode_all(text)

makani_decode(text)

makani_is_valid(text)

makani_to_mgrs(x, lon = NULL, square = NULL)

makani_from_mgrs(text)

makani_url(text)

taza_url(x, lon = NULL, zoom = 16L)
}
\arguments{
\item{lat}{Numeric latitude in WGS 84 degrees.}

\item{lon}{Numeric longitude in WGS 84 degrees (or \code{NULL} when \code{x} is a Makani string).}

\item{easting}{Numeric UTM Zone 40N easting in metres.}

\item{northing}{Numeric UTM Zone 40N northing in metres.}

\item{text}{Character scalar Makani number or MGRS Zone 40R string.}

\item{x}{Character Makani string, or numeric latitude when \code{lon} is provided.}

\item{square}{Optional 2-letter MGRS 100 km square override (e.g. \code{"DN"}).}

\item{zoom}{Integer map zoom level for \code{taza_url} (default \code{16L}).}
}
\value{
\code{makani_encode} returns a 10-digit \code{"EEEEE NNNNN"} character string.
\code{makani_decode} returns a named list with \code{makani}, \code{lat}, \code{lon},
\code{square}, \code{mgrs}, \code{easting}, \code{northing}, \code{region},
\code{ambiguous}, and \code{candidates}.
\code{makani_decode_all} returns a 6-row \code{data.frame} of all grid candidates.
}
\description{
Convert 10-digit Dubai Makani building entrance codes to WGS 84 coordinates and
MGRS Zone 40R grid references completely offline via the Krueger Transverse
Mercator series, with Dubai mainland and Hatta enclave polygon disambiguation.
}
\examples{
makani_encode(25.1972, 55.2744)
makani_decode("30032 95320")
makani_decode("11054 43089")$ambiguous
}
\references{
Taza: \url{https://taza.ae/}, open data and tools: \url{https://taza.ae/open-data/}
}
