# CLAUDE.md

Contexto e decisões do projeto **Classificação Temporal e Mitigação de Concept Drift em Sensores de Gás** (trabalho da disciplina de Aprendizado de Máquina, UCS). O README.md descreve como executar e lista todas as saídas; este arquivo registra **o enunciado, as restrições e o porquê das decisões**.

## AO INICIAR UMA NOVA SESSÃO (fazer antes de qualquer outra coisa)

Na primeira resposta da sessão, lembrar o usuário de:
1. **Código já executado (07/12/2026)** com R 4.6.1 via `Rscript` (no PC principal do usuário o R está em `C:/Program Files/R/R-4.6.1/bin/Rscript.exe`; o Claude pode rodar o script). **Em outro PC (ex.: sessão de 08/12/2026) o R pode não existir:** nesse caso, conferir números com Python (`numpy`/`pandas` instalados; para ler `.rds`, instalar `rdata` com `pip install --target <scratchpad>`), replicando as fórmulas do `main.r`, sem alterar figuras. Sem erros. Pacotes: ver `requirements.R`. Rodar com `Rscript -e 'source("main.r", echo=TRUE)'` gera um `Rplots.pdf` na raiz: apagar depois. Testes de variações (log, mín.–máx.) foram feitos em **cópias do projeto no scratchpad**, nunca alterando o `main.r` nem as figuras.
2. **Comparação com x sem log já feita (07/12/2026, semente 4561):** a versão com log reinserida reproduz exatamente `resultados/resultados_com_log_referencia.md`. Sem log (F1-M médio): LDA LB 0,351→0,225, JE 0,676→0,665, JD 0,704→0,643; MLP LB 0,382→0,287, JE 0,730→0,766, JD 0,671→0,657. **Decisão final do usuário (07/12/2026): o log fica FORA do script.** Não voltar a sugerir. Os números finais são os da versão sem log.
3. **ZV verificado e removido do script (07/12/2026):** nenhum atributo é removido pelo `"zv"` em nenhum treino (LB, 9 JE, 9 JD); nenhum atributo tem desvio-padrão 0 nem é apontado pelo `nearZeroVar`.
4. **Normalização mín.–máx. [−1, 1] testada e descartada (07/12/2026):** ver "Pré-processamento".
5. **Listar as pendências** da seção "Pendências conhecidas" no fim deste arquivo.

Na sessão de 07/12/2026 o usuário pediu e recebeu de IA: reescrita simplificada de uma frase da Seção 5 (colinearidade), notas em tópicos dos 5 artigos da Seção 4, a tabela de 4 colunas e um rascunho de parágrafo de comparação crítica. Na sessão de 08/12/2026: revisão das Seções 1–5 (apontamentos de fatos e ortografia), referências [1]–[3] no formato ACM, tópicos sobre o ensemble 2D do Liu, Chu & Tang, tópicos com os números novos da Seção 6 e da PCA, e os **slides refeitos por IA** (texto e números). Ainda em 08/12, a pedido do usuário: texto corrido da Seção 4 a partir dos tópicos dele, e as **Seções 7, 8, 9 e 10 geradas por IA** (o usuário vai reescrever as Seções 6, 9 e 10). Sempre que isso acontecer, lembrar que o usuário deve reescrever com as próprias palavras e **declarar o uso na Declaração de IA**. Preferir entregar **tópicos com fatos e citações** em vez de prosa pronta.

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
4. **Reprodutibilidade:** `set.seed(semente)` antes de toda rotina aleatória. **Semente definida pelo usuário: `4561`** (decisão de 07/12/2026). Rodando com 4561 e log, os números de referência (relatório/slides) são reproduzidos exatamente.

## Estrutura

```
main.r                 # pipeline único (~1100 linhas), seções numeradas 1–7
Dataset/batch1..10.dat # formato LIBSVM: "classe idx:valor ..." (versionado no git)
figuras/               # PNGs gerados pelo script (versionados)
resultados/            # matrizes_confusao.rds (o script não gera CSV) e resultados_com_log_referencia.md
relatorio/             # Relatorio_*.docx/.pdf, Apresentacao_*.pdf, apresentacao.html (fonte dos slides) e referencias_pesquisadas.md
```

- O relatório do repositório (e o `.md` na raiz) é só **base**: o relatório real está num Google Docs ao qual o Claude não tem acesso.
- **Slides:** o PDF é gerado a partir de `relatorio/apresentacao.html` (1920×1080, figuras lidas de `../figuras/`) com o Edge headless: `msedge.exe --headless --no-pdf-header-footer --virtual-time-budget=15000 --print-to-pdf=<saida.pdf> file:///.../relatorio/apresentacao.html`. Para mudar um slide, editar o HTML e reimprimir.
- `resultados/matrizes_confusao.rds` guarda as matrizes de **todas** as iterações (3 estratégias × 2 classificadores × Lotes 2–10; linhas = predita, colunas = real). Dá para recalcular ACC, F1-M, G-mean e revocações por lote sem rodar o R (conferido em 08/12/2026: as médias batem com "Principais resultados").

Execução: abrir `main.r` no RStudio com o diretório de trabalho na raiz do projeto e rodar tudo. Pacotes: `caret`, `ggplot2`, `tictoc`, `corrplot` (+ `MASS`, `nnet`). A MLP na Janela Expandida demora vários minutos.

Seções do `main.r`: 1 Leitura · 2 Análise exploratória (2.1 classes, 2.2 descritivas, 2.3 deslocamento, 2.4 outliers, 2.5 correlação, 2.6 PCA, 2.7 eta², 2.8 normalidade com Q-Q plot no Lote 1, como no Lab 02) · 3 Funções de pré-processamento/treino/avaliação · 4 Linha de Base · 5 Forward chaining (5.1 Expandida, 5.2 Deslizante) · 6 Experimentos complementares (LDA) · 7 Resultados/figuras/tabelas.

Convenções do código: português, nomes em camelCase (`dadosTreinamento`, `rotulosTeste`), atribuição com `=`, estilo próximo aos scripts vistos em aula (caret + ggplot2). Manter assim.

## Decisões tomadas e motivo

### Dados
- Classes renomeadas sem acento: `Etanol, Etileno, Amonia, Acetaldeido, Acetona, Tolueno`. Atributos `V1..V128`; `Vj` = sensor `ceiling(j/8)`, característica `((j-1) mod 8)+1` (DR, DR_norm, EMAi 0.001/0.01/0.1, EMAd 0.001/0.01/0.1). Coluna `Lote` só define a ordem temporal, **nunca** é atributo de entrada.
- 13.910 amostras, sem valores ausentes. **Lotes 3, 4 e 5 não têm Tolueno** e o Lote 2 tem só 5 → `droplevels()` nos rótulos de treino (o caret não treina com classe vazia).

### Pré-processamento (pipeline final)
1. **Escore-z** (`preProcess(method = c("center","scale"))`) ajustado no treino. **Não** limita os valores a [−1, 1] (os artigos da Seção 4 usam mín.–máx. em [−1, 1]; o seu não).
- **Mín.–máx. [−1, 1] testado em 07/12/2026 (cópia no scratchpad, `method = "range", rangeBounds = c(-1,1)`) e NÃO adotado (decisão do usuário: manter escore-z):** LDA idêntico (invariante a transformação afim por atributo; a correlação também); MLP pior: JE ACC 0,793→0,768, F1-M 0,766→0,739, G-mean 0,737→0,655; JD ACC 0,710→0,677, F1-M 0,657→0,625, G-mean 0,511→0,535; LB ≈ igual. Tempo da MLP na JE 496 s → 340 s. Análise retrospectiva: o escore-z foi escolhido antes.
2. **Seleção por correlação** `findCorrelation(cutoff = 0.95)` no treino normalizado. Motivo: 8 características por sensor são muito redundantes; colinearidade atrapalha a inversão da covariância do LDA. **Refeita no treino de cada iteração (por lote/janela), e não fixada no Lote 1:** com o drift a correlação entre sensores muda, e uma lista fixa poderia descartar atributos que deixam de ser redundantes nos lotes futuros. O usuário quer que isso seja destacado no texto do relatório que vai pedir depois.
- **Números da seleção por correlação (sem log, 07/12/2026):** Lote 1 tem 556 pares com |r| > 0,95 e mantém 26 atributos; por iteração restam 16 a 47 (JE 26–47; JD 16–44). Pares > 0,95 por lote vão de 297 (Lote 4) a 850 (Lote 7). Os números antigos (644 pares, 20 no Lote 1, 18–48) eram da versão com log.
- **Transformação logarítmica foi REMOVIDA (decisão do usuário em 07/12/2026, confirmada como definitiva após a comparação e a busca bibliográfica):** não foi vista em aula e pareceria suspeita. Não reintroduzir log, Box-Cox, YeoJohnson nem cálculo de assimetria, e não sugerir isso no texto, a menos que o usuário peça. Busca bibliográfica feita: **nenhum artigo aplica log a este dataset**; Gutierrez-Osuna & Nagle (1999), "A Method for Evaluating Data-Preprocessing Techniques for Odor Classification with an Array of Gas Sensors", só diz que o log é "commonly cited" e o **descarta** (não se relaciona com a linha de base e não muda a ordem das respostas); Riani & Atkinson (2001) defendem transformações (Box-Cox) para a normalidade do LDA, mas não o log com sinal. Detalhes em `relatorio/referencias_pesquisadas.md`. A figura `transformacao_log.png` e a configuração "Sem log" dos experimentos complementares também saíram.
- **Variância zero (`"zv"`) REMOVIDO do script (decisão do usuário em 07/12/2026):** verificado que não removia nenhum atributo em nenhuma iteração. O `semVariancia()` da seção 2.5 (análise exploratória) continua no código.
- Tudo isso encapsulado em `ajustarPreProcessamento()` (recebe só treino) e `aplicarPreProcessamento()` (apenas aplica). **Qualquer novo passo de pré-processamento deve entrar nessas funções**, nunca ser ajustado sobre `dados` inteiro.

### Análise exploratória
- Seção 2.8 do `main.r` (adicionada em 07/12/2026): gráfico Q-Q (`stat_qq` + `stat_qq_line`, como no Lab 02) do atributo DR de V1, V33, V65 e V97 no Lote 1, por classe → `figuras/qq_lote1.png`. Objetivo: mostrar as caudas pesadas e discutir a premissa de normalidade do LDA (Seção 7 do relatório). Substitui o coeficiente de assimetria, que foi removido.
- Comparação com o Lab 02 (`Lab 02 - Pré-processamento.Rmd`, prof. André Adami): o `main.r` cobre todas as etapas do lab (leitura, factor, NAs, contagem de classes, boxplot/Tukey, escore-z com `preProcess`, boxplot e densidade por classe, correlação), adaptadas ao drift (por lote, ajustadas só no treino). A remoção de outliers do lab virou experimento complementar e piorou o resultado: bom exemplo para "o que não deu certo". O próprio lab diz que variáveis assimétricas podem ser melhor capturadas por modelos não lineares, o que ajuda a justificar a MLP.
- Usar só técnicas vistas em aula ou fáceis de justificar com referência; o usuário não quer parecer saber coisas "magicamente".
- **Números da análise exploratória sem log (Seção 6 do relatório; recalculados em 08/12/2026):** Tabela 3 (V1/V97 nos Lotes 1, 5, 10) não muda. Deslocamento padronizado: Lote 2 de 0,46 a 0,94 DP; Lotes 4 e 5: 3 de 5 e 4 de 5 classes acima de 1 DP; Tolueno máx. 2,34 (Lote 6); Amônia máx. 0,86 (Lote 9); Etanol 2,14 no Lote 4. PCA do Lote 1: PC1 57,8%, PC2 23,7%. Eta² mediano 0,29 (Lote 1) e 0,34 (Lote 10); top 10 do Lote 1 (V9, V65, V73, V1, V14, V70, V78, V74, V66, V15): 0,72 → 0,38 (Lote 10), mínimo 0,36 (Lote 8). Outliers 1,5 IQR: próprio lote 23,7% (Lote 6) a 68,9% (Lote 4); limites do Lote 1: 25,5% (Lote 8) a 92,5% (Lote 4). Pares |r| > 0,95: 297 (Lote 4) a 850 (Lote 7). Os números antigos (2,7–52%, 308–858, 62,4%, 0,80→0,30) eram da escala log.
- **Problema nas figuras de PCA (encontrado em 08/12/2026, NÃO corrigido):** 4 amostras do Lote 2 (Etanol nas linhas 221–223 e Etileno na linha 380 do `batch2.dat`) ficam muito longe da nuvem (a pior em PC1 ≈ 2000; 98% dos pontos cabem em ~55 × 25). Por isso `pca_lotes.png` e `pca_classes_por_lote.png` ficam espremidas num canto, e o centroide do Etanol no Lote 2 em `pca_trajetoria_centroides.png` é puxado (PC1 ≈ 20 pela média, ≈ 5,5 sem elas ou pela mediana). Sugerido: `coord_cartesian()` com os quantis 0,5%–99,5% e `aggregate(..., FUN = median)` nos centroides. Aguardando o usuário decidir; só dá para regenerar com o R.

### Desbalanceamento
Tratado pela **métrica** (F1 Macro e F1 por classe) e pela CV interna estratificada do caret. Up-sampling foi testado e **não** entrou no pipeline (sem ganho: sem log, JD com LDA dá F1-M 0,639 contra 0,643 da proposta).

### Classificadores (famílias distintas, via `caret::train`)
- **LDA** (`method = "lda"`): linear, generativo, paramétrico; sem hiperparâmetros.
- **MLP** (`method = "nnet"`): não linear, discriminativa; `tuneGrid = expand.grid(size = c(5,10), decay = c(0.01,0.1))`, `maxit = 200`, `MaxNWts = 20000`.
- `trainControl(method = "cv", number = 5)` aplicado só no treino da iteração.
- **Detalhe da CV interna (verificado em 08/12/2026):** o escore-z e a seleção por correlação são ajustados no treino inteiro da iteração **antes** do `train()`, então dentro da CV interna o fold de validação já participou dessa estimativa. Isso pode deixar otimista só a nota da CV usada para escolher `size`/`decay`; o lote de teste não é afetado (regra 3 do enunciado cumprida). Correção possível, se o usuário quiser: passar `preProcess = c("center","scale","corr")` (com `cutoff = 0.95` no `trainControl`) ao `train()`, para o caret reestimar o pré-processamento em cada fold. Não aplicado.
- Nos artigos: Vergara [4] e Liu, Chu & Tang [7] usam CV de 10 folds só para escolher C e γ do SVM, e o desempenho reportado é sempre nos lotes seguintes ([7]: "the test datasets were not used in any way for training the classifiers"). Nenhum fala em CV aninhada nem em pré-processamento dentro dos folds. Zhao [6] escolhe kernel e C "comparing the classification accuracy rate", sem dizer em que conjunto (possível uso do teste). Sobre a escala antes da CV: [4], [5] e [7] só dizem que treino e teste foram escalados para [−1, 1], sem dizer com que dados e sem nada sobre os folds; Zhao [6] faz correlação e normalização no dataset inteiro antes da divisão (pior que o projeto); Zheng & Paiva ajustam o mín.–máx. no Lote 1. Ou seja, ajustar a escala antes da CV interna, como no `main.r`, é o comum na literatura deste dataset.

### Estratégias de avaliação
| Estratégia | Treino (iteração k = 1..9) | Teste |
|---|---|---|
| Baseline (LB) | Lote 1 fixo, sem retreino | Lotes 2..10 |
| Expandida (JE) | Lotes 1..k | Lote k+1 |
| Deslizante (JD) | Lote k | Lote k+1 |

### Métricas
ACC, F1 por classe, **F1 Macro** e **G-mean multiclasse** (média geométrica das revocações das classes presentes no lote de teste; extensão de Sun et al. citada por He & Garcia 2009, Seção 4.5; vira 0 se alguma classe presente tiver revocação 0). Regra em `avaliarModelo()`: classe ausente no lote de teste → F1 = NA e fica fora da média; classe presente e nunca acertada → F1 = 0. Também registrados tempo de treino (`tictoc`) e memória do treino (`object.size`). Siglas no relatório: ACC, F1c, F1-M, GM (G-mean), LB, JE, JD, LDA, MLP. F1 Macro e G-mean são justificados no relatório com He & Garcia (2009), DOI 10.1109/TKDE.2008.239 (decisão do usuário). Atenção: He & Garcia sustenta "acurácia engana com desbalanceamento" e "F-measure é mais informativa" (p. 1276–1277) e apresenta o G-mean multiclasse (p. 1279), mas **não fala de F1 Macro nem diz que o G-mean é "recomendado"**. O Sokolova [8] não está acessível ao usuário. Alternativa lida para o F1 Macro: Opitz & Burst (2019). Todas as referências pesquisadas, com o que cada uma sustenta e BibTeX, estão em `relatorio/referencias_pesquisadas.md`.
- G-mean implementado em `avaliarModelo()` (`gMean = prod(revocacao)^(1/length(revocacao))`, só classes presentes no lote de teste). Coluna `GMean` em `resultado` e `resultado.complementar`; figura `figuras/comparacao_gmean.png`. Vai dar 0 em lotes onde alguma classe presente tem revocação 0 (ex.: Acetaldeído no Lote 2 com a MLP): explicar no relatório.

### Experimentos complementares (seção 6 do código = "o que não deu certo")
Com LDA (`trainControl(method="none")`), variando um item por vez: Sem correlação, Corte 0.99, PCA 95%, Up-sampling, Remoção de outliers (1,5 IQR). **É análise retrospectiva:** o pipeline final foi fixado antes; escolhê-lo pelo resultado nos lotes de teste seria vazamento. Não "otimizar" o pipeline com base nessa tabela.
- Remoção de outliers descartada: boa parte dos "outliers" é o próprio drift. Sem log: 27% do Lote 1 e até 69% do Lote 4 (limites do próprio lote); com os limites do Lote 1, até 93% (Lote 4). O "52% do Lote 4" do texto antigo era da escala log.
- Resultados sem log (F1-M médio, LDA), LB/JE/JD: Proposta 0,225/0,665/0,643; Sem correlação 0,217/0,770/0,644; Corte 0,99 0,136/0,753/0,662; PCA 0,223/0,623/0,615; Up-sampling 0,234/0,661/0,639; Remoção de outliers 0,179/0,610/0,515.

## Principais resultados (FINAIS: sem log, sem ZV, escore-z, semente 4561, execução de 07/12/2026)
Média (± dp) nos 9 lotes de teste:

| | ACC | F1-M | G-mean |
|---|---|---|---|
| LB LDA | 0,306 ± 0,082 | 0,225 ± 0,063 | 0,007 |
| JE LDA | 0,700 ± 0,189 | 0,665 ± 0,243 | 0,470 |
| JD LDA | 0,676 ± 0,188 | 0,643 ± 0,212 | 0,501 |
| LB MLP | 0,430 ± 0,140 | 0,287 ± 0,113 | 0,041 |
| JE MLP | **0,793 ± 0,130** | **0,766 ± 0,164** | **0,737** |
| JD MLP | 0,710 ± 0,206 | 0,657 ± 0,240 | 0,511 |

MLP+JE é a melhor; tempo total de treino: MLP JE 496 s, MLP JD 60 s, LDA JE 3,5 s, LDA JD 1,1 s. Sem log, JE supera JD também no LDA. Hiperparâmetros da MLP sem log: quase sempre `size=10, decay=0.1` na LB/JE. Eta² dentro de cada lote não cai: as classes continuam separáveis, mas mudam de lugar → retreinar funciona. (Números antigos com log estão em `resultados/resultados_com_log_referencia.md`.)

## Revisão bibliográfica (Seção 4) — decidido em 07/12/2026
Notas completas, citações literais e BibTeX em `relatorio/referencias_pesquisadas.md`. Referências do usuário: [1] dataset UCI (Vergara, DOI 10.24432/C5RP6W — **não é o artigo**), [2] Rodriguez-Lujan et al. 2014, [3] He & Garcia 2009. Acrescentadas (formato ACM): [4] Vergara et al. 2012 (artigo, Sens. Actuators B 166–167, 320–329), [5] Zhang & Zhang 2015 (IEEE TIM 64(7) 1790–1801, páginas conferidas no Crossref), [6] Zhao et al. 2019 (Sensors 19(18) 3844), [7] Liu, Chu & Tang 2015 (Sensors 15(5) 10180–10193), [8] Liu & Tang 2013 (Sensors 13(7) 9160–9173). Todas lidas (Vergara colado pelo usuário). Os números mudam com o BibTeX do ACM (ordem alfabética): usar `\cite{}`.
- Tabela de 4 colunas (Autores | Ano | Principais resultados | Método de Avaliação) já entregue ao usuário. Fatos-chave:
  - Vergara [4]: só ACC, **sem F1**; o "ACC 88% | F1 85%" do exemplo do enunciado **não existe no artigo**. Médias calculadas da Tabela 5: Lote 1 fixo 38,94%; lote anterior 68,01% (iguais ao "SVM-rbf" de Zhang & Zhang). Ensemble só em gráfico (≈80% segundo Zhang & Zhang). Afirmam sem mostrar que treinar com todo o passado "would degrade even further" (a JE do projeto contradiz). Setting 4 escolhe o melhor de 6 gases pelo teste. Escala [−1, 1].
  - Zhang & Zhang [5]: LB e K−1→K; DAELM usa 20–50 amostras rotuladas do lote de teste (não comparável); DAELM-T(50) 91,86% / 91,82%.
  - Zhao et al. [6]: o mais parecido com o pipeline (correlação de Pearson, corte 0,9), mas **feita no dataset inteiro antes da divisão**; Setting 2 ambíguo; ILS 89,3% na Tabela 10 x 83,4% na conclusão; SVM do Lote 1: 60,3%→40,7%.
  - Liu, Chu & Tang [7] e Liu & Tang [8]: excluem o Tolueno (5 classes); resultados só em gráficos; [7] treina 1..T e testa todos os seguintes; [8] treina 1–5 e testa 6–10.
  - [7] lido inteiro em 08/12/2026: ensemble 2D = 1ª dimensão (SVMs binários par a par de cada lote, pesados pela acurácia no lote mais recente S_T, formam o SVM multiclasse do lote) + 2ª dimensão (SVMs multiclasse dos lotes 1..T pesados pela acurácia em S_T). A variância dos pesos (Tabela 1) mede a estabilidade do "pre-aging", **não** é métrica de classificação; a métrica é a acurácia com IC de 95%. O "MLP ensemble" da Fig. 2 é de Amini et al. (ref. [20] deles), só comparação.
- **DOIs conferidos em 08/12/2026** no Crossref/DataCite: todos os DOIs de `referencias_pesquisadas.md` e das referências [1]–[8] existem e os metadados batem (inclui [2] = 10.1016/j.chemolab.2013.10.012). O link da [4] no relatório deve ser o DOI 10.1016/j.snb.2012.01.074, não o proxy da CAPES.
- Comparação com o projeto (Seção 4/5): nenhum trabalho usa F1 ou G-mean; nenhum diz explicitamente que ajusta a normalização só no treino; nenhum avalia a JE testando só no lote seguinte; o projeto mantém as 6 classes. Correspondência de protocolos: LB = Setting 1 de Vergara/Zhang; JD = Setting 2.
- Onde procurar artigos: Periódicos CAPES (CAFe/UCS), Google Scholar ("Citado por" do Vergara 2012), MDPI Sensors, arXiv, Semantic Scholar/Connected Papers.

## Pendências conhecidas
(Atualizado em 08/12/2026. O `.md` na raiz reflete o Google Docs do usuário nessa data: Seções 1–10 completas, **15 páginas no Docs**.)

### Reescrita (o usuário vai reescrever com as próprias palavras)
- **Seção 6 (análise exploratória):** ainda tem números da escala log: η² mediano "0,30 → 0,31" (certo: 0,29 → 0,34), top 10 "0,80 → 0,30" (certo: 0,72 → 0,38), outliers "2,7% a 52%" e "1,5% a 52%" (certo: 23,7%–68,9% pelo próprio lote; 25,5%–92,5% pelos limites do Lote 1), pares |r| > 0,95 "308 a 858" (certo: 297 a 850). Figuras 2 e 3 têm numeração repetida com a Seção 5; a "Eq. 7" está vazia no MD. Ver "Análise exploratória" acima.
- **Seção 9 (resultados):** texto gerado por IA em 08/12. Problemas no MD: placeholders "[Figura: baseline_degradacao.png]", "[Figura: f1_por_classe.png]", "[Figura: deslocamento_medias.png]", "[Figura: discriminacao_lotes.png]" ainda no texto; tabela dos experimentos com dois rótulos ("Tabela E" e "Tabela 7"); **falta a subseção de comparação com a literatura** (o enunciado pede; a Conclusão já cita os números: LB 30,6%/43,0% x 38,9% de Vergara; JD 67,6%/71,0% x 68,0%; MLP JE 79,3% x ≈80% do ensemble; DAELM 91,9% usa rótulos do teste).
- **Seção 10 (conclusão):** texto gerado por IA em 08/12.

### Diminuir o relatório (15 páginas no Docs; limite 12, e o ACM tende a manter ou aumentar)
Sugestões, da maior para a menor economia:
1. **Tabela 4 (Seção 8) repete a Tabela 1 (Seção 2):** remover e citar a Tabela 1 (a Tabela 4 ainda tem erro: total do Lote 2 = 1.244, não 1224). ≈ 1/3 de página.
2. **Figura 1 (Seção 2, duas imagens) repete a Tabela 1:** manter só a tabela ou só uma das imagens. ≈ 1/2 página.
3. **Figura 3 da Seção 6 (PCA, duas imagens):** remover; as figuras de PCA estão espremidas (ver "Análise exploratória") e a PCA já aparece em "o que não deu certo". ≈ 1/2 página.
4. **Seção 9, Figuras 4–6 (ACC, F1-M, GM):** manter F1-M e GM lado a lado e citar a ACC só no texto. Não acrescentar as figuras dos placeholders: apontar para as da Seção 6 ou tirar a menção. ≈ 1/2 página.
5. **Seção 4:** os parágrafos por artigo repetem a Tabela 2; reduzir cada um a 1–2 linhas com o que a tabela não mostra (pré-processamento, CV, exclusão do Tolueno). ≈ 1/2 página.
6. **Seção 5:** "Desbalanceamento" e "Outliers" repetem os experimentos complementares da Seção 9; deixar uma frase remetendo à Seção 9 e tirar a Figura 3 (outliers) ou a Figura 2 (ΔR dos 16 sensores). ≈ 1/3 de página.
7. **Tabela 5 (treino acumulado da JE):** reduzir às colunas k, teste, Tolueno e total. ≈ 1/6 de página.
8. **Repetições de texto:** a Discussão da Seção 9 repete os números da Seção 6 (deslocamento, η²), e a Conclusão repete a Seção 9; o item "Normalização mín.–máx." da Seção 9 não aparece em outro lugar e pode sair.
9. **No LaTeX:** `\setcopyright{none}` e `\settopmatter{printacmref=false}` (se o professor permitir), matrizes de confusão e figuras por lote como `subfigure` lado a lado, `\small` nas tabelas.

### Outras
- **Slides no formato da UCS: TESTE feito em 08/12/2026, aguardando aprovação.** Base: manual de identidade visual da FUCS (https://fundacao.ucs.br/site/midia/arquivos/manual-identidade-visual-fucs.pdf): fonte Metropolis, azul-marinho #122357, azul #004fe1, vermelho #ee3244, cinzas #3c3c3b/#dadad8, título de seção em caixa alta no topo à esquerda, marca no topo à direita, rodapé com título e número da página, capa com diagonal azul. **Restrição do usuário: não usar o nome FUCS; se precisar, usar "UCS".** Arquivos novos: `relatorio/apresentacao_ucs.html` → `relatorio/Apresentacao_Concept_Drift_E-nose_UCS.pdf` (12 slides, mesmo conteúdo). O `apresentacao.html` e o PDF original não foram alterados. Logo da UCS (sem a FUCS) recortado do manual (p. 37–38) em `relatorio/logos/`: `logo_ucs_cor.png` no canto superior direito dos slides claros, `logo_ucs_escuro.png` no slide escuro e `logo_ucs_completo_escuro.png` (com "Universidade de Caxias do Sul") na capa. Se aprovado, decidir qual PDF entregar.
- **Conversão para LaTeX (template ACM Journals, Overleaf):** o usuário vai mandar o relatório pronto para o Claude converter. Conferir 8–12 páginas.
- **Seção 3:** falta a frase que define C (classes presentes no lote de teste), N, TP, FP, FN; erro de digitação "uma classe presente com revocação 0 para o G-mean ser 0" (→ "faz o G-mean ser 0"). Os itens "[2]→[4]" e "como sugere [3]" já foram corrigidos.
- **Seção 7:** o MD não tem as fórmulas (o enunciado pede "formulário matemático"); as fórmulas em LaTeX foram entregues em 08/12 (discriminante da LDA, estimadores, MLP com softmax, entropia + decay). Referência sugerida: Hastie, Tibshirani & Friedman (ESL), páginas não conferidas.
- **Referências:** a [2] agora é Gama et al. 2014 (Rodriguez-Lujan saiu). Gama: Crossref confirmou DOI, volume, número, páginas e ano; "Article 44" e "April 2014" não conferidos.
- **Figuras de PCA:** decidir se aplica `coord_cartesian` + centroides pela mediana (ver "Análise exploratória"). Só dá para regenerar no PC com R. Se a Figura 3 da Seção 6 sair (sugestão 3 acima), deixa de ser necessário.
- `relatorio/~$...docx` é arquivo de lock do Word — não commitar.
- Commitar as mudanças de 07/12 e 08/12/2026 (main.r sem ZV, requirements.R, README, CLAUDE.md, referencias_pesquisadas.md, figuras regeneradas, apresentacao.html e o PDF novo dos slides) quando o usuário pedir.

### Concluídas em 08/12/2026
- **Slides refeitos** sem log e com os números finais (`relatorio/apresentacao.html` → `Apresentacao_Concept_Drift_E-nose.pdf`, 12 slides). Pedidos do usuário depois: título "Classificação Temporal e Mitigação de Concept Drift em Sensores de Gás"; roteiro removido; "Questão investigada" removida do slide dos classificadores; no slide de revocação, sem "(maior queda)", com Acetona e Tolueno destacados em outra cor (`tr.perda`). Números por lote calculados do `.rds`; tempos do CLAUDE.md. Mudanças em relação aos antigos: sem o card do log; G-mean na tabela do slide 8; coluna de memória removida (não dava para recalcular sem o R; o card "4× menos memória" virou "≈ 3× menos amostras"); a figura do slide 6 trocou `pca_lotes.png` (ilegível sem log) por `deslocamento_medias.png`; linha "Sem log" tirada dos experimentos complementares; PCA retém 5–13 componentes (6 no Lote 1); remoção de outliers descarta em média 37% do treino na JD.
- **Seção 4** revisada pelo usuário (fatos dos artigos — kernel do Zhao, ELM de 1000 neurônios do Zhang & Zhang, MLP e DWF do Liu & Tang — conferidos numa sessão em outro PC, segundo o usuário); **Seção 5** com os números certos (a seleção por correlação refeita a cada iteração já está no texto); **Seção 8** colada pelo usuário; referências [1]–[3] no formato ACM; DOIs conferidos.
- Placeholders do cabeçalho: não se aplicam (o relatório do repositório é só base).
