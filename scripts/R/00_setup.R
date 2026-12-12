# 00_setup.R ------------------------------------------------------------
# 対象章: 第9章「Rによるデータ処理と可視化」
#
# 解析環境の初期化。すべての解析スクリプトの冒頭で source する。
# 再現可能性のために、乱数種とセッション情報を必ず記録する（第3章）。

library(tidyverse)
library(lme4)
library(lmerTest)

set.seed(20260101)   # 乱数を使う処理（ブートストラップ、MCMC）の再現のため

theme_labphon <- function(base_size = 12) {
  theme_minimal(base_size = base_size) +
    theme(
      panel.grid.minor = element_blank(),
      panel.grid.major = element_line(linewidth = 0.3, colour = "grey88"),
      axis.text        = element_text(size = rel(0.88), colour = "grey15"),
      axis.title       = element_text(size = rel(0.95), colour = "grey10"),
      strip.text       = element_text(face = "bold", size = rel(0.92)),
      legend.position  = "bottom",
      plot.title        = element_text(face = "bold", size = rel(1.05)),
      plot.caption      = element_blank(),
      plot.margin       = margin(7, 9, 7, 7)
    )
}
theme_set(theme_labphon())

# 図の PDF（紙版が使うベクタ図）の既定フォント。2026-12-11 追加。
# cairo_pdf の既定は Helvetica で、日本語は代替フォントの字形を Helvetica の名前で
# 埋め込むため、poppler や Ghostscript（紙版のビルドと印刷所）では豆腐（□）になる。
# PNG（電子版）は化けないので、PNG を見ても気づけない。PDF を pdftoppm か gs で
# 画像にして確かめる。
# Noto Sans CJK JP を選ぶのは、太字が出ることと、OFL で埋め込めることから
# （ヒラギノは cairo では太字を指定しても W3/W4 のままになる）。
FIG_FONT <- "Noto Sans CJK JP"
# 以下の cairo_pdf は grDevices のものを隠し、family の既定だけを差し替える。
# save_fig と、直接 ggsave(device = cairo_pdf) するスクリプトの両方に効く。
cairo_pdf <- function(filename, ..., family = FIG_FONT) {
  # フォントが無いと cairo は黙って代替し、また豆腐になるので、ここで止める
  if (family == FIG_FONT && !family %in% systemfonts::system_fonts()$family) {
    stop("フォントが見つからない: ", FIG_FONT)
  }
  grDevices::cairo_pdf(filename, ..., family = family)
}

# 図の書き出し先を統一する（本文の図は必ずここから生成する）
FIG_DIR <- here::here("assets", "figures")
save_fig <- function(plot, name, width = 5.2, height = 3.6, chapter = NULL) {
  dir <- if (is.null(chapter)) FIG_DIR else file.path(FIG_DIR, chapter)
  dir.create(dir, recursive = TRUE, showWarnings = FALSE)
  # 書籍側に正式な図キャプションを置くため、図内の重複キャプションは除く。
  # これにより縮刷時の可読領域を確保し、コードパスの細字表示も避ける。
  plot <- plot + labs(caption = NULL)
  ggsave(file.path(dir, paste0(name, ".png")), plot,
         width = width, height = height, dpi = 320, bg = "white")
  ggsave(file.path(dir, paste0(name, ".pdf")), plot,
         width = width, height = height, device = cairo_pdf, bg = "white")
  invisible(file.path(dir, name))
}

writeLines(capture.output(sessionInfo()),
           here::here("data", "processed", "sessionInfo.txt"))
