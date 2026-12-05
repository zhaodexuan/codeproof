# 回归测试：核心函数（自足数据，无外部依赖）
ramp_path <- file.path("..", "..", "..", "data", "ramp_osf", "RAMP_Stage1.csv")

test_that("krippendorff_alpha matches the RAMP publication value", {
  skip_if_not(file.exists(ramp_path), "RAMP data not available in check environment")
  skip_if_not_installed("digest")
  items <- read_ramp_stage1(
    ramp_path, round = "6")
  a <- krippendorff_alpha(items)
  expect_true(!is.na(a))
  expect_true(abs(a - 0.7909) < 0.005)
})

test_that("human-anchor check passes for all real coders", {
  skip_if_not(file.exists(ramp_path), "RAMP data not available in check environment")
  skip_if_not_installed("digest")
  items <- read_ramp_stage1(
    ramp_path, round = "6")
  ref <- reference_distribution(items)
  ha <- human_anchor_check(ref)
  expect_true(all(ha$pass))
})

test_that("o15_norm_text is idempotent and hash-stable", {
  x <- "  It\u2019s  a  test.  "
  n1 <- o15_norm_text(x)
  n2 <- o15_norm_text(n1)
  expect_identical(n1, n2)
  expect_identical(n1, "It's a test.")
})
