# Learning Journal

## Como este journal usa evidencias

- Base primaria:
  working tree atual, `README.md`, `Gemfile`, `Dockerfile`,
  `.github/workflows/ci.yml`, `app/controllers/ready_controller.rb`,
  `app/controllers/fraud_scores_controller.rb`, `lib/fraud_scoring/*` e
  `test/`.

## O que o historico nao prova

- Nao ha benchmark serio com `references.json.gz`.
- Nao ha indexacao vetorial pronta para a competicao.
- Nao ha branch `submission` nem score oficial.

## 1. Objetivo do projeto

O objetivo atual deste repo e ensinar o contrato oficial da Rinha 2026 em Rails
sem pular direto para arquitetura de competicao.

Ao terminar esta leitura, o leitor deve conseguir:

- explicar as 14 dimensoes do vetor;
- localizar o boundary entre payload, vetorizacao e score;
- subir a API e validar o contrato HTTP;
- listar com honestidade o que ainda falta para competir.

## 2. Como ler o repositorio primeiro

1. Leia `README.md`.
2. Leia `.ruby-version`, `.tool-versions` e `Dockerfile`.
3. Leia `Gemfile`, `.github/workflows/ci.yml` e `bin/ci`.
4. Leia `config/routes.rb`, `app/controllers/ready_controller.rb` e
   `app/controllers/fraud_scores_controller.rb`.

## 3. Historia disponivel

- O repo ja tem um commit de baseline e um loop pequeno de melhoria.
- O repo continua sem banco, mas agora responde `POST /fraud-score`.
- `lib/fraud_scoring` concentra a maior parte da evidencia tecnica desta fase.

## 4. Decisoes provisorias ja visiveis

- Rails API-only sem banco nesta fase:
  pro: mantem o repo operavel sem fingir persistencia.
  contra: algumas decisoes definitivas de dados ficam explicitamente adiadas.

- KNN exato com dataset pequeno por default:
  pro: deixa o contrato oficial auditavel e barato de rodar.
  contra: nao prova latencia nem readiness competitiva.

## 5. Comandos de terminal que um specialist usaria aqui

```bash
git status --short
cat README.md
bin/rails routes
bin/rails test
bin/rails zeitwerk:check
bin/ci
```

## 6. Proximas perguntas

- Qual estrategia de indexacao torna Rails defensavel no budget oficial?
- Vale preprocessar `references.json.gz` para um formato mais barato?
- Este repo deve continuar como study asset ou perseguir uma branch `submission`?
