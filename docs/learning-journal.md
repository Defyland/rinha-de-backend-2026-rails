# Learning Journal

## Como este journal usa evidencias

- Base primaria:
  working tree atual, `README.md`, `Gemfile`, `Dockerfile`,
  `.github/workflows/ci.yml`, `app/controllers/ready_controller.rb`,
  `app/controllers/fraud_scores_controller.rb` e
  `test/integration/bootstrap_contract_test.rb`.

## O que o historico nao prova

- Nao ha implementacao do desafio para provar throughput, latencia ou correcao.
- Nao ha contrato real de `POST /fraud-score`.
- Nao ha benchmark, vetor ou topologia final de submissao.

## 1. Objetivo do projeto

O objetivo atual deste repo nao e ensinar a solucao da Rinha; e ensinar a
disciplina de manter um bootstrap Rails pequeno, operavel e honesto antes de
entender as restricoes completas.

Ao terminar esta leitura, o leitor deve conseguir:

- listar o que ja foi preparado;
- subir e testar a superficie bootstrap;
- listar o que ainda esta totalmente em aberto;
- explicar por que a proxima etapa correta e arquitetura, nao feature fake.

## 2. Como ler o repositorio primeiro

1. Leia `README.md`.
2. Leia `.ruby-version`, `.tool-versions` e `Dockerfile`.
3. Leia `Gemfile`, `.github/workflows/ci.yml` e `bin/ci`.
4. Leia `config/routes.rb`, `app/controllers/ready_controller.rb` e
   `app/controllers/fraud_scores_controller.rb`.

## 3. Historia disponivel

- O repo ja tem um commit de baseline e um loop pequeno de melhoria.
- O bootstrap agora sobe HTTP sem depender de banco.
- `README.md`, os controllers e o teste de integracao concentram a maior parte
  da evidencia util desta fase.

## 4. Decisoes provisorias ja visiveis

- Rails API-only sem banco nesta fase:
  pro: mantem o repo operavel sem fingir persistencia.
  contra: algumas decisoes definitivas de dados ficam explicitamente adiadas.

- Placeholder explicito em `/fraud-score`:
  pro: evita fingir prontidao competitiva.
  contra: ainda nao valida o contrato real do desafio.

## 5. Comandos de terminal que um specialist usaria aqui

```bash
git status --short
cat README.md
bin/rails routes
bin/ci
```

## 6. Proximas perguntas

- Qual boundary separa score sincrono de indexacao vetorial?
- O que precisa viver no processo HTTP e o que pode virar worker?
- Rails ainda faz sentido depois de ler o enunciado inteiro?
