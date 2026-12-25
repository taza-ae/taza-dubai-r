# The test cases of the JavaScript and Python library (https://github.com/taza-ae/makani,
# tests/vectors.json), saved here as two CSV files. Expected values come from PROJ.

test_that("shared encode vectors match", {
  v <- utils::read.csv(
    test_path("vectors_encode.csv"),
    colClasses = c("numeric", "numeric", "character", "character")
  )
  expect_gte(nrow(v), 300L)
  got <- vapply(seq_len(nrow(v)), function(i) makani_encode(v$lat[i], v$lon[i]), character(1L))
  expect_identical(got, v$makani)
  mgrs <- vapply(seq_len(nrow(v)), function(i) makani_to_mgrs(v$lat[i], v$lon[i]), character(1L))
  expect_identical(mgrs, v$mgrs)
})

test_that("shared decode vectors match", {
  v <- utils::read.csv(
    test_path("vectors_decode.csv"),
    colClasses = c("character", "numeric", "numeric", "character", "logical")
  )
  expect_gte(nrow(v), 300L)
  tol <- 2e-7
  for (i in seq_len(nrow(v))) {
    cands <- makani_decode(v$makani[i])$candidates
    pos <- which(abs(cands$lat - v$lat[i]) <= tol & abs(cands$lon - v$lon[i]) <= tol)
    expect_length(pos, 1L)
    if (length(pos) != 1L) next
    expect_identical(cands$square[pos], v$square[i])
    if (v$hatta[i]) {
      expect_identical(cands$region[pos], "hatta")
    } else {
      expect_identical(pos, 1L)
    }
  }
})

test_that("numbers outside Dubai and points outside zone 40R are refused", {
  for (mk in c("50000 20000", "70000 10000", "60000 99000")) {
    expect_false(makani_is_valid(mk))
    expect_error(makani_decode(mk), "inside Dubai")
  }
  expect_error(makani_encode(25.2, 53.9), "outside grid zone 40R")
  expect_error(makani_encode(51.5, -0.1), "outside grid zone 40R")
  for (bad in c("26036 7149", "26036 714921", "abcde fghij", "")) {
    expect_false(makani_is_valid(bad))
    expect_error(makani_format(bad))
  }
})
