# sim_identification_data.R ----------------------------------------------
# 対象章: 第8章「知覚実験——刺激作成とPraat・PsychoPy」・第11章「範疇知覚と手がかりの重みづけ」
#
# 目的:
#   実データを収録するまでの間、本書の作例（第11章「発展課題」直前の
#   通しの例）で使う同定課題データを、現実的なパラメータでシミュレートする。
#   このスクリプトが生成する data/processed/identification_sim.csv は
#   **実測データではなくシミュレーションである**ことを、本文・ファイル名の
#   両方で明示する。
#
# 刺激設計（第8章 §刺激連続体の合成 と対応）:
#   scripts/praat/make_vot_continuum.praat と同じ設計思想で、
#   VOT 0ms から 80ms まで 10ms 刻みの9段階の連続体を想定する。
#
# 個人差のモデル化（第11章 §重みの推定方法と個人差 と対応）:
#   各参加者は、母集団の平均境界・平均傾きのまわりに個人差を持つ
#   （境界の個人差 SD=8ms、傾きの個人差はロジット尺度で変動）。

set.seed(20260904)
library(tidyverse)

n_subjects <- 24
steps      <- seq(0, 80, by = 10)          # 9段階（第8章の刺激連続体と対応）
n_reps     <- 12                            # 1参加者・1ステップあたりの繰り返し数

pop_boundary_mean <- 32     # 母集団平均境界（VOT ms）
pop_boundary_sd    <- 8      # 境界の参加者間SD
pop_slope_mean     <- 0.22   # 母集団平均傾き（ロジット/ms）
pop_slope_sd        <- 0.07  # 傾きの参加者間SD（負の値にならないようlogでモデル化）

subj <- tibble(
  subject  = sprintf("s%02d", 1:n_subjects),
  boundary = rnorm(n_subjects, pop_boundary_mean, pop_boundary_sd),
  slope    = exp(rnorm(n_subjects, log(pop_slope_mean), pop_slope_sd / pop_slope_mean))
)

d <- subj |>
  tidyr::crossing(step = steps) |>
  tidyr::crossing(rep = 1:n_reps) |>
  mutate(
    logit_p = slope * (step - boundary),
    p_resp  = plogis(logit_p),
    response_bin = rbinom(n(), 1, p_resp),
    response = if_else(response_bin == 1, "p", "b")
  ) |>
  select(subject, step, rep, response)

dir.create(here::here("data", "processed"), recursive = TRUE, showWarnings = FALSE)
write_csv(d, here::here("data", "processed", "identification_sim.csv"))

cat("生成したシミュレーションデータ:", nrow(d), "行 /", n_subjects, "名 x",
    length(steps), "ステップ x", n_reps, "反復\n")
cat("母集団パラメータ: 境界平均", pop_boundary_mean, "ms (SD", pop_boundary_sd, "),",
    "傾き平均", pop_slope_mean, "(幾何SD要因", round(exp(pop_slope_sd/pop_slope_mean),2), ")\n")
