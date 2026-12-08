# Referências pesquisadas (sessão de 07/12/2026)

Referências levantadas para o relatório, com o que cada uma **de fato** sustenta. "Lida" significa que o texto foi conferido; "não lida" significa que só os dados bibliográficos foram confirmados. Antes de citar uma referência não lida, leia o trecho.

**DOIs conferidos em 08/12/2026** (Crossref/DataCite): todos os DOIs deste arquivo existem e título, periódico, volume, número, páginas e ano batem. Inclui o dataset UCI (10.24432/C5RP6W, autor Alexander Vergara, 2012), Rodriguez-Lujan et al. 2014 (10.1016/j.chemolab.2013.10.012, Chemom. Intell. Lab. Syst. 130, 123–134) e as páginas do Zhang & Zhang (1790–1801). Correções: Gutierrez-Osuna & Nagle (1999) tem DOI 10.1109/3477.790446 e páginas **626–632** (não 631); Riani & Atkinson (2001) tem DOI 10.1198/106186001317114965.

## Métricas de desempenho (Seção 3)

### He & Garcia (2009) — LIDA (PDF via CAPES)
HE, H.; GARCIA, E. A. Learning from imbalanced data. *IEEE Transactions on Knowledge and Data Engineering*, v. 21, n. 9, p. 1263–1284, 2009. DOI: 10.1109/TKDE.2008.239.

- p. 1276 (Seção 4.1): acurácia e taxa de erro "podem enganar" com dados desbalanceados (exemplo 95%/5%).
- p. 1277: precisão, revocação, F-measure (β = 1) e G-mean como métricas "frequently adopted"; a F-measure é mais informativa que a acurácia, **mas continua sensível à distribuição**; a revocação não depende da distribuição das classes.
- p. 1279 (Seção 4.5): G-mean multiclasse de Sun et al. = média geométrica das revocações de todas as classes.
- p. 1280–1281 (Seção 5.4): "imbalanced concept drifting" em fluxos de dados (útil na introdução/trabalhos futuros).
- **Não diz:** nada sobre F1 Macro, nem que o G-mean é "recomendado".

### Opitz & Burst (2019) — LIDA (arXiv, sem revisão por pares)
OPITZ, J.; BURST, S. Macro F1 and Macro F1. *arXiv preprint* arXiv:1911.03347, 2019. DOI: 10.48550/arXiv.1911.03347.

- Seção 3: "'Macro F1' is often used in situations where classes are unevenly distributed."
- Seção 4: recomenda a **média dos F1 por classe** (a fórmula usada no código, `mean(f1)`), porque a outra versão (F1 das médias) pode dar notas altas enganosas, "likely to happen when the data set is imbalanced"; pede que se indique qual fórmula foi usada.

### Grandini, Bagli & Visani (2020) — LIDA até a Seção 5.1 (arXiv)
GRANDINI, M.; BAGLI, E.; VISANI, G. Metrics for multi-class classification: an overview. *arXiv preprint* arXiv:2008.05756, 2020. DOI: 10.48550/arXiv.2008.05756.

- Seção 2: "Accuracy tends to hide strong classification errors for classes with few units".
- Seção 4.2.1: no Macro F1 "each class has the same weight in the average".
- **Cuidado:** a fórmula de Macro F1 dele (Eq. 16) é a média harmônica de macro-precisão e macro-revocação, **diferente** da usada no código.

### Sokolova & Lapalme (2009) — NÃO LIDA (sem acesso)
SOKOLOVA, M.; LAPALME, G. A systematic analysis of performance measures for classification tasks. *Information Processing & Management*, v. 45, n. 4, p. 427–437, 2009. DOI: 10.1016/j.ipm.2009.03.002.
- Tentar via CAPES/CAFe (ScienceDirect). Não citar sem ler.

### Branco, Torgo & Ribeiro (2016) — NÃO LIDA (acesso aberto)
BRANCO, P.; TORGO, L.; RIBEIRO, R. P. A survey of predictive modeling on imbalanced domains. *ACM Computing Surveys*, v. 49, n. 2, art. 31, 2016. DOI: 10.1145/2907070. Cópia gratuita: arXiv 1505.01658.

### Korycki & Krawczyk (2021) — LIDA (não serve para F1 Macro)
KORYCKI, Ł.; KRAWCZYK, B. Concept drift detection from multi-class imbalanced data streams. *arXiv preprint* arXiv:2104.10228, 2021. DOI: 10.48550/arXiv.2104.10228. Publicado no 37th IEEE ICDE 2021 (pegar páginas/DOI no IEEE Xplore).
- Não menciona F1. Usa pmAUC e pmGM. Serve para: monitorar o desempenho **por classe** sob drift; trabalhos futuros (detecção automática de drift).

## Referencial bibliográfico (Seção 4)

| Ref. | Citação | DOI |
|---|---|---|
| Vergara et al. (2012) | Chemical gas sensor drift compensation using classifier ensembles. *Sensors and Actuators B: Chemical*, v. 166–167, p. 320–329. | 10.1016/j.snb.2012.01.074 |
| Liu et al. (2014) | Drift compensation for electronic nose by semi-supervised domain adaption. *IEEE Sensors Journal*, v. 14, n. 3, p. 657–665. | 10.1109/JSEN.2013.2285919 |
| Zhang & Zhang (2015) | Domain adaptation extreme learning machines for drift compensation in E-nose systems. *IEEE Trans. Instrumentation and Measurement*, v. 64, n. 7, p. 1790–1801. | 10.1109/TIM.2014.2367775 (grátis: arXiv 1505.06405) |

- Os valores da Tabela 2 do relatório para [1], [9], [10] e [11] vêm da tabela comparativa de Zhang & Zhang (2015): conferir cada número no arXiv.

### Busca de 07/12/2026: trabalhos com preparação parecida (Seção 4 e item "Comparação" da Seção 5)

#### Vergara et al. (2012) — LIDO (texto colado pelo usuário em 07/12/2026)
- Seção 2.3: ΔR (Eq. 1), ||ΔR|| (Eq. 2) e ema_α (Eq. 3) máx. na subida e mín. na descida, α ∈ {0,001; 0,01; 0,1} → 8 × 16 = 128. Linha de base subtraída de cada registro; amostragem de 100 Hz.
- Seção 4: "The features in the training and test datasets were scaled appropriately to lie between −1 and +1." SVM RBF um-contra-um (LibSVM); γ ∈ [2⁻¹⁰, 2⁵] e C ∈ [2⁻⁵, 2¹⁰] por validação cruzada de 10 folds. Meses agrupados em 10 lotes (Tabela 4) para ter amostras suficientes por classe.
- Ensemble (Algoritmo 1, Eq. 5): um SVM por lote, pesos = acurácia no lote mais recente, voto majoritário ponderado.
- Settings: 1 = treino no lote anterior (o texto diz "previous month"); 2 = ensemble; 3 = ensemble com pesos uniformes; 4 = Setting 1 + correção de componentes (PCA) no teste, reportando **o melhor dos 6 gases de referência em cada lote** (escolha pelo teste).
- Tabela 5: SVM treinado em cada lote e testado nos seguintes. Médias calculadas: Lote 1 fixo = **38,94%**; lote anterior (diagonal) = **68,01%** (iguais ao "SVM-rbf" de Zhang & Zhang).
- O ensemble só aparece em gráfico (Fig. 5); os 80,04% de Zhang & Zhang são leitura desse gráfico. Ensemble melhor que o Setting 1 em t = 4, 5, 6, 9, 10; comparável em 3 e 8; pior só em 7; melhor que o Setting 3 em todos.
- Afirmam, sem mostrar resultado: "If we were to train an SVM using the entire data until a time point t, then the performance would degrade even further."
- Só acurácia; não há F1. O "88%/85%" do enunciado não está no artigo.
- Intervalo antes do Lote 10: "five months" na Seção 2.2 e "6-month gap" na conclusão.

Fontes secundárias (antes da leitura):
- Zhang & Zhang (2015), Seção IV: "We strictly follow the experimental setup in [26]" ([26] = Vergara). Os dois protocolos que eles seguem:
  - "Setting-1: Take batch 1 (source domain) as fixed training set and tested on batch K, K=2,...,10" (= Linha de Base).
  - "Setting-2: The training set (source domain) is dynamically changed with batch K-1 and tested on batch K (target domain), K=2,...,10." (= Janela Deslizante).
- Tabela III de Zhang & Zhang: o "Ensemble" de Vergara [26] no Setting 2 tem acurácia média **80,04%** (por lote, 1→2 a 9→10: 74,40; 88,00; 92,50; 94,00; 69,00; 69,50; 91,00; 77,00; 65,00).
- Liu & Tang (2013) e Liu, Chu & Tang (2015): Vergara usou um ensemble de SVMs com pesos dados pela acurácia no lote mais recente; 16 sensores Figaro (TGS2600, TGS2602, TGS2610, TGS2620, quatro de cada); vetor de 128 características.
- Página da UCI (recomendação dos autores do dataset): escalar os atributos do treino para [-1, 1].
- **Conferir no original:** se o artigo relata F1 (as fontes secundárias só mostram acurácia); a normalização exata; a grade de C e γ do SVM; o número "88%" do exemplo do enunciado.

#### Zhang & Zhang (2015) — LIDAS as Seções IV e V (arXiv)
ZHANG, L.; ZHANG, D. Domain adaptation extreme learning machines for drift compensation in E-nose systems. *IEEE Transactions on Instrumentation and Measurement*, v. 64, n. 7, p. 1790–1801, 2015. DOI: 10.1109/TIM.2014.2367775 (impresso no rodapé do preprint).
- Preparação: "The features are scaled appropriately to lie in interval (-1,1)." Não diz se a escala é ajustada só no treino. Sem seleção de atributos.
- Classificadores: ELM, DAELM-S, DAELM-T (usam algumas amostras rotuladas do lote de teste), comparados com SVM-rbf, SVM-gfk, SVM-comgfk, ML-rbf, ML-comgfk, CC-PCA, ELM-rbf e o ensemble de Vergara.
- Métrica: só acurácia. ELM e DAELM rodados 10 vezes e reportada a média.
- Acurácia média: Setting 1, SVM-rbf 38,94%, ELM-rbf 57,93%, DAELM-T(50) 91,86%; Setting 2, SVM-rbf 68,01%, Ensemble [Vergara] 80,04%, DAELM-T(50) 91,82%.

#### Zhao et al. (2019) — LIDO (PDF da MDPI) — o mais parecido com o pipeline do projeto
ZHAO, X.; LI, P.; XIAO, K.; MENG, X.; HAN, L.; YU, C. Sensor drift compensation based on the improved LSTM and SVM multi-class ensemble learning models. *Sensors*, v. 19, n. 18, art. 3844, 2019. DOI: 10.3390/s19183844. Acesso aberto.
- Seção 2: "the dataset is processed based on the correlational analysis coefficient, and the dataset will then be done in a normalization process." O tipo de normalização não é especificado.
- Seção 2.3: seleção por correlação de Pearson; "one of the variables with g > 0.9 is removed from the variable and only one of the variables is reserved". **Mas:** "Correlation analysis is performed on the entire dataset" (todos os lotes juntos, antes da divisão treino/teste). Diferença em relação ao projeto, que refaz a seleção só no treino de cada iteração.
- Seção 4.2.2: "Setting 1: Use batch (k - 1) as the training set and batch k as the testing set" (= JD); Settings 3 e 4 = Settings 1 e 2 com a seleção por correlação.
- **Inconsistência no Setting 2:** a lista diz "data from only the previous month", mas o parágrafo seguinte diz "we set all of the data before the latest batch as the training set in Setting 2" (treino acumulado, parecido com a JE).
- O ILS combina 4 SVMs e 4 LSTMs, um de cada Setting (datasets 1–4), por voto ponderado normalizado. Tabela 6: SVM no Setting 4 (Setting 2 + correlação) com média de 83,1%.
- Seção 4.2.2 A: kernel (sigmoide, linear, polinomial) e C (2⁻⁵ a 2¹⁰) escolhidos "compar[ing] the classification accuracy rate", logo após falar da acurácia nos lotes de teste: sugere escolha pelo teste (possível vazamento).
- Tabela 5: SVM treinado só no Lote 1 (= LB) cai de 60,3% (Lote 2) para 40,7% (Lote 10).
- Classificadores: SVM, LSTM, LSTM com função de perda modificada e o ensemble ILS (voto ponderado normalizado). Métrica: só acurácia.
- Tabela 10: ILS com média 89,3% nos Lotes 2–10. **Inconsistência:** a conclusão diz "average accuracy 83.4%".
- A escolha do kernel e do C do SVM é feita "compar[ing] the classification accuracy rate"; não fica claro em qual conjunto.

#### Liu, Chu & Tang (2015) — LIDO parcialmente (MDPI, aberto)
LIU, H.; CHU, R.; TANG, Z. Metal oxide gas sensor drift compensation using a two-dimensional classifier ensemble. *Sensors*, v. 15, n. 5, p. 10180–10193, 2015. DOI: 10.3390/s150510180.
- Seção 3.2: "The features in the training and test datasets were scaled appropriately to [−1 1]." C e γ do SVM por "10-fold cross-validation" com grade, usando o mesmo intervalo de Vergara.
- Treino/teste: "the first T datasets were used for training and subsequent datasets were used for testing" (T = 1..5; parecido com a JE, mas testa em todos os lotes seguintes); "the test datasets were not used in any way for training the classifiers."
- Excluem o Tolueno ("data for toluene are lacking for nearly one year"); só 5 gases. Métrica: acurácia com IC de 95%; resultados só em figuras.
- LIDO INTEIRO em 08/12/2026 (texto colado pelo usuário). Ensemble 2D (Seção 3.1, Algoritmo 2):
  - 1ª dimensão: para cada lote S_t, k(k−1)/2 SVMs par a par (um contra um; 10 pares com 5 gases); peso w_ij = acurácia do par no lote mais recente S_T; os pares ponderados são combinados (acoplamento de Wu et al., r_ij → w_ij·r_ij, o mesmo do LibSVM) num SVM multiclasse f_t.
  - 2ª dimensão: os T SVMs multiclasse f_1..f_T (um por lote) são combinados pelo Algoritmo 1 com peso l_t = acurácia de f_t em S_T, normalizado.
  - Comparação (Fig. 2): SVM único e ANN única treinados só em S_T; ensembles 1D (pesos uniformes, Vergara [18], Wang [19], "MLP ensemble in Ref. [20]" = Amini et al.) e o 2D treinados em S_1..S_T, com pesos estimados em S_T.
  - Seção 3.3–3.4: "pre-aging" (2 métodos) para estabilizar os pesos de 2ª dimensão. A variância dos pesos (Tabela 1) mede a estabilidade dos pesos, não o desempenho de classificação.
  - Intervalo de 5 meses entre S9 e S10, com contaminação dos sensores.

#### Liu & Tang (2013) — LIDO parcialmente (MDPI, aberto)
LIU, H.; TANG, Z. Metal oxide gas sensor drift compensation using a dynamic classifier ensemble based on fitting. *Sensors*, v. 13, n. 7, p. 9160–9173, 2013. DOI: 10.3390/s130709160.
- Mesmas 128 características; Tolueno excluído. Normalização não descrita no trecho lido.
- Treino nos Lotes 1–5 e teste nos Lotes 6–10 (e variações 1–6, 1–7, 1–8). SVM RBF (LibSVM). "The classification accuracies were found to increase as the time span of the training dataset increased."

#### Zheng & Paiva (2021) — ver seção "Transformação logarítmica": normalização mín.–máx. ajustada no Lote 1 e aplicada a todos os lotes (equivale a ajustar só no treino da LB).

## Transformação logarítmica (caso volte a ser usada)

O log foi removido do pipeline em 07/12/2026. Estas referências ficam guardadas caso a decisão seja revertida.

### Gutierrez-Osuna & Nagle (1999) — LIDA
GUTIERREZ-OSUNA, R.; NAGLE, H. T. A method for evaluating data-preprocessing techniques for odor classification with an array of gas sensors. *IEEE Transactions on Systems, Man, and Cybernetics, Part B: Cybernetics*, v. 29, n. 5, p. 626–632, 1999. DOI: 10.1109/3477.790446 (conferido no Crossref em 08/12/2026).

- Seção I-B "Baseline Manipulation": "A fourth transformation is commonly cited, which is extracting the logarithm of the previous measures. However, it is not considered here since it is not related to the baseline value [...]"
- Sustenta: o log é **comumente citado** no pré-processamento de matrizes de sensores de gás. **Não** sustenta que melhora o desempenho.

### Zheng & Paiva (2021) — LIDA a Seção 4 (arXiv, mesmo dataset)
ZHENG, H.; PAIVA, A. R. Assessing machine learning approaches to address IoT sensor drift. *arXiv preprint* arXiv:2109.04356, 2021. DOI: 10.48550/arXiv.2109.04356. (Conferir se foi publicado em evento/periódico.)

- **Não usa log.** Normaliza cada atributo pelo mínimo e máximo do Lote 1 (intervalo [0, 1] no Lote 1).
- Seção 4: "the data still had tremendous dynamic range variations, with features values in batch 2 as low as -57.8 and as high as 2624 in the extreme. Large dynamic range values are known to generally create challenges for methods based on the data's second-order statistics".
- Testaram LDA e a regressão logística foi melhor.
- Sustenta: a faixa dinâmica dos atributos **deste dataset** é enorme e prejudica métodos baseados em média/covariância (caso do LDA). Serve de motivação para comprimir a escala, mas **não** mostra que o log resolve.

### Riani & Atkinson (2001) — LIDOS resumo, Introdução e Seção 2 (PDF do autor)
RIANI, M.; ATKINSON, A. C. A unified approach to outliers, influence, and transformations in discriminant analysis. *Journal of Computational and Graphical Statistics*, v. 10, n. 3, p. 513–544, 2001. DOI: 10.1198/106186001317114965 (conferido no Crossref em 08/12/2026). PDF: https://riani.unipr.it/pub/RAJCGS01.pdf

- p. 513: "Most statistical techniques for the analysis of multivariate data rely on the assumption of multivariate normality. In the majority of cases the results obtained by the standard application of these techniques are not robust to departures from this assumption."
- p. 513: "The use of data transformations in discriminant analysis to achieve approximate multivariate normality was discussed by McLachlan (1992, sec. 6.3)".
- p. 515: "transformations of the data can be used to help satisfy the assumptions of normality and of equality of covariance matrices. If the assumptions are not satisfied [...] the probability of misallocation may significantly increase."
- p. 516: no exemplo simulado, a transformação correta reduz em três vezes a probabilidade média de erro de classificação do LDA.
- Trata da família Box-Cox (o log é o caso λ = 0), com λ **estimado** por máxima verossimilhança e dados **positivos**. Não trata do log com sinal.
- Sustenta: transformar para aproximar a normalidade é prática estabelecida na análise discriminante e pode reduzir o erro. **Não** recomenda o log especificamente.
- McLachlan, G. J. *Discriminant Analysis and Statistical Pattern Recognition*. Wiley, 1992, Seção 6.3 — NÃO LIDO (citado por Riani & Atkinson).

### Busca de 07/12/2026: log no Gas Sensor Array Drift Dataset
Nenhum artigo revisado por pares que aplique log aos 128 atributos deste dataset foi encontrado. Apareceram apenas projetos no GitHub (não citáveis). Candidatos ainda não lidos para a justificativa geral em narizes eletrônicos:
- GUTIERREZ-OSUNA, R. Pattern analysis for machine olfaction: a review. *IEEE Sensors Journal*, v. 2, n. 3, p. 189–202, 2002. DOI: 10.1109/JSEN.2002.800688. Conferir se a seção de pré-processamento fala do log.
- Resposta de sensores MOS segue lei de potência (R = a·C^n, linear em escala log-log): justificativa física para o log. Exemplo de referência teórica encontrada (não lida): "A theoretical investigation of the power-law response of metal oxide semiconductor gas sensors I: Schottky barrier control", *Sensors and Actuators B* (ScienceDirect PII S0925400517316192).

### John & Draper (1980) — NÃO LIDA
JOHN, J. A.; DRAPER, N. R. An alternative family of transformations. *Journal of the Royal Statistical Society, Series C (Applied Statistics)*, v. 29, n. 2, p. 190–197, 1980. DOI: 10.2307/2986305.
- Transformação de módulo; `sign(x)·log(1+|x|)` seria o caso λ = 0 (segundo fontes secundárias, conferir no artigo via JSTOR/CAPES).

### Kuhn & Johnson (2013) — NÃO LIDA
KUHN, M.; JOHNSON, K. *Applied Predictive Modeling*. New York: Springer, 2013. Cap. 3, Seção 3.2 "Data Transformations for Individual Predictors".
- Transformações (log, Box-Cox) para atributos assimétricos, com `preProcess` do `caret`.

## BibTeX (para o template ACM)

```bibtex
@article{He2009,
  author  = {He, Haibo and Garcia, Edwardo A.},
  title   = {Learning from Imbalanced Data},
  journal = {IEEE Transactions on Knowledge and Data Engineering},
  volume  = {21}, number = {9}, pages = {1263--1284}, year = {2009},
  doi     = {10.1109/TKDE.2008.239}
}
@misc{Opitz2019,
  author = {Opitz, Juri and Burst, Sebastian},
  title  = {Macro {F1} and Macro {F1}},
  year   = {2019}, eprint = {1911.03347}, archivePrefix = {arXiv},
  primaryClass = {cs.LG}, doi = {10.48550/arXiv.1911.03347}
}
@misc{Grandini2020,
  author = {Grandini, Margherita and Bagli, Enrico and Visani, Giorgio},
  title  = {Metrics for Multi-Class Classification: an Overview},
  year   = {2020}, eprint = {2008.05756}, archivePrefix = {arXiv},
  primaryClass = {stat.ML}, doi = {10.48550/arXiv.2008.05756}
}
@misc{Korycki2021,
  author = {Korycki, {\L}ukasz and Krawczyk, Bartosz},
  title  = {Concept Drift Detection from Multi-Class Imbalanced Data Streams},
  year   = {2021}, eprint = {2104.10228}, archivePrefix = {arXiv},
  primaryClass = {cs.LG}, doi = {10.48550/arXiv.2104.10228}
}
@article{Vergara2012,
  author  = {Vergara, Alexander and Vembu, Shankar and Ayhan, Tuba and Ryan, Margaret A.
             and Homer, Margie L. and Huerta, Ram{\'o}n},
  title   = {Chemical Gas Sensor Drift Compensation Using Classifier Ensembles},
  journal = {Sensors and Actuators B: Chemical},
  volume  = {166--167}, pages = {320--329}, year = {2012},
  doi     = {10.1016/j.snb.2012.01.074}
}
@article{Zhang2015,
  author  = {Zhang, Lei and Zhang, David},
  title   = {Domain Adaptation Extreme Learning Machines for Drift Compensation in E-Nose Systems},
  journal = {IEEE Transactions on Instrumentation and Measurement},
  volume  = {64}, number = {7}, pages = {1790--1801}, year = {2015},
  doi     = {10.1109/TIM.2014.2367775}
}
@article{Zhao2019,
  author  = {Zhao, Xia and Li, Pengfei and Xiao, Kaitai and Meng, Xiangning and Han, Lu and Yu, Chongchong},
  title   = {Sensor Drift Compensation Based on the Improved {LSTM} and {SVM} Multi-Class Ensemble Learning Models},
  journal = {Sensors},
  volume  = {19}, number = {18}, pages = {3844}, year = {2019},
  doi     = {10.3390/s19183844}
}
@article{Liu2015,
  author  = {Liu, Hang and Chu, Renzhi and Tang, Zhenan},
  title   = {Metal Oxide Gas Sensor Drift Compensation Using a Two-Dimensional Classifier Ensemble},
  journal = {Sensors},
  volume  = {15}, number = {5}, pages = {10180--10193}, year = {2015},
  doi     = {10.3390/s150510180}
}
@article{Liu2013,
  author  = {Liu, Hang and Tang, Zhenan},
  title   = {Metal Oxide Gas Sensor Drift Compensation Using a Dynamic Classifier Ensemble Based on Fitting},
  journal = {Sensors},
  volume  = {13}, number = {7}, pages = {9160--9173}, year = {2013},
  doi     = {10.3390/s130709160}
}
@article{GutierrezOsuna1999,
  author  = {Gutierrez-Osuna, Ricardo and Nagle, H. Troy},
  title   = {A Method for Evaluating Data-Preprocessing Techniques for Odor
             Classification with an Array of Gas Sensors},
  journal = {IEEE Transactions on Systems, Man, and Cybernetics, Part B: Cybernetics},
  volume  = {29}, number = {5}, pages = {626--631}, year = {1999}
}
@article{JohnDraper1980,
  author  = {John, J. A. and Draper, N. R.},
  title   = {An Alternative Family of Transformations},
  journal = {Journal of the Royal Statistical Society. Series C (Applied Statistics)},
  volume  = {29}, number = {2}, pages = {190--197}, year = {1980},
  doi     = {10.2307/2986305}
}
```
