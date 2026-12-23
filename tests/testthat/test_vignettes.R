test_that("onepopperiod vignette normalizes Tmat by stage column", {
  skip_if_not_installed("dplyr")
  vignette_path <- testthat::test_path("..", "..", "vignettes", "onepopperiod.Rmd")
  skip_if_not(file.exists(vignette_path), "vignette source not available")

  lines <- readLines(vignette_path, warn = FALSE)
  fence_idx <- grep("^```", lines)
  starts <- fence_idx[seq(1, length(fence_idx), by = 2)]
  ends <- fence_idx[seq(2, length(fence_idx), by = 2)]
  target_idx <- which(vapply(seq_along(starts), function(i) {
    if (ends[i] <= starts[i] + 1L) {
      return(FALSE)
    }
    block <- lines[(starts[i] + 1L):(ends[i] - 1L)]
    any(grepl("POPNUM == 231", block, fixed = TRUE))
  }, logical(1)))
  expect_length(target_idx, 1)

  chunk_code <- lines[(starts[target_idx] + 1L):(ends[target_idx] - 1L)]
  env <- new.env(parent = asNamespace("dplyr"))
  env$L_elto <- raretrans::L_elto
  env$xtabs <- stats::xtabs
  env$na.pass <- stats::na.pass
  eval(parse(text = chunk_code), envir = env)

  expect_equal(unname(env$N2), c(2, 6, 16))
  expect_equal(unname(env$TF2$T["a", "j"]), 1 / 6)
  expect_equal(unname(colSums(env$TF2$T)), c(1 / 2, 1, 14 / 16))
  expect_true(all(colSums(env$TF2$T) <= 1))
})
