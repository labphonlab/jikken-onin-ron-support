# ch11_worked_example.R --------------------------------------------------
# 対象章: 第11章「範疇知覚と手がかりの重みづけ」通しの作例
#
# 本スクリプトは、第8章で作成したVOT連続体（9段階、0-80ms）に対する
# 同定課題の反応を、シミュレーションデータ（scripts/R/sim_identification_data.R
# が生成する data/processed/identification_sim.csv）に対して実行する。
# **実測データではない。** 実データが得られ次第、同じコードをそのまま適用できる。

source(here::here("scripts", "R", "00_setup.R"))

sim_path <- here::here("data", "processed", "identification_sim.csv")
if (!file.exists(sim_path)) {
  source(here::here("scripts", "R", "sim_identification_data.R"))
}

d <- read_csv(sim_path, show_col_types = FALSE) |>
  mutate(
    subject  = factor(subject),
    response = as.integer(response == "p"),
    step_c   = as.numeric(scale(step, scale = FALSE))
  )

m <- glmer(response ~ step_c + (1 + step_c | subject),
           data = d, family = binomial,
           control = glmerControl(optimizer = "bobyqa",
                                  optCtrl = list(maxfun = 2e5)))

fx <- fixef(m)
step_mean <- mean(d$step)
boundary_pop <- step_mean - fx["(Intercept)"] / fx["step_c"]

co <- coef(m)$subject
per_subj <- tibble(
  subject  = rownames(co),
  slope    = co[, "step_c"],
  boundary = step_mean - co[, "(Intercept)"] / co[, "step_c"]
)

cat("=== 固定効果 ===\n")
print(summary(m)$coefficients)
cat("\n固定効果の曲線の50%点:", round(boundary_pop, 1), "ms\n")
cat("固定効果の傾き（ロジット/ms）:", round(fx["step_c"], 3), "\n\n")

cat("=== 参加者ごとの境界・傾き（要約） ===\n")
print(summary(per_subj[c("boundary", "slope")]))
cat("参加者別50%点の単純平均:", round(mean(per_subj$boundary), 1), "ms\n")
cat("境界の参加者間SD:", round(sd(per_subj$boundary), 1), "ms\n")
cat("傾きの参加者間SD:", round(sd(per_subj$slope), 3), "\n\n")

isSingular_flag <- isSingular(m)
cat("特異適合か:", isSingular_flag, "\n")

# 図: 観測された反応割合 + モデルの当てはめ曲線
obs <- d |>
  group_by(step) |>
  summarise(prop = mean(response), n = n(), .groups = "drop")

curve_df <- tibble(step = seq(min(d$step), max(d$step), length.out = 200)) |>
  mutate(prop = plogis(fx["(Intercept)"] + fx["step_c"] * (step - step_mean)))

p <- ggplot(obs, aes(step, prop)) +
  geom_line(data = curve_df, linewidth = 0.9, colour = "#34518A") +
  geom_point(aes(size = n), colour = "#1B2333") +
  geom_vline(xintercept = as.numeric(boundary_pop), linetype = 2, colour = "#A8681F") +
  scale_y_continuous(labels = scales::percent, limits = c(0, 1)) +
  scale_size_continuous(guide = "none") +
  labs(x = "刺激ステップ (VOT, ms)", y = "「/p/」反応の割合",
       caption = "scripts/R/ch11_worked_example.R より生成（シミュレーションデータ）")
save_fig(p, "fig11-01-identification-curve", chapter = "ch11")

# 図: 参加者ごとの境界・傾きの分布（個人差）
p2 <- ggplot(per_subj, aes(boundary, slope)) +
  geom_point(size = 2, colour = "#34518A", alpha = 0.75) +
  labs(x = "参加者ごとの境界 (VOT, ms)", y = "参加者ごとの傾き（ロジット/ms）",
       caption = "scripts/R/ch11_worked_example.R より生成（シミュレーションデータ）")
save_fig(p2, "fig11-02-boundary-slope-individual", chapter = "ch11")

write_csv(per_subj, here::here("data", "processed", "ch11_per_subject_estimates.csv"))
cat("\n完了。図は assets/figures/ch11/ に、参加者ごとの推定値は data/processed/ch11_per_subject_estimates.csv に保存した。\n")
