# CLAUDE.md

Contexto e decisões do projeto **Classificação Temporal e Mitigação de Concept Drift em Sensores de Gás** (trabalho da disciplina de Aprendizado de Máquina, UCS). O README.md descreve como executar e lista todas as saídas; este arquivo registra **o enunciado, as restrições e o porquê das decisões**.

## AO INICIAR UMA NOVA SESSÃO (fazer antes de qualquer outra coisa)

Na primeira resposta da sessão, lembrar o usuário de:
1. **Testar o código:** rodar o `main.r` inteiro no RStudio. O R não está instalado na máquina onde o Claude roda, então o script ainda não foi executado depois das mudanças de 07/12/2026 (G-mean, remoção do log, Q-Q plot).
2. **Comparar as métricas** com `resultados/resultados_com_log_referencia.md` e ver se o desempenho caiu muito sem o log. Estimativa a partir do experimento "Sem log" antigo (só LDA): LB 0,351 → ~0,225; JE 0,676 → ~0,665; JD 0,704 → ~0,643. Para a MLP não há estimativa. O script não gera mais CSV (removido em 07/12/2026, não é pedido no enunciado): pedir ao usuário que cole a saída do console das médias por estratégia (seção 7) e do `resumoComplementar` (seção 7, experimentos complementares) para montar a comparação.
3. **Conferir o ZV** (ver lembrete em "Pré-processamento").
4. **Listar as pendências** da seção "Pendências conhecidas" no fim deste arquivo.

## Restrição sobre o uso de IA (ler antes de qualquer coisa)

O enunciado **proíbe** usar IA generativa para redigir explicações, fundamentação teórica, revisão bibliográfica ou interpretação de resultados do relatório. A identificação de texto gerado por IA ou de referências fictícias **anula a nota do relatório**. O uso tolerado é apenas:

- depuração de erros de código R;
- revisão ortográfica.

Portanto: **Perguntar antes de escrever, e caso for escrever ou reescrever texto cuide com as palavras e tente seguir o estilo do autor**.

O relatório termina com a seção obrigatória "Declaração de Uso de Inteligência Artificial" (modelo no enunciado).

## Entregas e prazos

| Item | Detalhe |
|---|---|
| Apresentação | **9 de dezembro** (máx. 8 min). Não explicar dataset/gases/teoria básica; focar em decisões técnicas, comparação de algoritmos, matrizes de confusão Lote 2 x Lote 10 e "o que não deu certo". |
| Submissão | **13 de dezembro** (domingo), um único ZIP/RAR com: relatório PDF, código R (.R/.Rmd) e apresentação PDF. |
| Relatório | **LaTeX, template ACM Journals Primary Article (Overleaf)**, exportado para PDF, **8 a 12 páginas** incluindo figuras, tabelas e referências. 10 seções + Declaração de IA + Referências. |
| Grupo | Trabalho feito individualmente (Rafael João Martini). |

Pesos: Script R 25% · Análise e fundamentação 15% · Relatório 25% · Análise de resultados 20% · Apresentação 15%.

## Regras de ouro do enunciado (não violar no código)

1. **Proibido K-Fold tradicional ou divisão aleatória global** treino/teste. A divisão é sempre pelo número do lote, em ordem cronológica.
2. **Pré-processamento isolado:** normalização, remoção de outliers, seleção de atributos, PCA etc. são *ajustados* só no treino de cada iteração e apenas *aplicados* ao teste.
3. **Tuning sem vazamento:** validação cruzada interna somente sobre o treino da iteração.
4. **Reprodutibilidade:** `set.seed(semente)` antes de toda rotina aleatória. **Semente atual no `main.r`: `4561`** (commitada pelo usuário). Os resultados antigos, o relatório e os slides foram gerados provavelmente com `98129`. A origem da 4561 é desconhecida (não é uma semente "comum").

## Estrutura

```
main.r                 # pipeline único (~1100 linhas), seções numeradas 1–7
Dataset/batch1..10.dat # formato LIBSVM: "classe idx:valor ..." (versionado no git)
figuras/               # PNGs gerados pelo script (versionados)
resultados/            # matrizes_confusao.rds (o script não gera CSV) e resultados_com_log_referencia.md
relatorio/             # Relatorio_*.docx/.pdf e Apresentacao_*.pdf
```

Execução: abrir `main.r` no RStudio com o diretório de trabalho na raiz do projeto e rodar tudo. Pacotes: `caret`, `ggplot2`, `tictoc`, `corrplot` (+ `MASS`, `nnet`). A MLP na Janela Expandida demora vários minutos.

Seções do `main.r`: 1 Leitura · 2 Análise exploratória (2.1 classes, 2.2 descritivas, 2.3 deslocamento, 2.4 outliers, 2.5 correlação, 2.6 PCA, 2.7 eta², 2.8 normalidade com Q-Q plot no Lote 1, como no Lab 02) · 3 Funções de pré-processamento/treino/avaliação · 4 Linha de Base · 5 Forward chaining (5.1 Expandida, 5.2 Deslizante) · 6 Experimentos complementares (LDA) · 7 Resultados/figuras/tabelas.

Convenções do código: português, nomes em camelCase (`dadosTreinamento`, `rotulosTeste`), atribuição com `=`, estilo próximo aos scripts vistos em aula (caret + ggplot2). Manter assim.

## Decisões tomadas e motivo

### Dados
- Classes renomeadas sem acento: `Etanol, Etileno, Amonia, Acetaldeido, Acetona, Tolueno`. Atributos `V1..V128`; `Vj` = sensor `ceiling(j/8)`, característica `((j-1) mod 8)+1` (DR, DR_norm, EMAi 0.001/0.01/0.1, EMAd 0.001/0.01/0.1). Coluna `Lote` só define a ordem temporal, **nunca** é atributo de entrada.
- 13.910 amostras, sem valores ausentes. **Lotes 3, 4 e 5 não têm Tolueno** e o Lote 2 tem só 5 → `droplevels()` nos rótulos de treino (o caret não treina com classe vazia).

### Pré-processamento (pipeline final)
1. **Remoção de variância zero + escore-z** (`preProcess(method = c("zv","center","scale"))`) ajustados no treino.
2. **Seleção por correlação** `findCorrelation(cutoff = 0.95)` no treino normalizado. Motivo: 8 características por sensor são muito redundantes; colinearidade atrapalha a inversão da covariância do LDA. **Refeita no treino de cada iteração (por lote/janela), e não fixada no Lote 1:** com o drift a correlação entre sensores muda, e uma lista fixa poderia descartar atributos que deixam de ser redundantes nos lotes futuros. O usuário quer que isso seja destacado no texto do relatório que vai pedir depois.
- **Transformação logarítmica foi REMOVIDA (decisão do usuário em 07/12/2026):** não foi vista em aula e pareceria suspeita. Não reintroduzir log, Box-Cox, YeoJohnson nem cálculo de assimetria, e não sugerir isso no texto, a menos que o usuário peça. Referências para justificar o log, caso ele volte, estão em `relatorio/referencias_pesquisadas.md` (Gutierrez-Osuna & Nagle 1999 foi lida: diz que o log é "commonly cited" em e-noses). A figura `transformacao_log.png` e a configuração "Sem log" dos experimentos complementares também saíram.
- **LEMBRETE (verificar na próxima execução): variância zero (`"zv"`).** O usuário quer saber se algum atributo é de fato removido pelo `"zv"` em alguma iteração. Conferir no console os atributos listados em `parametros$normalizacao$method$remove` (objeto do `preProcess`) em cada iteração, e o `semVariancia(dadosLote1)` da seção 2.5. Lembrar o usuário disso quando ele for rodar o script.
- Tudo isso encapsulado em `ajustarPreProcessamento()` (recebe só treino) e `aplicarPreProcessamento()` (apenas aplica). **Qualquer novo passo de pré-processamento deve entrar nessas funções**, nunca ser ajustado sobre `dados` inteiro.

### Análise exploratória
- Seção 2.8 do `main.r` (adicionada em 07/12/2026): gráfico Q-Q (`stat_qq` + `stat_qq_line`, como no Lab 02) do atributo DR de V1, V33, V65 e V97 no Lote 1, por classe → `figuras/qq_lote1.png`. Objetivo: mostrar as caudas pesadas e discutir a premissa de normalidade do LDA (Seção 7 do relatório). Substitui o coeficiente de assimetria, que foi removido.
- Comparação com o Lab 02 (`Lab 02 - Pré-processamento.Rmd`, prof. André Adami): o `main.r` cobre todas as etapas do lab (leitura, factor, NAs, contagem de classes, boxplot/Tukey, escore-z com `preProcess`, boxplot e densidade por classe, correlação), adaptadas ao drift (por lote, ajustadas só no treino). A remoção de outliers do lab virou experimento complementar e piorou o resultado: bom exemplo para "o que não deu certo". O próprio lab diz que variáveis assimétricas podem ser melhor capturadas por modelos não lineares, o que ajuda a justificar a MLP.
- Usar só técnicas vistas em aula ou fáceis de justificar com referência; o usuário não quer parecer saber coisas "magicamente".

### Desbalanceamento
Tratado pela **métrica** (F1 Macro e F1 por classe) e pela CV interna estratificada do caret. Up-sampling foi testado e **não** entrou no pipeline (sem ganho).

### Classificadores (famílias distintas, via `caret::train`)
- **LDA** (`method = "lda"`): linear, generativo, paramétrico; sem hiperparâmetros.
- **MLP** (`method = "nnet"`): não linear, discriminativa; `tuneGrid = expand.grid(size = c(5,10), decay = c(0.01,0.1))`, `maxit = 200`, `MaxNWts = 20000`.
- `trainControl(method = "cv", number = 5)` aplicado só no treino da iteração.

### Estratégias de avaliação
| Estratégia | Treino (iteração k = 1..9) | Teste |
|---|---|---|
| Baseline (LB) | Lote 1 fixo, sem retreino | Lotes 2..10 |
| Expandida (JE) | Lotes 1..k | Lote k+1 |
| Deslizante (JD) | Lote k | Lote k+1 |

### Métricas
ACC, F1 por classe, **F1 Macro** e **G-mean multiclasse** (média geométrica das revocações das classes presentes no lote de teste; extensão de Sun et al. citada por He & Garcia 2009, Seção 4.5; vira 0 se alguma classe presente tiver revocação 0). Regra em `avaliarModelo()`: classe ausente no lote de teste → F1 = NA e fica fora da média; classe presente e nunca acertada → F1 = 0. Também registrados tempo de treino (`tictoc`) e memória do treino (`object.size`). Siglas no relatório: ACC, F1c, F1-M, LB, JE, JD, LDA, MLP (falta definir a sigla do G-mean). F1 Macro e G-mean são justificados no relatório com He & Garcia (2009), DOI 10.1109/TKDE.2008.239 (decisão do usuário). Atenção: He & Garcia sustenta "acurácia engana com desbalanceamento" e "F-measure é mais informativa" (p. 1276–1277) e apresenta o G-mean multiclasse (p. 1279), mas **não fala de F1 Macro nem diz que o G-mean é "recomendado"**. O Sokolova [8] não está acessível ao usuário. Alternativa lida para o F1 Macro: Opitz & Burst (2019). Todas as referências pesquisadas, com o que cada uma sustenta e BibTeX, estão em `relatorio/referencias_pesquisadas.md`.
- G-mean implementado em `avaliarModelo()` (`gMean = prod(revocacao)^(1/length(revocacao))`, só classes presentes no lote de teste). Coluna `GMean` em `resultado` e `resultado.complementar`; figura `figuras/comparacao_gmean.png`. Vai dar 0 em lotes onde alguma classe presente tem revocação 0 (ex.: Acetaldeído no Lote 2 com a MLP): explicar no relatório.

### Experimentos complementares (seção 6 do código = "o que não deu certo")
Com LDA (`trainControl(method="none")`), variando um item por vez: Sem correlação, Corte 0.99, PCA 95%, Up-sampling, Remoção de outliers (1,5 IQR). **É análise retrospectiva:** o pipeline final foi fixado antes; escolhê-lo pelo resultado nos lotes de teste seria vazamento. Não "otimizar" o pipeline com base nessa tabela.
- Remoção de outliers descartada: elimina até ~52% de um lote; boa parte dos "outliers" é o próprio drift.

## Principais resultados (para referência ao mexer no código)
**DESATUALIZADOS:** os números abaixo são da versão com transformação log e semente 98129. Após remover o log, tudo precisa ser re-executado e o relatório/slides atualizados.
F1-M médio nos 9 lotes de teste: LB 0,35 (LDA) / 0,38 (MLP); JE 0,68 / **0,73**; JD **0,70** / 0,67. MLP+JE é a melhor, mas ~7× mais tempo de treino que JD. Classes mais afetadas: Acetona e Tolueno (e Acetaldeído sempre fraco); Etileno e Amônia mais robustos. Eta² dentro de cada lote não cai: as classes continuam separáveis, mas mudam de lugar → retreinar funciona.

## Pendências conhecidas
- O relatório atual está em **Word (.docx)**, mas o enunciado exige **LaTeX com template ACM**. Precisa ser migrado antes da entrega de 13/12 (e conferir 8–12 páginas).
- O cabeçalho do relatório ainda tem placeholders `[NOME DO INTEGRANTE …]` e `[Instituição / Curso / Disciplina]`.
- README diz que `Dataset/` não é versionada, mas os `.dat` estão commitados.
- `relatorio/~$...docx` é arquivo de lock do Word — não commitar.
- **Rodar o `main.r`** e comparar com `resultados/resultados_com_log_referencia.md` (ver topo deste arquivo).
- **Decidir a semente** (`4561` no código x `98129` dos resultados antigos) antes de gerar os números finais.
- **Atualizar relatório e slides** depois da nova execução: todos os números mudam (resumo, Tabelas 5, 6 e 7, Seções 5, 6, 9, 10). Remover do texto tudo sobre a transformação log (Eq. 5, Seção 5, Tabela 7, "o que não deu certo").
- **Seção 3 do relatório** (revisão feita em 07/12/2026): faltava definir o G-mean (texto + fórmula + sigla); "autor" → "autores" do dataset, que é a ref. [1] (Vergara), não [2]; quebrar frases emendadas por vírgula; "G-means" → "G-mean"; deixar claro que quem dá peso igual às classes é o F1-M; recolocar a frase que define C, N, TP, FP, FN e o parágrafo de siglas. As fórmulas em formato texto/Unicode já foram passadas ao usuário.
- **Conferir a numeração das referências** no relatório (na lista antiga, [3] = Romain & Nicolas, [8] = Sokolova).
- **Texto sobre a seleção por correlação** que o usuário vai pedir: destacar que é refeita em cada lote/janela.
- Limitações já reconhecidas no relatório: uma única semente, grade de hiperparâmetros pequena, sem teste estatístico, corte de correlação fixo.
