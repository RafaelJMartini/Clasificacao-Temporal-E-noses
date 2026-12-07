# Classificação Temporal e Mitigação de Concept Drift em Sensores de Gás

Projeto de Aprendizado de Máquina em **R** que classifica gases a partir de um nariz eletrônico (*e-nose*) e avalia como o desempenho dos modelos se degrada com o tempo devido ao *sensor drift* (*concept drift*).

## Contexto

O dispositivo utiliza uma matriz de 16 sensores semicondutores de óxido metálico (MOS). Ao entrar em contato com um gás, a resistência elétrica de cada sensor se altera, gerando uma "impressão digital olfativa" da substância.

Sensores físicos sofrem degradação contínua: o aquecimento constante (acima de 300 °C), as flutuações de umidade e a contaminação da camada de óxido mudam a resposta elétrica ao longo do tempo. Assim, a assinatura elétrica da Amônia no mês 1 é estatisticamente diferente da do mês 36, e um modelo que não é atualizado perde acurácia com o passar dos meses.

O objetivo é percorrer o ciclo completo de um problema real de ML, enfrentando a quebra da premissa de distribuição estática e comparando estratégias adaptativas de treinamento.

## Base de dados

[Gas Sensor Array Drift Dataset](https://archive.ics.uci.edu/dataset/270/gas+sensor+array+drift+dataset) (UCI Machine Learning Repository), de Vergara et al. (2012).

| Item | Descrição |
|---|---|
| Janela temporal | 36 meses, organizados cronologicamente em 10 lotes (*batches*) |
| Volume | 13.910 medições |
| Classes (6 gases) | Etanol, Etileno, Amônia, Acetaldeído, Acetona e Tolueno |
| Atributos | 128 variáveis contínuas: 16 sensores × 8 características da curva de resposta (amplitude em estado estacionário e dinâmica transiente de subida e recuperação) |

Os arquivos estão no formato LIBSVM (`classe indice:valor indice:valor ...`).

## Metodologia

A avaliação respeita a ordem temporal dos dados, e **não** utiliza K-Fold Cross-Validation tradicional nem divisão aleatória global, pois isso causaria vazamento de dados (*data leakage*) do futuro para o passado.

Três abordagens são comparadas:

| Estratégia | Treino na iteração *k* (*k* = 1…9) | Teste |
|---|---|---|
| **Linha de Base** | Lote 1 (fixo, sem retreinamento) | Lotes 2 a 10 |
| **Janela Expandida** | Lotes 1 a *k* | Lote *k*+1 |
| **Janela Deslizante** | Lote *k* | Lote *k*+1 |

Regras seguidas no código:

- **Transformação logarítmica:** os atributos têm caudas muito longas, então todos passam por `sign(x) * log(1 + |x|)`. A transformação é feita elemento a elemento e não estima nenhum parâmetro, portanto não causa vazamento. A decisão foi tomada olhando apenas a assimetria do Lote 1.
- **Pré-processamento isolado:** normalização (escore-z), remoção de atributos constantes e seleção por correlação (corte 0,95) são ajustadas apenas com o treinamento de cada iteração e somente aplicadas ao teste (`ajustarPreProcessamento()` / `aplicarPreProcessamento()`).
- **Classes ausentes:** os Lotes 3, 4 e 5 não têm Tolueno; os rótulos de treinamento passam por `droplevels()` para o `caret` aceitar o treino na Janela Deslizante.
- **Tuning sem vazamento:** a validação cruzada para estimar hiperparâmetros é feita estritamente dentro do conjunto de treinamento da iteração.
- **Reprodutibilidade:** todas as rotinas aleatórias usam `set.seed()` com a semente definida no topo do script.

### Classificadores

Dois classificadores de famílias distintas, ambos via `caret`:

- **LDA** (`method = "lda"`): linear, generativo e paramétrico.
- **MLP** (`method = "nnet"`): rede neural não linear, discriminativa.

### Métricas

Acurácia, F1-Score Macro e G-mean multiclasse (média geométrica da revocação das classes presentes no lote de teste) por lote de teste, além do F1 por classe e das matrizes de confusão. Também são registrados o tempo de treinamento e o tamanho em memória do conjunto de treinamento de cada iteração.

### Análise exploratória do drift

Antes da modelagem, o script mede o deslocamento das distribuições entre os lotes: estatísticas descritivas (Lotes 1, 5 e 10), boxplots e densidades por lote, deslocamento padronizado das médias de cada classe em relação ao Lote 1, outliers por lote (limites do próprio lote x limites do Lote 1), correlação entre atributos, PCA ajustada no Lote 1 com todos os lotes projetados e poder de discriminação (eta²) de cada atributo por lote.

### Experimentos complementares

Com o LDA, o pipeline proposto é comparado a variações que alteram um único item: sem log, sem seleção por correlação, corte 0,99, PCA, up-sampling das classes minoritárias e remoção de outliers (regra 1,5 IQR). É uma análise retrospectiva. O pipeline final foi fixado antes dela, porque escolhê-lo pelo resultado nos lotes de teste seria vazamento.

## Estrutura do repositório

```
.
├── main.r                 # Pipeline completo (carga, preparação, experimentos e resultados)
├── Dataset/               # Arquivos batch1.dat ... batch10.dat (não versionada)
├── figuras/               # Gráficos gerados pelo script
├── resultados/            # Tabelas e objetos gerados pelo script
└── README.md
```

As pastas `figuras/` e `resultados/` são criadas automaticamente na execução.

## Como executar

### 1. Requisitos

- [R](https://cran.r-project.org/) (versão 4.x recomendada) e, de preferência, o [RStudio](https://posit.co/download/rstudio-desktop/).
- Pacotes R: `caret`, `ggplot2`, `tictoc`, `corrplot`. O `caret` usa os pacotes `MASS` (LDA) e `nnet` (MLP), que acompanham a instalação padrão do R.

```r
install.packages(c("caret", "ggplot2", "tictoc", "corrplot"))
```

### 2. Dados

Baixe o dataset no [repositório da UCI](https://archive.ics.uci.edu/dataset/270/gas+sensor+array+drift+dataset) e coloque os 10 arquivos na pasta `Dataset/`, na raiz do projeto:

```
Dataset/batch1.dat
Dataset/batch2.dat
...
Dataset/batch10.dat
```

### 3. Execução

1. Abra o `main.r` no RStudio.
2. Defina o diretório de trabalho como a raiz do projeto (a pasta que contém `Dataset/`), por exemplo com `Session > Set Working Directory > To Source File Location` ou descomentando e ajustando a linha `#setwd("")` no início do script.
3. Execute o script inteiro (`Ctrl + Shift + Enter`, ou `Source`).

> **Tempo de execução:** o treinamento da MLP com validação cruzada interna nas janelas maiores (principalmente na Janela Expandida) pode levar vários minutos. O progresso é impresso no console e o tempo de cada etapa é medido com `tictoc`.

### 4. Saídas

**Análise exploratória**

| Arquivo | Conteúdo |
|---|---|
| `figuras/distribuicao_classes_lote.png` | Distribuição das classes em cada lote |
| `figuras/amostras_por_lote.png` | Tamanho e composição de cada lote |
| `figuras/transformacao_log.png` | Atributo V1 do Lote 1 na escala original e logarítmica |
| `figuras/boxplot_v1_lotes.png` | Boxplot do atributo V1 por lote e classe |
| `figuras/densidade_acetona.png` | Densidade dos atributos DR da Acetona nos Lotes 1, 5 e 10 |
| `figuras/deslocamento_medias.png` | Deslocamento padronizado das médias de cada classe em relação ao Lote 1 |
| `figuras/outliers_lote.png` | % de amostras com outlier por lote |
| `figuras/correlacao_lote1.png` | Matriz de correlação dos 128 atributos (Lote 1) |
| `figuras/correlacao_sensores_dr.png` | Correlação do atributo DR entre os 16 sensores |
| `figuras/pca_lotes.png` | PCA ajustada no Lote 1 com todos os lotes projetados |
| `figuras/pca_classes_por_lote.png` | Projeção PCA separada por lote, colorida por classe |
| `figuras/pca_trajetoria_centroides.png` | Trajetória dos centróides de cada classe ao longo dos lotes |
| `figuras/discriminacao_atributos.png` | Mapa de calor do eta² de cada atributo por lote |
| `figuras/discriminacao_lotes.png` | Eta² mediano por lote |
| `resultados/descricao_atributos.csv` | Sensor e característica de cada atributo |
| `resultados/distribuicao_classes_lote.csv` | Amostras por classe em cada lote |
| `resultados/estatisticas_descritivas.csv` | Média, mediana, DP, mínimo e máximo (Lotes 1, 5 e 10) |
| `resultados/deslocamento_medias.csv` | Deslocamento das médias por classe e lote |
| `resultados/outliers_lote.csv` | % de amostras com outlier por lote |
| `resultados/correlacao_lotes.csv` | Pares com \|r\| > 0,95 e atributos removidos por lote |
| `resultados/discriminacao_atributos.csv` | Eta² de cada atributo por lote |

**Experimentos e resultados**

| Arquivo | Conteúdo |
|---|---|
| `figuras/baseline_degradacao.png` | Degradação temporal do modelo treinado só no Lote 1 |
| `figuras/comparacao_acuracia.png` | Acurácia por lote de teste, comparando as três estratégias |
| `figuras/comparacao_f1macro.png` | F1 Macro por lote de teste, comparando as três estratégias |
| `figuras/comparacao_gmean.png` | G-mean por lote de teste, comparando as três estratégias |
| `figuras/f1_por_classe.png` | F1 de cada gás ao longo dos lotes |
| `figuras/matrizes_confusao_lda.png` / `_mlp.png` | Matrizes de confusão (Lote 2 x Lote 10) em % da classe real |
| `figuras/tempo_treinamento.png` | Tempo de treinamento por iteração |
| `figuras/experimentos_complementares.png` | F1 Macro médio das variações do pré-processamento (LDA) |
| `resultados/metricas_gerais.csv` | Acurácia, F1 Macro, G-mean, tempo e memória de todas as iterações |
| `resultados/metricas_por_classe.csv` | F1 por classe em cada iteração |
| `resultados/distribuicao_treino_teste.csv` | Amostras por classe nos conjuntos de treino e teste (formato longo) |
| `resultados/tabela_treino_teste.csv` | A mesma contagem, com uma coluna por classe (tabela da Seção 8) |
| `resultados/hiperparametros_mlp.csv` | `size` e `decay` escolhidos pela validação cruzada interna |
| `resultados/revocacao_lote2_lote10.csv` | Revocação de cada classe no Lote 2 e no Lote 10 |
| `resultados/confusoes_lote10.csv` | Pares de gases mais confundidos no Lote 10 |
| `resultados/custo_computacional.csv` | Tempo total, memória máxima, F1 Macro e G-mean médios por estratégia |
| `resultados/experimentos_complementares.csv` | Resultados das variações do pré-processamento |
| `resultados/matrizes_confusao.rds` | Lista com as matrizes de confusão (`readRDS()` para carregar) |

## Referência

Vergara, A., Vembu, S., Ayhan, T., Ryan, M. A., Homer, M. L., Huerta, R. (2012). *Chemical gas sensor drift compensation using classifier ensembles*. Sensors and Actuators B: Chemical, 166–167, 320–329.
