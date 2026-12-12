# 第8章の模擬試行。NA は無反応。試行単位の集計だけを行う。
rate <- function(correct_or_different) {
  valid <- !is.na(correct_or_different)
  n <- sum(valid)
  k <- sum(correct_or_different[valid])
  c(count = k, valid = n, missing = sum(!valid),
    proportion = if (n > 0L) k / n else NA_real_)
}

ax <- data.frame(
  pair = rep(c("different", "same"), each = 6L),
  answer_different = c(TRUE, TRUE, FALSE, TRUE, TRUE, NA,
                       FALSE, TRUE, FALSE, FALSE, FALSE, NA)
)
abx <- data.frame(
  target = rep(c("A", "B"), each = 4L),
  answer = c("A", "A", "B", NA, "B", "B", "B", NA)
)

ax_table <- t(vapply(split(ax$answer_different, ax$pair), rate, numeric(4)))
abx_table <- t(vapply(split(abx$answer == abx$target, abx$target),
                      rate, numeric(4)))
print(ax_table)
print(abx_table)
stopifnot(ax_table["different", "proportion"] == 4 / 5,
          ax_table["same", "proportion"] == 1 / 5,
          abx_table["A", "proportion"] == 2 / 3,
          abx_table["B", "proportion"] == 1,
          is.na(rate(NA)["proportion"]))
