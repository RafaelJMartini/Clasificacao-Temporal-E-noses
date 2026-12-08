# Instala os pacotes necessários para executar o main.r
# Uso: abrir no RStudio e executar, ou no terminal: Rscript requirements.R
#
# Versões usadas no desenvolvimento (R 4.6.1):
#   caret 7.0.1, ggplot2 4.0.3, tictoc 1.2.1, corrplot 0.95,
#   MASS 7.3.65, nnet 7.3.20

pacotes = c("caret", "ggplot2", "tictoc", "corrplot", "MASS", "nnet")

faltando = pacotes[!sapply(pacotes, requireNamespace, quietly = TRUE)]

if (length(faltando) > 0) {
  install.packages(faltando, repos = "https://cloud.r-project.org")
} else {
  cat("Todos os pacotes já estão instalados.\n")
}
