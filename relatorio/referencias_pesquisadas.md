# Referências pesquisadas (sessão de 07/12/2026)

Referências levantadas para o relatório, com o que cada uma **de fato** sustenta. "Lida" significa que o texto foi conferido; "não lida" significa que só os dados bibliográficos foram confirmados. Antes de citar uma referência não lida, leia o trecho.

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

## Transformação logarítmica (caso volte a ser usada)

O log foi removido do pipeline em 07/12/2026. Estas referências ficam guardadas caso a decisão seja revertida.

### Gutierrez-Osuna & Nagle (1999) — LIDA
GUTIERREZ-OSUNA, R.; NAGLE, H. T. A method for evaluating data-preprocessing techniques for odor classification with an array of gas sensors. *IEEE Transactions on Systems, Man, and Cybernetics, Part B: Cybernetics*, v. 29, n. 5, p. 626–631, 1999. (Conferir página final e DOI no IEEE Xplore.)

- Seção I-B "Baseline Manipulation": "A fourth transformation is commonly cited, which is extracting the logarithm of the previous measures. However, it is not considered here since it is not related to the baseline value [...]"
- Sustenta: o log é **comumente citado** no pré-processamento de matrizes de sensores de gás. **Não** sustenta que melhora o desempenho.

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
