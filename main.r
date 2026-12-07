################################################################################
# Classificação Temporal e Mitigação de Concept Drift em Sensores de Gás
#
# Objetivo : classificar 6 gases (Etanol, Etileno, Amônia, Acetaldeído, Acetona
#            e Tolueno) a partir de uma matriz de 16 sensores MOS (128
#            atributos) e avaliar a degradação do modelo ao longo de 36 meses
#            (10 lotes), comparando Linha de Base, Janela Expandida e Janela
#            Deslizante com um classificador LDA e uma rede neural MLP
#
# Dataset  : Gas Sensor Array Drift Dataset (UCI) - arquivos batch1.dat a
#            batch10.dat, na pasta "Dataset"
################################################################################

# Configuração do diretório de Trabalho (troque pelo caminho no seu computador,
# a pasta deve conter o diretório "Dataset")
#setwd("")

# Remoção de qualquer variável do ambiente
rm(list=ls())

# Bibliotecas necessárias
library(caret)
library(ggplot2)
library(tictoc)
library(corrplot)

# Pastas onde serão salvos as figuras e os resultados
dir.create("figuras", showWarnings = FALSE)
dir.create("resultados", showWarnings = FALSE)

# Semente utilizada em todas as rotinas que envolvem aleatoriedade
semente = 4561

################################################################################
# 1. LEITURA DOS DADOS                                                         #
################################################################################

nomesClasses = c("Etanol", "Etileno", "Amonia", "Acetaldeido", "Acetona",
                 "Tolueno")

listaLotes = list()

# Cada arquivo está no formato "classe indice:valor indice:valor ..."
for (i in 1:10) {
  linhas = readLines(paste0("./Dataset/batch", i, ".dat"))

  # Separa a classe dos pares "indice:valor" e mantém apenas os valores
  dadosLote = t(sapply(linhas, function(linha) {
    partes  = unlist(strsplit(linha, "\\s+"))
    valores = as.numeric(sub("^\\d+:", "", partes[-1]))
    return(c(as.numeric(partes[1]), valores))
  }))
  rownames(dadosLote) = NULL

  dfLote = as.data.frame(dadosLote)
  colnames(dfLote) = c("Classe", paste0("V", 1:(ncol(dfLote) - 1)))

  # Identificação do lote ao qual cada amostra pertence
  dfLote$Lote = i

  listaLotes[[i]] = dfLote
  cat("Lote", i, "carregado. Amostras:", nrow(dfLote), "\n")
}

# Junta os 10 lotes em uma única tabela
dados = do.call(rbind, listaLotes)
rm(listaLotes, dfLote, dadosLote, linhas, i)

# Estrutura do dataset (esperado: 13910 amostras e 130 colunas)
dim(dados)

cat("Valores ausentes no dataset:", sum(is.na(dados)), "\n")

################################################################################
# 2. ANÁLISE EXPLORATÓRIA                                                      #
################################################################################

################################################################################
# 2.1 PREPARAÇÃO DA ESTRUTURA E DISTRIBUIÇÃO DAS CLASSES

# A variável alvo transformada em factor
dados$Classe = factor(dados$Classe, levels = 1:6, labels = nomesClasses)

# Nomes das variáveis de entrada (os 128 atributos)
atributos = paste0("V", 1:128)

# Cada sensor gera 8 características da curva de resposta:
#   DR / DR_norm : variação da resistência em estado estacionário (absoluta e
#                  normalizada)
#   EMAi_alfa    : máximo da média móvel exponencial na subida do sinal
#   EMAd_alfa    : mínimo da média móvel exponencial na recuperação do sinal
nomesCaracteristicas = c("DR", "DR_norm", "EMAi_0.001", "EMAi_0.01",
                         "EMAi_0.1", "EMAd_0.001", "EMAd_0.01", "EMAd_0.1")

descricaoAtributos = data.frame(Atributo = atributos,
                                Sensor = rep(1:16, each = 8),
                                Caracteristica = rep(nomesCaracteristicas, 16),
                                Tipo = "Numérico contínuo")
head(descricaoAtributos, 8)
write.csv(descricaoAtributos, "resultados/descricao_atributos.csv",
          row.names = FALSE)

# Verificação (apenas as primeiras colunas, são 130 no total)
str(dados[, c("Classe", "Lote", atributos[1:8])])

# Total de amostras por classe
table(dados$Classe)

# Percentual de amostras por classe
round(table(dados$Classe) / sum(table(dados$Classe)) * 100, 1)

# Total de amostras por lote
table(dados$Lote)

# Total de amostras por classe em cada lote
tabelaDistribuicao = table(dados$Lote, dados$Classe)
tabelaDistribuicao

# Percentual de amostras por classe em cada lote
round(prop.table(tabelaDistribuicao, margin = 1) * 100, 1)

write.csv(as.data.frame.matrix(tabelaDistribuicao),
          "resultados/distribuicao_classes_lote.csv")

# Gráfico de barras: classes por lote
dfDistribuicao = as.data.frame(tabelaDistribuicao)
colnames(dfDistribuicao) = c("Lote", "Classe", "Amostras")

ggplot(dfDistribuicao, aes(x = Classe, y = Amostras, fill = Lote)) +
  geom_bar(stat = "identity", position = "dodge") +
  scale_fill_brewer(palette = "Paired") +
  ggtitle("Distribuição de Classes por Lote")
ggsave("figuras/distribuicao_classes_lote.png", width = 9, height = 5)

# Gráfico de barras empilhadas: tamanho e composição de cada lote
ggplot(dfDistribuicao, aes(x = Lote, y = Amostras, fill = Classe)) +
  geom_bar(stat = "identity") +
  ggtitle("Total de amostras por lote e composição das classes")
ggsave("figuras/amostras_por_lote.png", width = 8, height = 4.5)

rm(tabelaDistribuicao, dfDistribuicao)

################################################################################
# 2.2 ESTATÍSTICAS DESCRITIVAS (LOTE 1 x LOTE 5 x LOTE 10)

# Atributo DR (estado estacionário) de quatro sensores diferentes
atributosAnalise = c("V1", "V33", "V65", "V97")

# Cria um data frame para armazenar as estatísticas
estatisticas = data.frame(Atributo=character(), Lote=integer(), Media=double(),
                          Mediana=double(), DesvioPadrao=double(),
                          Minimo=double(), Maximo=double(),
                          stringsAsFactors = FALSE)

for (atributo in atributosAnalise) {
  for (lote in c(1, 5, 10)) {
    x = dados[dados$Lote == lote, atributo]
    estatisticas[nrow(estatisticas)+1,] = data.frame(atributo, lote, mean(x),
                                                     median(x), sd(x), min(x),
                                                     max(x))
  }
}

estatisticas
write.csv(estatisticas, "resultados/estatisticas_descritivas.csv",
          row.names = FALSE)

rm(estatisticas, atributo, lote, x)

################################################################################
# 2.3 ASSIMETRIA E TRANSFORMAÇÃO LOGARÍTMICA

# Os atributos têm caudas muito longas (valores de -2e4 a 6e5), o que distorce
# a média e o desvio padrão usados no escore-z. A transformação logarítmica com
# sinal, sign(x) * log(1 + |x|), comprime a cauda e preserva o sinal dos
# atributos negativos (EMAd)
transformacaoLog = function(x) sign(x) * log1p(abs(x))

# Coeficiente de assimetria (skewness)
assimetria = function(x) mean((x - mean(x))^3) / sd(x)^3

# A decisão é tomada olhando apenas o Lote 1, que é o primeiro treinamento
dadosLote1 = dados[dados$Lote == 1, atributos]

# Assimetria absoluta dos 128 atributos antes e depois da transformação
summary(abs(sapply(dadosLote1, assimetria)))
summary(abs(sapply(transformacaoLog(dadosLote1), assimetria)))

# Histograma de um atributo nas duas escalas
dfHistograma = rbind(data.frame(Escala = "Original", Valor = dadosLote1$V1),
                     data.frame(Escala = "Logarítmica",
                                Valor = transformacaoLog(dadosLote1$V1)))

ggplot(dfHistograma, aes(x = Valor)) +
  geom_histogram(bins = 40, fill = "steelblue", color = "white") +
  facet_wrap(~ Escala, scales = "free") +
  ggtitle("Atributo V1 no Lote 1: escala original x logarítmica")
ggsave("figuras/transformacao_log.png", width = 9, height = 4)

# A transformação é aplicada elemento a elemento e não possui parâmetros
# estimados a partir dos dados, portanto pode ser aplicada a todos os lotes sem
# vazamento de dados. A cópia original é mantida para os experimentos
# complementares (Seção 6)
dadosBrutos = dados
dados[, atributos] = transformacaoLog(dados[, atributos])

rm(dadosLote1, dfHistograma)

################################################################################
# 2.4 DESLOCAMENTO DAS DISTRIBUIÇÕES AO LONGO DOS LOTES

# ---- Boxplot de um atributo por lote, separado por classe ----
ggplot(dados, aes(x = factor(Lote), y = V1, fill = Classe)) +
  geom_boxplot(outlier.size = 0.5, show.legend = FALSE) +
  facet_wrap(~ Classe, nrow = 2) +
  xlab("Lote") + ylab("V1 (escala log)") +
  ggtitle("Atributo V1 (sensor 1, DR) por lote e classe")
ggsave("figuras/boxplot_v1_lotes.png", width = 10, height = 5.5)

# ---- Densidade dos atributos DR para uma mesma classe ----
# A Acetona está presente em todos os lotes; fixar a classe evita confundir o
# drift com a mudança na proporção das classes entre os lotes
dfDensidade = data.frame()
for (atributo in atributosAnalise) {
  selecao = dados$Classe == "Acetona" & dados$Lote %in% c(1, 5, 10)
  dfDensidade = rbind(dfDensidade,
                      data.frame(Atributo = atributo,
                                 Lote = factor(dados$Lote[selecao]),
                                 Valor = dados[selecao, atributo]))
}

ggplot(dfDensidade, aes(x = Valor, fill = Lote)) +
  geom_density(alpha = 0.4) +
  facet_wrap(~ Atributo, scales = "free") +
  ggtitle("Densidade dos atributos DR da Acetona nos Lotes 1, 5 e 10")
ggsave("figuras/densidade_acetona.png", width = 9, height = 6)

# ---- Deslocamento padronizado das médias em relação ao Lote 1 ----
# Para cada classe e atributo: |média do lote k - média do Lote 1| / DP do
# Lote 1. Resume-se pela mediana dos 128 atributos
deslocamento = data.frame(Classe=character(), Lote=integer(),
                          Deslocamento=double(), stringsAsFactors = FALSE)

for (classe in nomesClasses) {
  referencia = dados[dados$Lote == 1 & dados$Classe == classe, atributos]
  mediaReferencia = colMeans(referencia)
  dpReferencia    = apply(referencia, 2, sd)
  validos         = dpReferencia > 0

  for (lote in 1:10) {
    amostras = dados[dados$Lote == lote & dados$Classe == classe, atributos]
    if (nrow(amostras) == 0) next   # Tolueno não existe nos Lotes 3, 4 e 5

    d = abs(colMeans(amostras) - mediaReferencia) / dpReferencia
    deslocamento[nrow(deslocamento)+1,] = data.frame(classe, lote,
                                                     median(d[validos]))
  }
}

ggplot(deslocamento, aes(x = Lote, y = Deslocamento, color = Classe)) +
  geom_line() + geom_point() +
  scale_x_continuous(breaks = 1:10) +
  ylab("Mediana de |média - média Lote 1| / DP Lote 1") +
  ggtitle("Deslocamento das médias de cada classe em relação ao Lote 1")
ggsave("figuras/deslocamento_medias.png", width = 8, height = 4.5)

write.csv(deslocamento, "resultados/deslocamento_medias.csv", row.names = FALSE)

rm(dfDensidade, atributo, selecao, classe, referencia, mediaReferencia,
   dpReferencia, validos, lote, amostras, d)

################################################################################
# 2.5 OUTLIERS POR LOTE

# Limites de Tukey: [Q1 - 1.5 IQR, Q3 + 1.5 IQR]
limitesOutlier = function(x) {
  q = quantile(x, c(0.25, 0.75))
  return(c(q[1] - 1.5 * (q[2] - q[1]), q[2] + 1.5 * (q[2] - q[1])))
}

# Limites estimados no Lote 1 (matriz 2 x 128)
limitesLote1 = sapply(dados[dados$Lote == 1, atributos], limitesOutlier)

# Percentual de amostras com pelo menos um atributo fora dos limites, usando os
# limites do próprio lote e os limites do Lote 1
outliers = data.frame(Lote=integer(), Referencia=character(),
                      Percentual=double(), stringsAsFactors = FALSE)

for (lote in 1:10) {
  X = dados[dados$Lote == lote, atributos]
  limitesProprios = sapply(X, limitesOutlier)

  foraProprio = sapply(1:128, function(i) X[,i] < limitesProprios[1,i] |
                                          X[,i] > limitesProprios[2,i])
  foraLote1   = sapply(1:128, function(i) X[,i] < limitesLote1[1,i] |
                                          X[,i] > limitesLote1[2,i])

  outliers[nrow(outliers)+1,] = data.frame(lote, "Limites do próprio lote",
                                           mean(apply(foraProprio, 1, any)) * 100)
  outliers[nrow(outliers)+1,] = data.frame(lote, "Limites do Lote 1",
                                           mean(apply(foraLote1, 1, any)) * 100)
}

outliers

# Se os limites do Lote 1 marcam quase todas as amostras futuras como outliers,
# a "anomalia" é o próprio drift, e não ruído de medição
ggplot(outliers, aes(x = factor(Lote), y = Percentual, fill = Referencia)) +
  geom_bar(stat = "identity", position = "dodge") +
  xlab("Lote") + ylab("% de amostras com algum outlier") + ylim(0, 100) +
  ggtitle("Outliers por lote (regra de 1.5 IQR)")
ggsave("figuras/outliers_lote.png", width = 8, height = 4.5)

write.csv(outliers, "resultados/outliers_lote.csv", row.names = FALSE)

rm(limitesLote1, lote, X, limitesProprios, foraProprio, foraLote1)

################################################################################
# 2.6 CORRELAÇÃO ENTRE OS ATRIBUTOS

# Atributos sem variância geram correlação indefinida, então são descartados
semVariancia = function(X) names(X)[apply(X, 2, sd) == 0]

dadosLote1 = dados[dados$Lote == 1, atributos]
semVariancia(dadosLote1)

# Matriz de correlação completa do Lote 1 (128 x 128)
dadosCorrelacao = cor(dadosLote1[, setdiff(atributos, semVariancia(dadosLote1))])

# O corrplot desenha com gráficos base do R: o arquivo é aberto com png() antes
# do desenho e fechado com dev.off() depois (dev.copy pode gerar imagem em
# branco quando não há janela gráfica). O gráfico é desenhado de novo na tela
graficoCorrelacao = function() {
  corrplot(dadosCorrelacao, method = "color", tl.pos = "n",
           title = "Correlação entre os 128 atributos (Lote 1)",
           mar = c(0,0,2,0))
}
png("figuras/correlacao_lote1.png", width = 800, height = 800)
graficoCorrelacao()
dev.off()
graficoCorrelacao()

# Apenas o atributo DR dos 16 sensores, para leitura dos valores
atributosDR = paste0("V", seq(1, 128, by = 8))
graficoCorrelacaoDR = function() {
  corrplot.mixed(cor(dadosLote1[, atributosDR]), lower.col = "black",
                 number.cex = 0.6, tl.cex = 0.7)
}
png("figuras/correlacao_sensores_dr.png", width = 800, height = 800)
graficoCorrelacaoDR()
dev.off()
graficoCorrelacaoDR()

# Pares fortemente correlacionados e atributos que o findCorrelation removeria
# em cada lote: mostra se a redundância entre os sensores muda com o tempo
correlacaoLotes = data.frame(Lote = 1:10,
  ParesAcima095 = sapply(1:10, function(lote) {
    X = dados[dados$Lote == lote, atributos]
    m = cor(X[, setdiff(atributos, semVariancia(X))])
    sum(abs(m[upper.tri(m)]) > 0.95)
  }),
  AtributosRemovidos = sapply(1:10, function(lote) {
    X = dados[dados$Lote == lote, atributos]
    length(findCorrelation(cor(X[, setdiff(atributos, semVariancia(X))]),
                           cutoff = 0.95))
  }))
correlacaoLotes

write.csv(correlacaoLotes, "resultados/correlacao_lotes.csv", row.names = FALSE)

rm(dadosCorrelacao, atributosDR, correlacaoLotes, graficoCorrelacao,
   graficoCorrelacaoDR)

################################################################################
# 2.7 PROJEÇÃO PCA AJUSTADA NO LOTE 1

# Os autovetores são estimados apenas no Lote 1 e os demais lotes são somente
# projetados neles: assim o gráfico mostra como os dados futuros se afastam da
# estrutura aprendida no início
atributosVariaveis = setdiff(atributos, semVariancia(dadosLote1))
pca = prcomp(dadosLote1[, atributosVariaveis], center = TRUE, scale. = TRUE)

# Variância explicada pelos primeiros componentes
summary(pca)$importance[, 1:5]

projecao = as.data.frame(predict(pca, dados[, atributosVariaveis])[, 1:2])
projecao$Lote   = factor(dados$Lote)
projecao$Classe = dados$Classe

# ---- Todos os lotes no espaço do Lote 1 ----
ggplot(projecao, aes(x = PC1, y = PC2, color = Lote)) +
  geom_point(size = 0.6, alpha = 0.5) +
  scale_color_brewer(palette = "Paired") +
  ggtitle("PCA ajustada no Lote 1 com todos os lotes projetados")
ggsave("figuras/pca_lotes.png", width = 8, height = 6)

# ---- Separação das classes em cada lote ----
ggplot(projecao, aes(x = PC1, y = PC2, color = Classe)) +
  geom_point(size = 0.4, alpha = 0.6) +
  facet_wrap(~ Lote, nrow = 2) +
  ggtitle("Projeção PCA (Lote 1) separada por lote")
ggsave("figuras/pca_classes_por_lote.png", width = 12, height = 5.5)

# ---- Trajetória dos centróides de cada classe ----
centroides = aggregate(cbind(PC1, PC2) ~ Lote + Classe, data = projecao,
                       FUN = mean)

ggplot(centroides, aes(x = PC1, y = PC2, color = Classe)) +
  geom_path(arrow = arrow(length = unit(0.15, "cm"))) +
  geom_point() +
  geom_text(aes(label = Lote), size = 2.5, vjust = -0.8, show.legend = FALSE) +
  ggtitle("Trajetória dos centróides das classes ao longo dos lotes")
ggsave("figuras/pca_trajetoria_centroides.png", width = 8, height = 6)

rm(dadosLote1, atributosVariaveis, pca, projecao, centroides)

################################################################################
# 2.8 PODER DE DISCRIMINAÇÃO DOS ATRIBUTOS AO LONGO DO TEMPO

# eta² = soma de quadrados entre classes / soma de quadrados total. É a fração
# da variância do atributo explicada pela classe (0 a 1) e, diferente da
# estatística F da ANOVA, não cresce com o tamanho do lote
etaQuadrado = function(x, y) {
  y = droplevels(y)
  medias = tapply(x, y, mean)
  n = table(y)
  return(sum(n * (medias - mean(x))^2) / sum((x - mean(x))^2))
}

discriminacao = data.frame()
for (lote in 1:10) {
  X = dados[dados$Lote == lote, atributos]
  y = dados$Classe[dados$Lote == lote]
  discriminacao = rbind(discriminacao,
                        data.frame(Lote = lote, Atributo = atributos,
                                   Eta2 = sapply(X, etaQuadrado, y = y)))
}

# ---- Mapa de calor: atributo x lote ----
ggplot(discriminacao, aes(x = factor(Lote), y = factor(Atributo,
                                                      levels = rev(atributos)),
                          fill = Eta2)) +
  geom_tile() +
  scale_fill_viridis_c(limits = c(0, 1)) +
  xlab("Lote") + ylab("Atributo (V1 no topo, V128 embaixo)") +
  theme(axis.text.y = element_blank(), axis.ticks.y = element_blank()) +
  ggtitle("Poder de discriminação (eta²) de cada atributo por lote")
ggsave("figuras/discriminacao_atributos.png", width = 7, height = 8)

# ---- Os 10 atributos mais discriminativos do Lote 1 continuam bons? ----
top10Lote1 = with(subset(discriminacao, Lote == 1),
                  Atributo[order(-Eta2)][1:10])
top10Lote1

resumoDiscriminacao = rbind(
  data.frame(Grupo = "Todos os atributos (mediana)",
             aggregate(Eta2 ~ Lote, data = discriminacao, FUN = median)),
  data.frame(Grupo = "Top 10 do Lote 1 (mediana)",
             aggregate(Eta2 ~ Lote, FUN = median,
                       data = subset(discriminacao, Atributo %in% top10Lote1))))

# Obs.: os Lotes 3 a 5 não possuem Tolueno (5 classes), o que altera o eta²
ggplot(resumoDiscriminacao, aes(x = Lote, y = Eta2, color = Grupo)) +
  geom_line() + geom_point() + ylim(0, 1) +
  scale_x_continuous(breaks = 1:10) +
  ggtitle("Poder de discriminação dos atributos ao longo dos lotes")
ggsave("figuras/discriminacao_lotes.png", width = 8, height = 4.5)

write.csv(discriminacao, "resultados/discriminacao_atributos.csv",
          row.names = FALSE)

rm(lote, X, y, top10Lote1, resumoDiscriminacao)

################################################################################
# 3. PREPARAÇÃO DOS DADOS E CONFIGURAÇÃO EXPERIMENTAL                          #
################################################################################

# ATENÇÃO: não é feito holdout aleatório nem validação cruzada global, pois
# isso levaria dados do futuro para o treinamento (vazamento de dados). A
# divisão respeita a ordem cronológica dos lotes, e a normalização e a seleção
# de características são estimadas sempre apenas com o treinamento da iteração
#
#   Linha de Base : treina no Lote 1            -> testa nos Lotes 2 a 10
#   Expandida     : treina nos Lotes 1..k       -> testa no Lote k+1
#   Deslizante    : treina apenas no Lote k     -> testa no Lote k+1

################################################################################
# 3.1 FUNÇÕES DE PRÉ-PROCESSAMENTO

# Estima os parâmetros do pré-processamento APENAS com o treinamento:
#   - remoção dos atributos sem variância ("zv")
#   - normalização escore-z (média e desvio padrão)
#   - lista de atributos fortemente correlacionados a eliminar (corte = NA
#     desliga a seleção)
#   - pca = TRUE troca a seleção por correlação por PCA com 95% da variância
#     (usado apenas nos experimentos complementares)
ajustarPreProcessamento = function(dadosTreinamento, corte = 0.95, pca = FALSE) {
  if (pca) {
    normalizacaoParametros = preProcess(dadosTreinamento,
                                        method = c("zv", "center", "scale",
                                                   "pca"), thresh = 0.95)
    return(list(normalizacao = normalizacaoParametros, atributos = NULL))
  }

  normalizacaoParametros = preProcess(dadosTreinamento,
                                      method = c("zv", "center", "scale"))
  dadosTreinamento = predict(normalizacaoParametros, dadosTreinamento)

  atributosMantidos = names(dadosTreinamento)
  if (!is.na(corte)) {
    indicesCorrelacaoForte = findCorrelation(cor(dadosTreinamento),
                                             cutoff = corte)
    if (length(indicesCorrelacaoForte) > 0)
      atributosMantidos = atributosMantidos[-indicesCorrelacaoForte]
  }

  return(list(normalizacao = normalizacaoParametros,
              atributos = atributosMantidos))
}

# Apenas APLICA parâmetros já estimados (treinamento ou teste)
aplicarPreProcessamento = function(parametros, dadosEntrada) {
  dadosEntrada = predict(parametros$normalizacao, dadosEntrada)
  if (is.null(parametros$atributos)) return(dadosEntrada)
  return(dadosEntrada[, parametros$atributos, drop = FALSE])
}

# Contagem de amostras por classe, mantendo as 6 classes mesmo quando alguma
# não aparece no conjunto
contarClasses = function(rotulos) {
  as.integer(table(factor(rotulos, levels = nomesClasses)))
}

################################################################################
# 3.2 FUNÇÕES DE TREINAMENTO E AVALIAÇÃO

# Validação cruzada interna, usada só para estimar os hiperparâmetros com os
# dados de treinamento da iteração. O caret estratifica os folds pela classe,
# o que mantém as classes minoritárias em todos os folds
paramsTreinamento = trainControl(method = "cv", number = 5)

# Hiperparâmetros testados na rede neural MLP
#   size  -> número de neurônios na camada oculta
#   decay -> penalização L2 dos pesos (regularização)
grid_mlp = expand.grid(size = c(5, 10), decay = c(0.01, 0.1))

# Treina os dois classificadores e mede o tempo de cada um
treinarModelos = function(dadosTreinamento, rotulosTreinamento) {
  # LDA: gaussiana por classe com covariância COMUM (fronteira linear)
  set.seed(semente)
  tic()
  lda.modelo = train(dadosTreinamento, rotulosTreinamento, method = "lda",
                     trControl = paramsTreinamento)
  tempo = toc(quiet = TRUE)
  tempoLDA = as.numeric(tempo$toc - tempo$tic)

  # MLP: uma camada oculta com ativação sigmoide (fronteira não linear)
  set.seed(semente)
  tic()
  mlp.modelo = train(dadosTreinamento, rotulosTreinamento, method = "nnet",
                     trControl = paramsTreinamento, tuneGrid = grid_mlp,
                     MaxNWts = 20000, maxit = 200, trace = FALSE)
  tempo = toc(quiet = TRUE)
  tempoMLP = as.numeric(tempo$toc - tempo$tic)

  return(list(modelos = list(LDA = lda.modelo, MLP = mlp.modelo),
              tempos  = c(LDA = tempoLDA, MLP = tempoMLP)))
}

# Calcula as medidas de avaliação de um modelo em um lote de teste
#   - classes ausentes no teste ficam com F1 = NA e não entram no F1 Macro
#   - classes presentes no teste e nunca acertadas ficam com F1 = 0
#   - G-mean multiclasse: média geométrica da revocação das classes presentes
#     no lote de teste (He e Garcia, 2009, Seção 4.5). Basta uma classe
#     presente com revocação 0 para o G-mean ser 0
avaliarModelo = function(modelo, dadosTeste, rotulosTeste) {
  predicao = factor(predict(modelo, dadosTeste), levels = nomesClasses)
  res = confusionMatrix(predicao, rotulosTeste)
  f1 = res$byClass[,"F1"]
  f1[is.na(f1) & table(rotulosTeste) > 0] = 0

  classesPresentes = as.vector(table(rotulosTeste) > 0)
  revocacao = res$byClass[classesPresentes, "Sensitivity"]
  gMean = prod(revocacao)^(1 / length(revocacao))

  return(list(acuracia = as.numeric(res$overall["Accuracy"]),
              f1 = as.numeric(f1),
              f1Macro = mean(f1, na.rm = TRUE),
              gMean = gMean,
              matriz = res$table))
}

################################################################################
# 3.3 ESTRUTURAS DE ARMAZENAMENTO DOS RESULTADOS

# Data frame com as medidas de avaliação de todos os experimentos
resultado = data.frame(Estrategia=character(), Classificador=character(),
                       LoteTeste=integer(), AmostrasTreino=integer(),
                       AtributosUsados=integer(), AmostrasTeste=integer(),
                       Acuracia=double(), F1Macro=double(), GMean=double(),
                       TempoTreino=double(), MemoriaTreinoMB=double(),
                       stringsAsFactors = FALSE)

# Data frame com o F1 de cada classe
resultado.classes = data.frame(Estrategia=character(),
                               Classificador=character(), LoteTeste=integer(),
                               Classe=character(), F1=double(),
                               stringsAsFactors = FALSE)

# Data frame com a distribuição das classes em cada conjunto
distribuicao = data.frame(Estrategia=character(), LoteTeste=integer(),
                          Conjunto=character(), Classe=character(),
                          Amostras=integer(), stringsAsFactors = FALSE)

# Hiperparâmetros da MLP escolhidos pela validação cruzada interna
hiperparametros = data.frame(Estrategia=character(), LoteTeste=integer(),
                             size=integer(), decay=double(),
                             stringsAsFactors = FALSE)

# Matrizes de confusão (a chave é Estrategia_Classificador_LoteTeste)
matrizes = list()

################################################################################
# 4. EXPERIMENTO DE REFERÊNCIA (LINHA DE BASE)                                 #
################################################################################

# Treinamento apenas com o Lote 1
dadosTreinamento   = dados[dados$Lote == 1, atributos]
rotulosTreinamento = droplevels(dados$Classe[dados$Lote == 1])

# Pré-processamento estimado no Lote 1
parametrosPreProcessamento = ajustarPreProcessamento(dadosTreinamento)
dadosTreinamento = aplicarPreProcessamento(parametrosPreProcessamento,
                                           dadosTreinamento)
cat("Atributos mantidos após a seleção:", ncol(dadosTreinamento), "\n")

tic("Baseline")
treino = treinarModelos(dadosTreinamento, rotulosTreinamento)
toc()

memoria = as.numeric(object.size(dadosTreinamento)) / 1024^2

# Avaliação sequencial nos Lotes 2 a 10, sem nenhum retreinamento
for (lote in 2:10) {
  rotulosTeste = dados$Classe[dados$Lote == lote]
  dadosTeste   = dados[dados$Lote == lote, atributos]

  # Apenas aplica o pré-processamento estimado no Lote 1
  dadosTeste = aplicarPreProcessamento(parametrosPreProcessamento, dadosTeste)

  for (classificador in c("LDA", "MLP")) {
    aval = avaliarModelo(treino$modelos[[classificador]], dadosTeste,
                         rotulosTeste)

    resultado[nrow(resultado)+1,] = data.frame("Baseline", classificador, lote,
                                               nrow(dadosTreinamento),
                                               ncol(dadosTreinamento),
                                               nrow(dadosTeste), aval$acuracia,
                                               aval$f1Macro, aval$gMean,
                                               treino$tempos[[classificador]],
                                               memoria)
    resultado.classes = rbind(resultado.classes,
                              data.frame(Estrategia = "Baseline",
                                         Classificador = classificador,
                                         LoteTeste = lote,
                                         Classe = nomesClasses, F1 = aval$f1))
    matrizes[[paste("Baseline", classificador, lote, sep = "_")]] = aval$matriz
  }

  hiperparametros[nrow(hiperparametros)+1,] =
    data.frame("Baseline", lote, treino$modelos$MLP$bestTune)

  # Distribuição das classes nos conjuntos desta iteração
  distribuicao = rbind(distribuicao,
    data.frame(Estrategia = "Baseline", LoteTeste = lote,
               Conjunto = "Treinamento", Classe = nomesClasses,
               Amostras = contarClasses(rotulosTreinamento)),
    data.frame(Estrategia = "Baseline", LoteTeste = lote,
               Conjunto = "Teste", Classe = nomesClasses,
               Amostras = contarClasses(rotulosTeste)))
}

rm(dadosTreinamento, rotulosTreinamento, parametrosPreProcessamento, treino,
   memoria)

################################################################################
# 5. VALIDAÇÃO POR FORWARD CHAINING                                            #
################################################################################

################################################################################
# 5.1. ESTRATÉGIA A - JANELA EXPANDIDA

tic("Janela Expandida")

for (k in 1:9) {
  # Treinamento com os Lotes 1 a k e teste no Lote k+1
  dadosTreinamento   = dados[dados$Lote <= k, atributos]
  rotulosTreinamento = droplevels(dados$Classe[dados$Lote <= k])
  dadosTeste         = dados[dados$Lote == k + 1, atributos]
  rotulosTeste       = dados$Classe[dados$Lote == k + 1]

  # Pré-processamento estimado apenas no treinamento e aplicado no teste
  parametrosPreProcessamento = ajustarPreProcessamento(dadosTreinamento)
  dadosTreinamento = aplicarPreProcessamento(parametrosPreProcessamento,
                                             dadosTreinamento)
  dadosTeste       = aplicarPreProcessamento(parametrosPreProcessamento,
                                             dadosTeste)

  # Estimação dos modelos
  treino  = treinarModelos(dadosTreinamento, rotulosTreinamento)
  memoria = as.numeric(object.size(dadosTreinamento)) / 1024^2

  for (classificador in c("LDA", "MLP")) {
    aval = avaliarModelo(treino$modelos[[classificador]], dadosTeste,
                         rotulosTeste)

    resultado[nrow(resultado)+1,] = data.frame("Expandida", classificador,
                                               k + 1, nrow(dadosTreinamento),
                                               ncol(dadosTreinamento),
                                               nrow(dadosTeste), aval$acuracia,
                                               aval$f1Macro, aval$gMean,
                                               treino$tempos[[classificador]],
                                               memoria)
    resultado.classes = rbind(resultado.classes,
                              data.frame(Estrategia = "Expandida",
                                         Classificador = classificador,
                                         LoteTeste = k + 1,
                                         Classe = nomesClasses, F1 = aval$f1))
    matrizes[[paste("Expandida", classificador, k + 1, sep = "_")]] =
      aval$matriz
  }

  hiperparametros[nrow(hiperparametros)+1,] =
    data.frame("Expandida", k + 1, treino$modelos$MLP$bestTune)

  # Distribuição das classes nos conjuntos desta iteração
  distribuicao = rbind(distribuicao,
    data.frame(Estrategia = "Expandida", LoteTeste = k + 1,
               Conjunto = "Treinamento", Classe = nomesClasses,
               Amostras = contarClasses(rotulosTreinamento)),
    data.frame(Estrategia = "Expandida", LoteTeste = k + 1,
               Conjunto = "Teste", Classe = nomesClasses,
               Amostras = contarClasses(rotulosTeste)))

  cat("Expandida - treino: lotes 1 a", k, "- teste: lote", k + 1, "\n")
}

toc()

################################################################################
# 5.2. ESTRATÉGIA B - JANELA DESLIZANTE

tic("Janela Deslizante")

for (k in 1:9) {
  # Treinamento apenas com o Lote k e teste no Lote k+1
  # droplevels: os Lotes 3, 4 e 5 não têm Tolueno, e o caret não aceita uma
  # classe sem nenhuma amostra no treinamento
  dadosTreinamento   = dados[dados$Lote == k, atributos]
  rotulosTreinamento = droplevels(dados$Classe[dados$Lote == k])
  dadosTeste         = dados[dados$Lote == k + 1, atributos]
  rotulosTeste       = dados$Classe[dados$Lote == k + 1]

  # Pré-processamento estimado apenas no treinamento e aplicado no teste
  parametrosPreProcessamento = ajustarPreProcessamento(dadosTreinamento)
  dadosTreinamento = aplicarPreProcessamento(parametrosPreProcessamento,
                                             dadosTreinamento)
  dadosTeste       = aplicarPreProcessamento(parametrosPreProcessamento,
                                             dadosTeste)

  # Estimação dos modelos
  treino  = treinarModelos(dadosTreinamento, rotulosTreinamento)
  memoria = as.numeric(object.size(dadosTreinamento)) / 1024^2

  for (classificador in c("LDA", "MLP")) {
    aval = avaliarModelo(treino$modelos[[classificador]], dadosTeste,
                         rotulosTeste)

    resultado[nrow(resultado)+1,] = data.frame("Deslizante", classificador,
                                               k + 1, nrow(dadosTreinamento),
                                               ncol(dadosTreinamento),
                                               nrow(dadosTeste), aval$acuracia,
                                               aval$f1Macro, aval$gMean,
                                               treino$tempos[[classificador]],
                                               memoria)
    resultado.classes = rbind(resultado.classes,
                              data.frame(Estrategia = "Deslizante",
                                         Classificador = classificador,
                                         LoteTeste = k + 1,
                                         Classe = nomesClasses, F1 = aval$f1))
    matrizes[[paste("Deslizante", classificador, k + 1, sep = "_")]] =
      aval$matriz
  }

  hiperparametros[nrow(hiperparametros)+1,] =
    data.frame("Deslizante", k + 1, treino$modelos$MLP$bestTune)

  # Distribuição das classes nos conjuntos desta iteração
  distribuicao = rbind(distribuicao,
    data.frame(Estrategia = "Deslizante", LoteTeste = k + 1,
               Conjunto = "Treinamento", Classe = nomesClasses,
               Amostras = contarClasses(rotulosTreinamento)),
    data.frame(Estrategia = "Deslizante", LoteTeste = k + 1,
               Conjunto = "Teste", Classe = nomesClasses,
               Amostras = contarClasses(rotulosTeste)))

  cat("Deslizante - treino: lote", k, "- teste: lote", k + 1, "\n")
}

toc()

# Libera objetos que não serão mais usados
rm(dadosTreinamento, rotulosTreinamento, dadosTeste, rotulosTeste,
   parametrosPreProcessamento, treino, memoria, aval, classificador, k, lote)

################################################################################
# 6. EXPERIMENTOS COMPLEMENTARES (LDA)                                         #
################################################################################

# Variações do pré-processamento avaliadas com o LDA, que é rápido e não possui
# hiperparâmetros (por isso method = "none"). Cada variação altera um único
# item do pipeline proposto:
#   Proposta            : log + escore-z + correlação (corte 0.95)
#   Sem log             : dados na escala original
#   Sem correlacao      : mantém todos os atributos
#   Corte 0.99          : seleção por correlação menos agressiva
#   PCA                 : PCA com 95% da variância no lugar da correlação
#   Up-sampling         : replica amostras das classes minoritárias no treino
#   Remocao de outliers : remove do treino as amostras com algum outlier
#                         (regra 1.5 IQR, como no Lab 04)
#
# IMPORTANTE: esta seção é uma análise retrospectiva. Escolher o pipeline final
# pelo melhor resultado aqui seria usar os lotes de teste para tomar decisões
# (vazamento de dados); por isso o pipeline proposto foi fixado antes, com base
# apenas no Lote 1 (Seção 2.3) e no corte padrão de 0.95

configuracoes = c("Proposta", "Sem log", "Sem correlacao", "Corte 0.99", "PCA",
                  "Up-sampling", "Remocao de outliers")

# Lotes de treinamento (do lote Inicio ao lote Fim) de cada iteração
iteracoes = rbind(
  data.frame(Estrategia = "Baseline",   Inicio = 1,   Fim = 1,   LoteTeste = 2:10),
  data.frame(Estrategia = "Expandida",  Inicio = 1,   Fim = 1:9, LoteTeste = 2:10),
  data.frame(Estrategia = "Deslizante", Inicio = 1:9, Fim = 1:9, LoteTeste = 2:10))

resultado.complementar = data.frame(Configuracao=character(),
                                    Estrategia=character(), LoteTeste=integer(),
                                    AmostrasTreino=integer(),
                                    AtributosUsados=integer(),
                                    Acuracia=double(), F1Macro=double(),
                                    GMean=double(),
                                    stringsAsFactors = FALSE)

tic("Experimentos complementares")

for (configuracao in configuracoes) {
  # Escala original apenas na configuração "Sem log"
  if (configuracao == "Sem log") base = dadosBrutos else base = dados

  for (i in 1:nrow(iteracoes)) {
    treinamento = base$Lote >= iteracoes$Inicio[i] & base$Lote <= iteracoes$Fim[i]
    teste       = base$Lote == iteracoes$LoteTeste[i]

    dadosTreinamento   = base[treinamento, atributos]
    rotulosTreinamento = droplevels(base$Classe[treinamento])
    dadosTeste         = base[teste, atributos]
    rotulosTeste       = base$Classe[teste]

    # Remove as linhas com pelo menos um outlier (limites do próprio treino)
    if (configuracao == "Remocao de outliers") {
      outlier_linhas = apply(sapply(dadosTreinamento, function(x)
                                    x %in% boxplot.stats(x)$out), 1, any)
      dadosTreinamento   = dadosTreinamento[!outlier_linhas, ]
      rotulosTreinamento = droplevels(rotulosTreinamento[!outlier_linhas])
    }

    # Pré-processamento estimado apenas no treinamento
    parametrosPreProcessamento = ajustarPreProcessamento(dadosTreinamento,
      corte = switch(configuracao, "Sem correlacao" = NA, "Corte 0.99" = 0.99,
                     0.95),
      pca = configuracao == "PCA")
    dadosTreinamento = aplicarPreProcessamento(parametrosPreProcessamento,
                                               dadosTreinamento)
    dadosTeste       = aplicarPreProcessamento(parametrosPreProcessamento,
                                               dadosTeste)

    # O up-sampling é feito pelo caret só sobre o conjunto de treinamento
    if (configuracao == "Up-sampling") {
      paramsComplementar = trainControl(method = "none", sampling = "up")
    } else {
      paramsComplementar = trainControl(method = "none")
    }

    set.seed(semente)
    lda.modelo = train(dadosTreinamento, rotulosTreinamento, method = "lda",
                       trControl = paramsComplementar)

    aval = avaliarModelo(lda.modelo, dadosTeste, rotulosTeste)
    resultado.complementar[nrow(resultado.complementar)+1,] =
      data.frame(configuracao, iteracoes$Estrategia[i], iteracoes$LoteTeste[i],
                 nrow(dadosTreinamento), ncol(dadosTreinamento),
                 aval$acuracia, aval$f1Macro, aval$gMean)
  }
  cat("Configuração concluída:", configuracao, "\n")
}

toc()

# Quantas amostras a remoção de outliers descarta em cada iteração
subset(resultado.complementar, Configuracao == "Remocao de outliers",
       select = c(Estrategia, LoteTeste, AmostrasTreino))

rm(base, i, treinamento, teste, dadosTreinamento, rotulosTreinamento,
   dadosTeste, rotulosTeste, outlier_linhas, parametrosPreProcessamento,
   paramsComplementar, lda.modelo, aval, configuracao, iteracoes, dadosBrutos)

################################################################################
# 7. RESULTADOS                                                                #
################################################################################

estrategias = c("Baseline", "Expandida", "Deslizante")
resultado$Estrategia = factor(resultado$Estrategia, levels = estrategias)
resultado.classes$Estrategia = factor(resultado.classes$Estrategia,
                                      levels = estrategias)
resultado.classes$Classe = factor(resultado.classes$Classe,
                                  levels = nomesClasses)

# Medidas de avaliação de todas as iterações
resultado

# Desempenho médio por estratégia e classificador
aggregate(cbind(Acuracia, F1Macro, GMean) ~ Estrategia + Classificador,
          data = resultado, FUN = mean)

# Desvio padrão entre os lotes (estabilidade ao longo do tempo)
aggregate(cbind(Acuracia, F1Macro, GMean) ~ Estrategia + Classificador,
          data = resultado, FUN = sd)

# Hiperparâmetros da MLP escolhidos em cada iteração
hiperparametros

# Salva os resultados para a geração de tabelas do relatório
write.csv(resultado, "resultados/metricas_gerais.csv", row.names = FALSE)
write.csv(resultado.classes, "resultados/metricas_por_classe.csv",
          row.names = FALSE)
write.csv(distribuicao, "resultados/distribuicao_treino_teste.csv",
          row.names = FALSE)
write.csv(hiperparametros, "resultados/hiperparametros_mlp.csv",
          row.names = FALSE)
saveRDS(matrizes, "resultados/matrizes_confusao.rds")

################################################################################
# 7.1. DEGRADAÇÃO TEMPORAL DA LINHA DE BASE

ggplot(subset(resultado, Estrategia == "Baseline"),
       aes(x = LoteTeste, y = Acuracia, color = Classificador)) +
  geom_line() + geom_point() + ylim(0, 1) +
  scale_x_continuous(breaks = 2:10) +
  ggtitle("Degradação do modelo treinado apenas no Lote 1")
ggsave("figuras/baseline_degradacao.png", width = 8, height = 4.5)

################################################################################
# 7.2. COMPARAÇÃO ENTRE AS ESTRATÉGIAS

ggplot(resultado, aes(x = LoteTeste, y = Acuracia, color = Estrategia)) +
  geom_line() + geom_point() + ylim(0, 1) +
  facet_wrap(~ Classificador) +
  scale_x_continuous(breaks = 2:10) +
  ggtitle("Acurácia por lote de teste")
ggsave("figuras/comparacao_acuracia.png", width = 10, height = 4.5)

ggplot(resultado, aes(x = LoteTeste, y = F1Macro, color = Estrategia)) +
  geom_line() + geom_point() + ylim(0, 1) +
  facet_wrap(~ Classificador) +
  scale_x_continuous(breaks = 2:10) +
  ggtitle("F1-Score Macro por lote de teste")
ggsave("figuras/comparacao_f1macro.png", width = 10, height = 4.5)

# G-mean: cai a 0 sempre que alguma classe presente no lote não é reconhecida
ggplot(resultado, aes(x = LoteTeste, y = GMean, color = Estrategia)) +
  geom_line() + geom_point() + ylim(0, 1) +
  facet_wrap(~ Classificador) +
  scale_x_continuous(breaks = 2:10) +
  ggtitle("G-mean por lote de teste")
ggsave("figuras/comparacao_gmean.png", width = 10, height = 4.5)

################################################################################
# 7.3. F1 POR CLASSE AO LONGO DOS LOTES

# Mostra quais gases sofrem mais com o drift em cada estratégia
ggplot(subset(resultado.classes, !is.na(F1)),
       aes(x = LoteTeste, y = F1, color = Classe)) +
  geom_line() + geom_point(size = 1) + ylim(0, 1) +
  facet_grid(Classificador ~ Estrategia) +
  scale_x_continuous(breaks = 2:10) +
  ggtitle("F1 por classe e lote de teste")
ggsave("figuras/f1_por_classe.png", width = 12, height = 6)

# F1 médio de cada classe
aggregate(F1 ~ Classe + Estrategia + Classificador, data = resultado.classes,
          FUN = mean)

################################################################################
# 7.4. MATRIZES DE CONFUSÃO (Lote 2 x Lote 10)

# Matrizes do início e do fim do experimento, em percentual da classe real
# (cada coluna soma 100%, ou seja, a diagonal é a revocação de cada classe)
dfMatrizes = data.frame()
for (estrategia in estrategias) {
  for (classificador in c("LDA", "MLP")) {
    for (lote in c(2, 10)) {
      m = as.data.frame(matrizes[[paste(estrategia, classificador, lote,
                                        sep = "_")]])
      totalClasse  = tapply(m$Freq, m$Reference, sum)
      m$Percentual = 100 * m$Freq / totalClasse[as.character(m$Reference)]
      m$Estrategia    = estrategia
      m$Classificador = classificador
      m$Lote          = paste("Lote", lote)
      dfMatrizes = rbind(dfMatrizes, m)
    }
  }
}
dfMatrizes$Estrategia = factor(dfMatrizes$Estrategia, levels = estrategias)
dfMatrizes$Lote = factor(dfMatrizes$Lote, levels = c("Lote 2", "Lote 10"))

for (classificador in c("LDA", "MLP")) {
  grafico = ggplot(subset(dfMatrizes, Classificador == classificador),
                   aes(x = Reference, y = Prediction, fill = Percentual)) +
    geom_tile(color = "white") +
    geom_text(aes(label = round(Percentual)), size = 2.5) +
    scale_fill_gradient(low = "white", high = "steelblue", limits = c(0, 100)) +
    facet_grid(Estrategia ~ Lote) +
    xlab("Classe real") + ylab("Classe predita") +
    theme(axis.text.x = element_text(angle = 45, hjust = 1)) +
    ggtitle(paste("Matrizes de confusão (% da classe real) -", classificador))
  print(grafico)
  ggsave(paste0("figuras/matrizes_confusao_", tolower(classificador), ".png"),
         grafico, width = 9, height = 10)
}

# Revocação de cada classe no Lote 2 e no Lote 10
revocacao = subset(dfMatrizes, Reference == Prediction,
                   select = c(Estrategia, Classificador, Lote, Reference,
                              Percentual))
names(revocacao)[4] = "Classe"
revocacao = reshape(revocacao, idvar = c("Estrategia", "Classificador",
                                         "Classe"),
                    timevar = "Lote", direction = "wide")
revocacao$Variacao = revocacao$`Percentual.Lote 10` -
                     revocacao$`Percentual.Lote 2`
revocacao[order(revocacao$Variacao), ]

# Pares de gases mais confundidos no Lote 10
confusoes = subset(dfMatrizes, Lote == "Lote 10" & Reference != Prediction &
                   Freq > 0,
                   select = c(Estrategia, Classificador, Reference, Prediction,
                              Freq, Percentual))
confusoes = confusoes[order(-confusoes$Percentual), ]
head(confusoes, 15)

write.csv(revocacao, "resultados/revocacao_lote2_lote10.csv", row.names = FALSE)
write.csv(confusoes, "resultados/confusoes_lote10.csv", row.names = FALSE)

# Matrizes da MLP com Janela Expandida no console
matrizes[["Expandida_MLP_2"]]
matrizes[["Expandida_MLP_10"]]

rm(estrategia, classificador, lote, m, totalClasse, grafico)

################################################################################
# 7.5. CUSTO COMPUTACIONAL (TEMPO E MEMÓRIA)

ggplot(subset(resultado, Estrategia != "Baseline"),
       aes(x = LoteTeste, y = TempoTreino, color = Estrategia)) +
  geom_line() + geom_point() +
  facet_wrap(~ Classificador, scales = "free_y") +
  scale_x_continuous(breaks = 2:10) +
  ylab("Tempo de treinamento (s)") +
  ggtitle("Tempo de treinamento por iteração")
ggsave("figuras/tempo_treinamento.png", width = 10, height = 4.5)

# Tempo total, memória máxima do conjunto de treinamento e desempenho médio
custo = merge(
  aggregate(TempoTreino ~ Estrategia + Classificador, FUN = sum,
            data = subset(resultado, Estrategia != "Baseline")),
  aggregate(cbind(MemoriaTreinoMB, F1Macro, GMean) ~ Estrategia +
              Classificador,
            FUN = function(x) c(Max = max(x), Media = mean(x)),
            data = subset(resultado, Estrategia != "Baseline")))
custo = do.call(data.frame, custo)
custo[, c("Estrategia", "Classificador", "TempoTreino", "MemoriaTreinoMB.Max",
          "F1Macro.Media", "GMean.Media")]

write.csv(custo, "resultados/custo_computacional.csv", row.names = FALSE)

################################################################################
# 7.6. TABELAS DE TREINAMENTO E TESTE DO FORWARD CHAINING

# Uma linha por iteração e uma coluna por classe
tabelaTreinoTeste = reshape(distribuicao,
                            idvar = c("Estrategia", "LoteTeste", "Conjunto"),
                            timevar = "Classe", direction = "wide")
names(tabelaTreinoTeste) = sub("Amostras.", "", names(tabelaTreinoTeste))
tabelaTreinoTeste$Total = rowSums(tabelaTreinoTeste[, nomesClasses])
rownames(tabelaTreinoTeste) = NULL

for (estrategia in estrategias) {
  cat("\n", estrategia, "\n")
  print(subset(tabelaTreinoTeste, Estrategia == estrategia, select = -Estrategia))
}

write.csv(tabelaTreinoTeste, "resultados/tabela_treino_teste.csv",
          row.names = FALSE)

rm(estrategia)

################################################################################
# 7.7. EXPERIMENTOS COMPLEMENTARES

resultado.complementar$Configuracao = factor(resultado.complementar$Configuracao,
                                             levels = rev(configuracoes))
resultado.complementar$Estrategia = factor(resultado.complementar$Estrategia,
                                           levels = estrategias)

resumoComplementar = aggregate(cbind(Acuracia, F1Macro, GMean) ~ Configuracao +
                                 Estrategia, data = resultado.complementar,
                               FUN = mean)
resumoComplementar[order(resumoComplementar$Estrategia,
                         -resumoComplementar$F1Macro), ]

ggplot(resumoComplementar, aes(x = Configuracao, y = F1Macro,
                               fill = Estrategia)) +
  geom_bar(stat = "identity", position = "dodge") +
  coord_flip() + ylim(0, 1) +
  xlab("") + ylab("F1 Macro médio") +
  ggtitle("Variações do pré-processamento (LDA)")
ggsave("figuras/experimentos_complementares.png", width = 9, height = 5)

write.csv(resultado.complementar, "resultados/experimentos_complementares.csv",
          row.names = FALSE)
