# Resultados de referência — versão COM transformação logarítmica

Números da versão anterior do pipeline (log com sinal + escore-z + seleção por correlação 0,95), copiados do relatório (Tabelas 5, 6 e 7) e da apresentação. Servem apenas para comparar com a nova execução **sem** o log.

- Semente: `4561` (re-executado em 07/12/2026 com log e semente 4561, os números abaixo se reproduzem exatamente).
- O G-mean ainda não existia nesta versão.

## Média ± desvio-padrão nos 9 lotes de teste (Tabela 5)

| | LB (LDA) | LB (MLP) | JE (LDA) | JE (MLP) | JD (LDA) | JD (MLP) |
|---|---|---|---|---|---|---|
| ACC | 0,454 ± 0,196 | 0,521 ± 0,189 | 0,722 ± 0,164 | 0,766 ± 0,112 | 0,752 ± 0,153 | 0,732 ± 0,183 |
| ACC mín. | 0,146 | 0,238 | 0,398 | 0,624 | 0,437 | 0,370 |
| F1-M | 0,351 ± 0,158 | 0,382 ± 0,154 | 0,676 ± 0,174 | 0,730 ± 0,131 | 0,704 ± 0,171 | 0,671 ± 0,192 |
| F1-M mín. | 0,067 | 0,128 | 0,382 | 0,569 | 0,416 | 0,370 |

## F1 médio por classe (Tabela 6)

| | Etanol | Etileno | Amônia | Acetaldeído | Acetona | Tolueno |
|---|---|---|---|---|---|---|
| LB LDA | 0,21 | 0,67 | 0,32 | 0,11 | 0,59 | 0,08 |
| LB MLP | 0,48 | 0,57 | 0,37 | 0,00 | 0,62 | 0,12 |
| JE LDA | 0,52 | 0,86 | 0,92 | 0,45 | 0,77 | 0,42 |
| JE MLP | 0,78 | 0,89 | 0,80 | 0,49 | 0,81 | 0,48 |
| JD LDA | 0,75 | 0,86 | 0,94 | 0,47 | 0,71 | 0,31 |
| JD MLP | 0,70 | 0,80 | 0,71 | 0,43 | 0,78 | 0,48 |

## F1-M médio do LDA nos experimentos complementares (Tabela 7)

| Configuração | LB | JE | JD |
|---|---|---|---|
| Proposta (log + escore-z + correlação 0,95) | 0,351 | 0,676 | 0,704 |
| Sem log | 0,225 | 0,665 | 0,643 |
| Sem seleção por correlação | 0,274 | 0,800 | 0,727 |
| Corte 0,99 | 0,543 | 0,807 | 0,766 |
| PCA (95%) | 0,397 | 0,619 | 0,690 |
| Up-sampling | 0,350 | 0,652 | 0,706 |
| Remoção de outliers | 0,385 | 0,710 | 0,608 |

A linha "Sem log" corresponde à configuração "Proposta" da nova versão (escore-z + correlação 0,95), mas foi obtida com a semente da época.

## Custo computacional (apresentação)

| | Tempo total (9 iterações) | Memória máx. | F1-M médio |
|---|---|---|---|
| LDA Expandida | 2,6 s | 2,36 MB | 0,68 |
| LDA Deslizante | 1,0 s | 0,54 MB | 0,70 |
| MLP Expandida | 384,5 s | 2,36 MB | 0,73 |
| MLP Deslizante | 54,2 s | 0,54 MB | 0,67 |
