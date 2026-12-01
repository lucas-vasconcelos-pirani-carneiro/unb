# Projeto 2 - Teoria e Aplicação de Grafos

**Integrantes:**
- Caio Merçon Pereira Carvalho - 231028746
- Lucas Vasconcelos Pirani Carneiro - 251031785
- Pedro Zambrozi Brunhara - 242039579

## Sumário

- [1. Introdução](#1-introdução)
- [2. Objetivos](#2-objetivos)
  - [2.1. Objetivo Geral](#21-objetivo-geral)
  - [2.2. Objetivos Específicos](#22-objetivos-específicos)
- [3. Formulação do Problema](#3-formulação-do-problema)
  - [3.1. Características da Instância](#31-características-da-instância)
  - [3.2. Restrições do Problema](#32-restrições-do-problema)
  - [3.3. Tratamento e Validação dos Dados](#33-tratamento-e-validação-dos-dados)
- [4. Grafo Bipartido](#4-grafo-bipartido)
  - [4.1. Exemplo](#41-exemplo)
- [5. Emparelhamento em Grafos Bipartidos](#5-emparelhamento-em-grafos-bipartidos)
- [6. Emparelhamento Estável](#6-emparelhamento-estável)
- [7. Algoritmo de Gale-Shapley](#7-algoritmo-de-gale-shapley)
  - [7.1. Alunos propõem aos projetos](#71-alunos-propõem-aos-projetos)
  - [7.2. Projetos propõem aos alunos](#72-projetos-propõem-aos-alunos)
  - [7.3. Variação adotada](#73-variação-adotada)
- [8. Caminhos Alternados e Aumentantes](#8-caminhos-alternados-e-aumentantes)
- [9. Critérios de Preferência e Desempate](#9-critérios-de-preferência-e-desempate)
- [10. Processo Iterativo de Emparelhamento](#10-processo-iterativo-de-emparelhamento)
- [11. Indicadores e Matriz de Emparelhamento](#11-indicadores-e-matriz-de-emparelhamento)
- [12. Visualização Gráfica](#12-visualização-gráfica)
- [13. Resultados](#13-resultados)
- [14. Limitações](#14-limitações)
- [15. Como Executar](#15-como-executar)
- [16. Tecnologias Utilizadas](#16-tecnologias-utilizadas)
- [17. Referências](#17-referências)

## 1. Introdução

Este projeto desenvolve uma solução para o problema de alocação de alunos em projetos universitários (*Student-Project Allocation Problem - SPA*), utilizando algoritmos de emparelhamento estável em grafos bipartidos.

O problema consiste em alocar 200 alunos em 50 projetos universitários, considerando suas preferências, a quantidade de vagas disponíveis e a nota mínima exigida por cada projeto.

Cada aluno pode indicar até **três projetos em ordem de preferência**, enquanto cada projeto possui uma capacidade máxima de alunos e exige uma nota agregada mínima para aceitar candidatos.

A solução foi desenvolvida a partir de variações do algoritmo de **Gale-Shapley**, produzindo emparelhamentos estáveis e aumentando a quantidade de alunos alocados por meio de caminhos alternados.

Além da implementação dos algoritmos, foram realizadas simulações das duas estratégias de proposição, visualizações da evolução dos emparelhamentos e análises dos resultados obtidos.

## 2. Objetivos

### 2.1. Objetivo Geral

Implementar uma solução para o problema de alocação de alunos em projetos universitários, buscando obter um **emparelhamento estável com o maior número possível de alunos alocados**, respeitando as restrições estabelecidas.

### 2.2. Objetivos Específicos

- Implementar as variações do algoritmo de Gale-Shapley, considerando propostas realizadas pelos alunos e pelos projetos.
- Aplicar caminhos alternados para tentar aumentar a quantidade de alunos alocados.
- Realizar dez iterações determinísticas do processo de emparelhamento.
- Desenvolver uma visualização gráfica da evolução das propostas, aceitações e rejeições.
- Calcular o índice de preferência por projeto e construir a matriz final de emparelhamento.
- Analisar e comparar os resultados das duas estratégias implementadas.

## 3. Formulação do Problema

### 3.1. Características da Instância

A instância fornecida para o projeto apresenta as seguintes características:

- **Alunos:** 200 candidatos identificados de A1 até A200.
- **Projetos:** 50 projetos identificados de P1 até P50, com no máximo 80 vagas no total.
- **Preferências:** Cada aluno pode indicar até três projetos, em ordem de preferência.
- **Nota agregada:** Cada aluno possui uma nota inteira pertencente ao conjunto {3, 4, 5}.
- **Capacidade dos projetos:** Cada projeto possui uma quantidade máxima de vagas disponíveis.
- **Requisito mínimo:** Cada projeto estabelece uma nota agregada mínima (3, 4 ou 5) para aceitar um aluno.
- **Cota mínima:** Cada projeto realizado deve selecionar pelo menos um aluno.

### 3.2. Restrições do Problema

A solução computacional considera as seguintes restrições:

1. **Preferências dos alunos:** Cada aluno só pode ser alocado a um projeto que tenha indicado entre suas preferências.
2. **Elegibilidade:** A nota agregada do aluno deve ser maior ou igual à nota mínima exigida pelo projeto.
3. **Capacidade:** O número de alunos alocados em cada projeto não pode exceder sua capacidade máxima.
4. **Quantidade mínima de alunos:** Cada projeto realizado deve ter pelo menos um aluno.
5. **Estabilidade:** A alocação deve ser estável, sem a existência de pares bloqueadores.
6. **Determinismo:** O algoritmo não utiliza critérios de escolha aleatórios, garantindo a reprodutibilidade dos resultados.

### 3.3. Tratamento e Validação dos Dados

Durante o processamento dos dados, foram aplicadas as seguintes regras:

- Preferências para projetos inexistentes são ignoradas (5 ocorrências).
- Preferências repetidas são removidas, mantendo a primeira ocorrência (11 ocorrências).
- Candidaturas de alunos abaixo da nota mínima exigida pelo projeto são desconsideradas e não geram aresta no grafo.

A instância original continha 596 preferências, e 580 permaneceram após o tratamento. Em seguida, foi validada a elegibilidade dos candidatos para cada projeto.

**Tratamento das cotas mínimas:** O arquivo de entrada informa apenas o número de vagas e a nota mínima de cada projeto, então o mínimo de alunos por projeto foi tomado como 1. Um projeto sem nenhum aluno alocado é considerado **não realizado**. Como ele não possui alunos, não há ninguém a liberar nem emparelhamento a refazer. O programa distingue dois casos:

- **Sem alunos elegíveis (inviáveis):** P11, P13, P19, P32, P33, P42 e P46. Nenhum candidato atende à nota mínima, então esses projetos não podem ser realizados em nenhuma alocação. O máximo possível é, portanto, 43 projetos realizados.
- **Com elegíveis, mas sem alocação:** todos os candidatos elegíveis foram alocados em projetos que preferem. Preencher esses projetos exigiria, em geral, que algum aluno aceitasse um projeto menos preferido.

Nenhuma associação que viole as restrições de preferência ou elegibilidade é criada para cumprir a cota mínima.

## 4. Grafo Bipartido

Um grafo bipartido é um grafo cujos vértices podem ser divididos em dois conjuntos disjuntos, de modo que cada aresta conecte vértices de conjuntos diferentes.

Neste projeto, os dois conjuntos são:

- **Alunos:** vértices que representam os candidatos.
- **Projetos:** vértices que representam as oportunidades disponíveis.

As arestas representam as possíveis associações entre alunos e projetos, considerando as preferências e os requisitos mínimos de cada projeto.

Uma aresta entre um aluno e um projeto existe somente quando o aluno indicou aquele projeto entre suas preferências e atende ao requisito mínimo de nota estabelecido.

### 4.1. Exemplo

Considere três alunos (A1, A2 e A3) e dois projetos (P1 e P2). Suponha que A1 (nota 5) e A2 (nota 3) indiquem P1, que exige nota mínima 5, e que A3 (nota 4) indique P2, que exige nota mínima 3. Serão criadas as arestas (A1, P1) e (A3, P2). A candidatura de A2 ao P1 não gera aresta, pois a nota 3 é inferior à nota mínima do projeto.

Essa representação identifica as possibilidades de alocação e constitui a estrutura utilizada pelos algoritmos de emparelhamento.

## 5. Emparelhamento em Grafos Bipartidos

Um emparelhamento é um conjunto de arestas que não possuem vértices em comum. Em outras palavras, cada vértice pode participar de, no máximo, uma associação.

Neste projeto, os projetos possuem múltiplas vagas. Por isso, foi utilizada uma variação do emparelhamento bipartido com capacidades (*Many-to-One Matching*), na qual:

- Cada aluno pode ser associado a, no máximo, um projeto.
- Cada projeto pode receber múltiplos alunos, respeitando sua capacidade máxima.
- As associações respeitam os requisitos de elegibilidade.
- Cada projeto realizado tem pelo menos um aluno.

## 6. Emparelhamento Estável

Um emparelhamento é considerado estável quando não existem pares bloqueadores (*blocking pairs*).

Um par formado por um aluno e um projeto é considerado bloqueador quando ambos preferem estar associados entre si em vez de manter suas alocações atuais.

Para que isso ocorra:

- O aluno deve preferir o projeto à sua alocação atual ou estar sem alocação.
- O projeto deve considerar o aluno aceitável (elegível) e possuir uma vaga disponível ou alocar algum aluno de nota **estritamente menor** que a do aluno em questão.

A existência de pelo menos um par bloqueador indica que o emparelhamento não é estável.

Como as notas só têm três valores, há muitos empates. A verificação de estabilidade do projeto considera o projeto indiferente entre alunos de mesma nota, ou seja, usa a **estabilidade fraca com empates**. A busca por caminhos alternados explora justamente esses empates.

## 7. Algoritmo de Gale-Shapley

O algoritmo de **Gale-Shapley** é utilizado para encontrar emparelhamentos estáveis por meio de um processo iterativo de propostas e rejeições.

Foram implementadas duas estratégias de proposição, adaptadas ao problema de alocação de alunos em projetos com capacidades.

### 7.1. Alunos propõem aos projetos

- Cada aluno não alocado propõe ao projeto mais bem classificado de sua lista que ainda não tenha tentado.
- Os projetos avaliam os candidatos recebidos, junto com os que já mantêm, conforme sua lista de preferência.
- Se o total ultrapassar a capacidade, os projetos mantêm os candidatos de maior prioridade e rejeitam os demais.
- Os alunos rejeitados tentam suas próximas preferências.

O processo continua até que não existam novas propostas possíveis.

### 7.2. Projetos propõem aos alunos

- Cada projeto propõe aos próximos alunos da sua lista de preferência até preencher suas vagas livres.
- Cada aluno avalia as propostas recebidas e mantém aquela correspondente ao projeto que considera mais desejável, rejeitando as demais.
- Os projetos cujas propostas forem rejeitadas, ou que perderem um aluno, voltam a propor aos candidatos seguintes da lista.
- O processo continua até que não existam novas propostas possíveis.

### 7.3. Variação adotada

A lógica utilizada é a variação do Gale-Shapley para hospitais/residentes com cotas máximas, que corresponde ao problema SPA de Abraham, Irving e Manlove (2007) quando cada projeto tem um único responsável e não há limite adicional por orientador. Ela é combinada com:

- listas de preferência **estritas** para os projetos, com desempate por ordem de chegada (seção 9);
- um passo de **aumento por caminhos alternados**, que explora os empates de nota (seção 8);
- verificação final de pares bloqueadores.

As duas estratégias foram simuladas e comparadas. A solução final adota a lista de preferência dos projetos como estratégia principal, conforme estabelecido no enunciado, e a estratégia de proposição pelos alunos é apresentada para comparação.

## 8. Caminhos Alternados e Aumentantes

Um **caminho alternado** é um caminho no grafo cujas arestas alternam entre aquelas pertencentes ao emparelhamento e aquelas que não pertencem.

Um **caminho aumentante** é um caminho alternado que começa e termina em vértices não emparelhados. Sua utilização permite aumentar em uma unidade a quantidade de associações no emparelhamento.

Neste projeto, uma busca em largura (BFS), a partir de cada aluno `u` sem projeto, procura um caminho

`u -> p1 -> v1 -> p2 -> v2 -> ... -> pk`

em que:

- `pk` tem vaga livre;
- cada aluno `v_i` que perde a vaga em `p_i` é um dos alunos de menor nota do projeto, com nota menor ou igual à do aluno que ocupará a vaga (o projeto não o prefere, então nenhum par bloqueador é criado);
- cada `v_i` se desloca para outro projeto da sua lista de preferência em que é elegível.

Se o caminho existe, ele é aplicado e o emparelhamento aumenta em uma unidade. A busca respeita as capacidades, as preferências e a elegibilidade, e a solução final é verificada quanto a pares bloqueadores.

**Momento da busca em cada estratégia:**

- **Alunos propõem:** só entram na busca os alunos que já esgotaram suas propostas, pois os demais ainda podem ser atendidos pelo próprio Gale-Shapley.
- **Projetos propõem:** a busca ocorre quando os projetos esgotaram suas propostas, isto é, depois que o Gale-Shapley convergiu.

## 9. Critérios de Preferência e Desempate

As listas de preferência dos dois lados foram construídas da seguinte forma:

**Preferência dos alunos:**

- Utiliza-se a ordem de projetos informada no arquivo de entrada.

**Preferência dos projetos:**

- Os alunos elegíveis são classificados pela Nota Agregada, em ordem decrescente (5 > 4 > 3).
- Em caso de empate, utiliza-se a **ordem de chegada** das candidaturas ao projeto, conforme a orientação dada em aula. A ordem de chegada é representada pelo identificador do aluno em ordem crescente (A1 antes de A2, e assim por diante), que segue a ordem do arquivo de entrada.

A lista resultante é estrita, determinística e a mesma nas duas estratégias. Não há sorteio em nenhuma etapa. A ordem de processamento dos alunos também segue seus identificadores em ordem crescente.

Somente candidaturas válidas entram nas listas, isto é, aquelas em que o projeto foi indicado pelo aluno e o requisito mínimo de nota foi atendido.

## 10. Processo Iterativo de Emparelhamento

A solução é executada em dez iterações sequenciais, conforme solicitado no enunciado. As dez iterações formam um laço, e cada iteração:

1. realiza as propostas (dos alunos ou dos projetos, conforme a estratégia);
2. aplica as decisões e registra as rejeições, mantendo os emparelhamentos temporários;
3. busca caminhos alternados a partir dos alunos que continuam sem projeto, nas condições descritas na seção 8, e aplica os que forem encontrados;
4. registra o estado da iteração e o apresenta no grafo.

Todas as iterações são determinísticas. Após a convergência do Gale-Shapley, as iterações restantes não têm novas propostas nem novos caminhos, e por isso aparecem idênticas. Ao final, são verificados os pares bloqueadores, as capacidades e os projetos sem alunos, e são apresentadas as soluções e a evolução da quantidade de alunos alocados.

## 11. Indicadores e Matriz de Emparelhamento

**Matriz de emparelhamento.** Para cada aluno alocado, a matriz mostra:

- o aluno;
- o projeto ao qual foi alocado;
- a classificação do aluno na lista de preferência do projeto (por exemplo, "2º, Top 2 de 8 alunos");
- a classificação do projeto na lista de preferência do aluno (por exemplo, "1ª escolha").

Isso evidencia os ganhos e as perdas de cada lado.

**Índice de preferência por projeto.** Cada candidatura vale 3 pontos se o projeto é a 1ª escolha do aluno, 2 pontos se é a 2ª e 1 ponto se é a 3ª. O índice é a soma desses pontos. O enunciado não define a fórmula, então os pesos 3/2/1 foram uma escolha do grupo, na variável `PESOS`. O notebook também calcula:

- o **índice por vaga** (pontos divididos pelo número de vagas);
- a **concorrência** (candidatos elegíveis divididos pelo número de vagas).

A tabela é ordenada do projeto mais procurado para o menos procurado e comparada com o resultado final da alocação.

**Indicadores de comparação.** Para cada estratégia, o notebook calcula o número de alunos emparelhados, a distribuição entre 1ª, 2ª e 3ª escolha, a escolha média do aluno, a posição relativa média do aluno na lista do projeto, os projetos sem alunos e os pares bloqueadores.

## 12. Visualização Gráfica

Foi desenvolvida uma visualização do grafo bipartido, com os alunos à esquerda e os projetos à direita. Para cada uma das dez iterações é gerada uma figura, com cores diferentes para as arestas:

- **Azul - proposta ativa:** propostas em andamento na iteração.
- **Verde - emparelhamento temporário:** associações mantidas durante o processo.
- **Vermelho - rejeição:** propostas recusadas.

O notebook apresenta a evolução das dez iterações das duas estratégias de proposição, destacando a solução obtida com a lista de preferência dos projetos.

## 13. Resultados

| Indicador | Alunos propõem | Projetos propõem (final) |
|---|---|---|
| Alunos emparelhados | 58 | 58 |
| Alunos sem projeto | 142 | 142 |
| Alunos na 1ª / 2ª / 3ª escolha | 37 / 10 / 11 | 37 / 10 / 11 |
| Escolha média do aluno | 1,552 | 1,552 |
| Posição relativa média na lista do projeto | 0,213 | 0,213 |
| Projetos sem nenhum aluno | 11 | 11 |
| Pares bloqueadores | 0 | 0 |

As duas estratégias chegaram ao mesmo emparelhamento (nenhum aluno com projeto diferente). Como a lista dos projetos é estrita, os dois lados não divergem nesta instância.

**Evolução (projetos propõem):**

| Iteração | Propostas | Rejeições | Caminhos | Emparelhados |
|---|---|---|---|---|
| 1 | 63 | 25 | 0 | 38 |
| 2 | 22 | 10 | 0 | 50 |
| 3 | 8 | 5 | 0 | 53 |
| 4 | 5 | 3 | 0 | 55 |
| 5 | 3 | 1 | 0 | 57 |
| 6 | 0 | 0 | 1 | 58 |
| 7 a 10 | 0 | 0 | 0 | 58 |

**Pontos de destaque:**

- **Projetos realizados.** 39 dos 50 projetos foram realizados. Sete são inviáveis por não terem candidatos elegíveis (máximo possível: 43), e quatro (P23, P44, P48 e P50) têm elegíveis, mas todos foram alocados em projetos que preferem.
- **Demanda não é viabilidade.** O P30 é o projeto de maior índice (56 pontos). O P19 é o 7º mais procurado (42 pontos), mas não tem nenhum candidato elegível.
- **Teste de sanidade (seção 5.3 do notebook).** Sem os caminhos alternados, as duas estratégias do Gale-Shapley emparelham 57 alunos, com o mesmo conjunto de alunos e a mesma ocupação por projeto, como previsto para listas estritas. Os caminhos alternados elevam o resultado para 58.

## 14. Limitações

- Com empates de nota, encontrar um emparelhamento estável de tamanho máximo é um problema difícil em geral. A solução é uma **heurística**: os caminhos alternados aumentam o emparelhamento (de 57 para 58), mas não há garantia de que o resultado seja o máximo possível.
- O mínimo de 1 aluno por projeto foi assumido, pois o arquivo de entrada não informa o mínimo de cada projeto.
- A "ordem de chegada" foi interpretada como a ordem das candidaturas no arquivo de entrada (identificador do aluno).
- A estabilidade verificada é a fraca, com empates de nota.

## 15. Como Executar

1. Abra o notebook do projeto no Google Colab.
2. Coloque os arquivos de dados `projetos.txt` e `alunos.txt` na pasta indicada nas células de leitura (por padrão, `/content/drive/MyDrive/Colab Notebooks/proj2-tag/`) e monte o Google Drive quando solicitado. Se preferir, ajuste os caminhos nessas células.
3. Execute todas as células **na ordem**. Os gráficos de cada iteração são gerados nas seções 4 e 5 do notebook.

## 16. Tecnologias Utilizadas

O projeto foi desenvolvido em Python, em um notebook Google Colab, com as bibliotecas:

- `pandas`, para tabelas e indicadores;
- `networkx`, para a construção do grafo bipartido;
- `matplotlib`, para as figuras de cada iteração;
- `collections` (`Counter` e `deque`) e `pathlib`, para estruturas auxiliares e leitura dos arquivos.

## 17. Referências

ABRAHAM, D. J.; IRVING, R. W.; MANLOVE, D. F. (2007). Two algorithms for the student-project allocation problem. *Journal of Discrete Algorithms*, 5(1), p. 73-90.
