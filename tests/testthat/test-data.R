test_that("validate_case_data rejects bad input", {
  expect_error(validate_case_data(data.frame(day = "2026-01-01", n = 1)))
  expect_error(validate_case_data(data.frame(date = "2026-01-01", cases = -1)))
  expect_error(validate_case_data(data.frame(date = "2026-01-01", cases = NA)))
  expect_error(validate_case_data(data.frame(date = "not a date", cases = 1)))
  expect_true(validate_case_data(data.frame(date = "2026-01-01", cases = 3)))
})

test_that("to_weekly aggregates by week and fills empty weeks", {
  df <- data.frame(
    date = as.Date(c("2026-01-05", "2026-01-07", "2026-01-21")),  # Mon, Wed, Wed (2 weeks later)
    cases = c(2, 3, 4)
  )
  w <- to_weekly(df)
  expect_equal(nrow(w), 3)
  expect_equal(w$cases, c(5, 0, 4))
  expect_equal(w$week, 1:3)
})
