# Arquitetura Atual

## Objetivo

Este repo implementa o contrato exato da Rinha 2026 sem fingir que ja virou uma
submissao competitiva. O objetivo desta fase e:

- vetorizar o payload oficial em 14 dimensoes;
- calcular `fraud_score` com KNN exato (`k=5`);
- manter um boundary Rails pequeno, sem banco e sem infraestrutura fake;
- documentar claramente o que ainda falta para a branch `submission`.

## Fluxo

```mermaid
flowchart LR
    Request["POST /fraud-score"] --> Payload["FraudScoring::Payload"]
    Payload --> Vectorizer["FraudScoring::Vectorizer"]
    Vectorizer --> Store["FraudScoring::ReferenceStore"]
    Store --> Decision["{ approved, fraud_score }"]
```

## Componentes

- `app/controllers/fraud_scores_controller.rb`
  - recebe o payload HTTP;
  - delega o contrato para `FraudScoring`;
  - responde apenas com `{ approved, fraud_score }`.
- `app/controllers/ready_controller.rb`
  - informa se os recursos de score carregaram;
  - expõe o dataset ativo no modo estudo.
- `lib/fraud_scoring/payload.rb`
  - valida os campos obrigatorios do payload oficial;
  - falha com `422` quando o contrato de entrada quebra.
- `lib/fraud_scoring/vectorizer.rb`
  - aplica as 14 formulas do documento oficial;
  - respeita o `-1` sentinela em `last_transaction: null`.
- `lib/fraud_scoring/reference_store.rb`
  - carrega `normalization.json`, `mcc_risk.json` e o dataset de referencia;
  - roda KNN exato por distancia euclidiana.
- `resources/official/*`
  - espelham os recursos oficiais pequenos;
  - mantêm o repo executavel sem baixar 284 MB logo no clone.
- `config/routes.rb`
  - fixa a superficie minima em `/ready` e `/fraud-score`.
- `docker-compose.study.yml` + `ops/nginx/nginx.conf`
  - demonstram a topologia oficial com load balancer e duas APIs;
  - permanecem explicitamente fora da narrativa de submissao.

## Boundary atual

- Dentro do boundary:
  - ciclo de vida HTTP;
  - validacao do payload oficial;
  - vetorizacao exata;
  - busca vetorial exata por brute force;
  - testes de contrato;
  - lint e verificacoes de seguranca.
- Fora do boundary:
  - indexacao ANN ou banco vetorial;
  - persistencia, cache e filas;
  - benchmark com o dataset completo;
  - branch `submission` e tuning no budget oficial.

## Por que manter brute force e dataset pequeno por default

- O objetivo deste loop e travar o contrato, nao ganhar a competicao.
- O KNN exato deixa a regra auditavel por qualquer pessoa em poucos minutos.
- O dataset oficial completo cabe como estudo opcional, mas nao como baseline
  honesto dentro do budget da Rinha.

## Topologia de estudo

- `docker-compose.study.yml` sobe:
  - `load-balancer` Nginx em `9999`;
  - `api-1` e `api-2` usando o mesmo build Rails.
- A topologia ensina a restricao de `ARQUITETURA.md` sem afirmar readiness de
  competicao.
