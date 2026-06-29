# rinha-de-backend-2026-rails

Estudo especializado em Ruby on Rails para o contrato exato da Rinha de Backend
2026.

Referencia oficial:

- [README oficial](https://github.com/zanfranceschi/rinha-de-backend-2026)
- [API.md](https://github.com/zanfranceschi/rinha-de-backend-2026/blob/main/docs/br/API.md)
- [REGRAS_DE_DETECCAO.md](https://github.com/zanfranceschi/rinha-de-backend-2026/blob/main/docs/br/REGRAS_DE_DETECCAO.md)
- [ARQUITETURA.md](https://github.com/zanfranceschi/rinha-de-backend-2026/blob/main/docs/br/ARQUITETURA.md)
- [DATASET.md](https://github.com/zanfranceschi/rinha-de-backend-2026/blob/main/docs/br/DATASET.md)

## O que este repositorio ja prova

- Sobe um app Rails API-only sem depender de banco de dados.
- Implementa o `POST /fraud-score` real: vetor de 14 dimensoes, `k=5`,
  `fraud_score = fraudes / 5` e `approved = fraud_score < 0.6`.
- Usa os recursos oficiais pequenos (`normalization.json`, `mcc_risk.json` e
  `example-references.json`) por default, sem fingir readiness de competicao.
- Tem testes de vetorizacao, busca vetorial exata e integracao HTTP.
- Tem `bin/ci` e GitHub Actions para testes, lint e verificacoes de seguranca.
- Tem Dockerfile e `docker-compose.study.yml` para estudar a topologia oficial
  com load balancer e duas instancias Rails.

## O que este repositorio ainda nao prova

- Nao cabe no budget oficial com o dataset completo de 3 milhoes de vetores.
- Nao implementa ANN, indice vetorial ou persistencia otimizada.
- Nao tem branch `submission` nem `docker-compose.yml` de entrega oficial.
- Nao traz benchmark ou score competitivo; este repo prioriza contrato e
  clareza arquitetural.

## Como rodar em 5 minutos

```bash
PATH=/Users/allanflavio/.asdf/shims:$PATH bundle install
PATH=/Users/allanflavio/.asdf/shims:$PATH bin/rails server -b 0.0.0.0 -p 9999
curl http://localhost:9999/ready
curl -sS -X POST http://localhost:9999/fraud-score \
  -H 'Content-Type: application/json' \
  -d '{"id":"tx-1329056812","transaction":{"amount":41.12,"installments":2,"requested_at":"2026-03-11T18:45:53Z"},"customer":{"avg_amount":82.24,"tx_count_24h":3,"known_merchants":["MERC-003","MERC-016"]},"merchant":{"id":"MERC-016","mcc":"5411","avg_amount":60.25},"terminal":{"is_online":false,"card_present":true,"km_from_home":29.2331036248},"last_transaction":null}'
PATH=/Users/allanflavio/.asdf/shims:$PATH bin/ci
```

## Dataset oficial completo

O app usa `resources/official/example-references.json` por default para manter o
repo pequeno e executavel. Para estudar o arquivo oficial completo:

```bash
bin/fetch-rinha-resources
RINHA_REFERENCES_PATH=tmp/rinha-official/references.json.gz \
  PATH=/Users/allanflavio/.asdf/shims:$PATH bin/rails server -b 0.0.0.0 -p 9999
```

Isso preserva o contrato exato, mas nao torna o app competitivo em memoria ou
latencia. O baseline continua sendo brute force em Ruby.

## Topologia de estudo

Para subir um load balancer Nginx em `9999` apontando para duas instancias da
API:

```bash
docker compose -f docker-compose.study.yml up --build
```

Essa compose serve para aprender a topologia pedida em
`ARQUITETURA.md`, nao para fingir uma submissao pronta.

## Como avaliar rapido

1. Leia [docs/competition-constraints.md](docs/competition-constraints.md).
2. Leia [docs/architecture.md](docs/architecture.md).
3. Rode `PATH=/Users/allanflavio/.asdf/shims:$PATH bin/rails test`.
4. Rode `PATH=/Users/allanflavio/.asdf/shims:$PATH bin/rails zeitwerk:check`.
5. Rode `PATH=/Users/allanflavio/.asdf/shims:$PATH bin/ci`.
6. Confirme que `POST /fraud-score` responde `{ approved, fraud_score }`.

## Estrutura atual

- `lib/fraud_scoring/payload.rb`: boundary de validacao do payload oficial.
- `lib/fraud_scoring/vectorizer.rb`: traduz payload para as 14 dimensoes.
- `lib/fraud_scoring/reference_store.rb`: aplica KNN exato sobre o dataset de
  referencia.
- `app/controllers/ready_controller.rb`: readiness honesta do modo estudo.
- `app/controllers/fraud_scores_controller.rb`: endpoint principal do contrato.
- `test/`: provas executaveis de vetorizacao, score e HTTP.
- `bin/ci`: entrada unica de verificacao local.

Tradeoffs e decisoes vivem em [docs/architecture.md](docs/architecture.md) e
[docs/decisions.md](docs/decisions.md).

## Limites conhecidos

- Este repo ainda nao esta pronto para submissao.
- O modo default usa `example-references.json`, nao `references.json.gz`.
- A estrategia definitiva de indexacao vetorial continua em aberto.
- O app permanece sem banco, cache e workers porque este loop foca no contrato
  exato, nao em throughput competitivo.
