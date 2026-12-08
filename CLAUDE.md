# CLAUDE.md

Contexto e decisões do projeto **Classificação Temporal e Mitigação de Concept Drift em Sensores de Gás** (trabalho da disciplina de Aprendizado de Máquina, UCS). O README.md descreve como executar e lista todas as saídas; este arquivo registra **o enunciado, as restrições e o porquê das decisões**.

## AO INICIAR UMA NOVA SESSÃO (fazer antes de qualquer outra coisa)

Na primeira resposta da sessão, lembrar o usuário de:
1. **Código já executado (07/12/2026)** com R 4.6.1 via `Rscript` (o R está instalado em `C:/Program Files/R/R-4.6.1/bin/Rscript.exe`; o Claude pode rodar o script). Sem erros. Pacotes: ver `requirements.R`. Rodar com `Rscript -e 'source("main.r", echo=TRUE)'` gera um `Rplots.pdf` na raiz: apagar depois. Testes de variações (log, mín.–máx.) foram feitos em **cópias do projeto no scratchpad**, nunca alterando o `main.r` nem as figuras.
2. **Comparação com x sem log já feita (07/12/2026, semente 4561):** a versão com log reinserida reproduz exatamente `resultados/resultados_com_log_referencia.md`. Sem log (F1-M médio): LDA LB 0,351→0,225, JE 0,676→0,665, JD 0,704→0,643; MLP LB 0,382→0,287, JE 0,730→0,766, JD 0,671→0,657. **Decisão final do usuário (07/12/2026): o log fica FORA do script.** Não voltar a sugerir. Os números finais são os da versão sem log.
3. **ZV verificado e removido do script (07/12/2026):** nenhum atributo é removido pelo `"zv"` em nenhum treino (LB, 9 JE, 9 JD); nenhum atributo tem desvio-padrão 0 nem é apontado pelo `nearZeroVar`.
4. **Normalização mín.–máx. [−1, 1] testada e descartada (07/12/2026):** ver "Pré-processamento".
5. **Listar as pendências** da seção "Pendências conhecidas" no fim deste arquivo.

## Restrição sobre o uso de IA (ler antes de qualquer coisa)

O enunciado **proíbe** usar IA generativa para redigir explicações, fundamentação teórica, revisão bibliográfica ou interpretação de resultados do relatório. A identificação de texto gerado por IA ou de referências fictícias **anula a nota do relatório**. O uso tolerado é apenas:

- depuração de erros de código R;
- revisão ortográfica.

Portanto: **Perguntar antes de escrever, e caso for escrever ou reescrever texto cuide com as palavras e tente seguir o estilo do autor**.

Na sessão de 07/12/2026 o usuário pediu e recebeu de IA: reescrita simplificada de uma frase da Seção 5 (colinearidade), notas em tópicos dos 5 artigos da Seção 4, a tabela de 4 colunas e um rascunho de parágrafo de comparação crítica. Sempre que isso acontecer, lembrar que o usuário deve reescrever com as próprias palavras e **declarar o uso na Declaração de IA**. Preferir entregar **tópicos com fatos e citações** em vez de prosa pronta.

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

### Desbalanceamento
Tratado pela **métrica** (F1 Macro e F1 por classe) e pela CV interna estratificada do caret. Up-sampling foi testado e **não** entrou no pipeline (sem ganho: sem log, JD com LDA dá F1-M 0,639 contra 0,643 da proposta).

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
Notas completas, citações literais e BibTeX em `relatorio/referencias_pesquisadas.md`. Referências do usuário: [1] dataset UCI (Vergara, DOI 10.24432/C5RP6W — **não é o artigo**), [2] Rodriguez-Lujan et al. 2014, [3] He & Garcia 2009. Acrescentadas (formato ACM): [4] Vergara et al. 2012 (artigo, Sens. Actuators B 166–167, 320–329), [5] Zhang & Zhang 2015 (IEEE TIM 64(7) 1790–1801, conferir páginas), [6] Zhao et al. 2019 (Sensors 19(18) 3844), [7] Liu, Chu & Tang 2015 (Sensors 15(5) 10180–10193), [8] Liu & Tang 2013 (Sensors 13(7) 9160–9173). Todas lidas (Vergara colado pelo usuário). Os números mudam com o BibTeX do ACM (ordem alfabética): usar `\cite{}`.
- Tabela de 4 colunas (Autores | Ano | Principais resultados | Método de Avaliação) já entregue ao usuário. Fatos-chave:
  - Vergara [4]: só ACC, **sem F1**; o "ACC 88% | F1 85%" do exemplo do enunciado **não existe no artigo**. Médias calculadas da Tabela 5: Lote 1 fixo 38,94%; lote anterior 68,01% (iguais ao "SVM-rbf" de Zhang & Zhang). Ensemble só em gráfico (≈80% segundo Zhang & Zhang). Afirmam sem mostrar que treinar com todo o passado "would degrade even further" (a JE do projeto contradiz). Setting 4 escolhe o melhor de 6 gases pelo teste. Escala [−1, 1].
  - Zhang & Zhang [5]: LB e K−1→K; DAELM usa 20–50 amostras rotuladas do lote de teste (não comparável); DAELM-T(50) 91,86% / 91,82%.
  - Zhao et al. [6]: o mais parecido com o pipeline (correlação de Pearson, corte 0,9), mas **feita no dataset inteiro antes da divisão**; Setting 2 ambíguo; ILS 89,3% na Tabela 10 x 83,4% na conclusão; SVM do Lote 1: 60,3%→40,7%.
  - Liu, Chu & Tang [7] e Liu & Tang [8]: excluem o Tolueno (5 classes); resultados só em gráficos; [7] treina 1..T e testa todos os seguintes; [8] treina 1–5 e testa 6–10.
- Comparação com o projeto (Seção 4/5): nenhum trabalho usa F1 ou G-mean; nenhum diz explicitamente que ajusta a normalização só no treino; nenhum avalia a JE testando só no lote seguinte; o projeto mantém as 6 classes. Correspondência de protocolos: LB = Setting 1 de Vergara/Zhang; JD = Setting 2.
- Onde procurar artigos: Periódicos CAPES (CAFe/UCS), Google Scholar ("Citado por" do Vergara 2012), MDPI Sensors, arXiv, Semantic Scholar/Connected Papers.

## Pendências conhecidas
- O relatório atual está em **Word (.docx)**, mas o enunciado exige **LaTeX com template ACM**. Precisa ser migrado antes da entrega de 13/12 (e conferir 8–12 páginas).
- O cabeçalho do relatório ainda tem placeholders `[NOME DO INTEGRANTE …]` e `[Instituição / Curso / Disciplina]`.
- `relatorio/~$...docx` é arquivo de lock do Word — não commitar.
- **Atualizar relatório e slides** com os resultados finais (seção "Principais resultados"): resumo, Tabelas 5, 6 e 7, Seções 5, 6, 9, 10. Remover do texto tudo sobre a transformação log (Eq. 5, Seção 5, Tabela 7, "o que não deu certo").
- **Seção 5 do relatório (preparação dos dados), revisada em 07/12/2026:** tirar a frase sobre variância zero; trocar 644→556 pares, 18–48→16–47 atributos, 20→26 no Lote 1, up-sampling 0,706 x 0,704 → 0,639 x 0,643, outliers 52%→69% (Lote 4) e tirar "na escala original"; ortografia: frases emendadas por vírgula, "mas não altera as fronteiras do LDA", padronizar "a MLP".
- **Seção 4:** acrescentar as referências [4]–[8]; conferir as páginas do Zhang & Zhang no IEEE Xplore; padronizar o formato das referências [1]–[3] (estão em APA, ABNT e ACM misturados).
- **Seção 3 do relatório** (revisão feita em 07/12/2026): faltava definir o G-mean (texto + fórmula + sigla); "autor" → "autores" do dataset, que é a ref. [1] (Vergara), não [2]; quebrar frases emendadas por vírgula; "G-means" → "G-mean"; deixar claro que quem dá peso igual às classes é o F1-M; recolocar a frase que define C, N, TP, FP, FN e o parágrafo de siglas. As fórmulas em formato texto/Unicode já foram passadas ao usuário.
- **Conferir a numeração das referências** no relatório (na lista antiga, [3] = Romain & Nicolas, [8] = Sokolova).
- **Texto sobre a seleção por correlação** que o usuário vai pedir: destacar que é refeita em cada lote/janela.
- Commitar as mudanças de 07/12/2026 (main.r sem ZV, requirements.R, README, CLAUDE.md, referencias_pesquisadas.md, figuras regeneradas) quando o usuário pedir.
- Limitações já reconhecidas no relatório: uma única semente, grade de hiperparâmetros pequena, sem teste estatístico, corte de correlação fixo.
