# rinha-de-backend-2026-rails

Bootstrap Ruby on Rails para a Rinha de Backend 2026.

Referencia oficial: [zanfranceschi/rinha-de-backend-2026](https://github.com/zanfranceschi/rinha-de-backend-2026)

## O que este repositorio ja prova

- Sobe um app Rails API-only sem depender de banco de dados.
- Expoe `GET /ready` com JSON e `POST /fraud-score` como placeholder explicito
  com `501 Not Implemented`.
- Tem teste de integracao do contrato bootstrap.
- Tem `bin/ci` e GitHub Actions para testes, lint e verificacoes de seguranca.
- Tem Dockerfile simples e honesto para subir a superficie atual em `9999`.

## O que este repositorio ainda nao prova

- Nenhuma regra de fraude real.
- Nenhuma indexacao vetorial, cache ou worker de competicao.
- Nenhum `docker-compose.yml` de submissao.
- Nenhuma topologia final com load balancer, duas instancias e tuning de
  memoria/CPU.

## Como rodar em 5 minutos

```bash
PATH=/Users/allanflavio/.asdf/shims:$PATH bundle install
PATH=/Users/allanflavio/.asdf/shims:$PATH bin/rails server -b 0.0.0.0 -p 9999
curl http://localhost:9999/ready
curl -i -X POST http://localhost:9999/fraud-score
PATH=/Users/allanflavio/.asdf/shims:$PATH bin/ci
```

## Como avaliar rapido

1. Leia [docs/competition-constraints.md](docs/competition-constraints.md).
2. Leia [docs/architecture.md](docs/architecture.md).
3. Rode `PATH=/Users/allanflavio/.asdf/shims:$PATH bin/rails test`.
4. Confirme que `POST /fraud-score` responde `501` sem fingir prontidao.

## Estrutura atual

- `app/controllers/ready_controller.rb`: readiness do bootstrap.
- `app/controllers/fraud_scores_controller.rb`: placeholder honesto do endpoint
  principal.
- `test/integration/bootstrap_contract_test.rb`: prova executavel do contrato.
- `bin/ci`: entrada unica de verificacao local.

Tradeoffs e decisoes vivem em [docs/architecture.md](docs/architecture.md) e
[docs/decisions.md](docs/decisions.md).

## Limites conhecidos

- Este repo ainda nao esta pronto para submissao.
- O endpoint `POST /fraud-score` continua sem contrato real de request/response
  da competicao.
- O app foi simplificado para nao depender de banco antes da hora; a estrategia
  definitiva de persistencia e filas continua em aberto.
