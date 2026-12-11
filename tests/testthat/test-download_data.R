test_that("download_data() saves the workshop file unchanged", {
  skip_on_cran()
  skip_if_offline("insileco-workshop.s3.ca-central-1.amazonaws.com")

  url <- "https://insileco-workshop.s3.ca-central-1.amazonaws.com/ai-r-workshop/round_goby_occurrences.csv"
  path <- file.path(tempdir(), "dl_test", "Round_Goby.csv")
  on.exit(unlink(dirname(path), recursive = TRUE))

  expect_message(out <- download_data(url, path), "Downloaded")
  expect_identical(out, path)
  expect_true(file.exists(path))

  occ <- readr::read_csv(path, show_col_types = FALSE,
                         col_types = readr::cols(.default = "c"))
  expect_equal(nrow(occ), 13626)
  expect_true("key" %in% names(occ))
})

test_that("download_data() errors on a bad URL and writes no file", {
  skip_on_cran()
  skip_if_offline("insileco-workshop.s3.ca-central-1.amazonaws.com")

  url <- "https://insileco-workshop.s3.ca-central-1.amazonaws.com/ai-r-workshop/does_not_exist.csv"
  path <- file.path(tempdir(), "dl_bad", "Round_Goby.csv")
  on.exit(unlink(dirname(path), recursive = TRUE))

  expect_error(download_data(url, path), "Download failed")
  expect_false(file.exists(path))
})
