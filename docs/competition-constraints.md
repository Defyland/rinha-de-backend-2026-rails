# Restricoes Oficiais Registradas

Ultima verificacao manual desta nota: 2026-06-29.

Fonte primaria: [repositorio oficial da Rinha de Backend 2026](https://github.com/zanfranceschi/rinha-de-backend-2026).

## Restricoes confirmadas

- A edicao 2026 esta oficialmente encerrada.
- A API esperada pela competicao expunha `GET /ready` e `POST /fraud-score`.
- A solucao final exigia load balancer e duas instancias da API.
- A submissao deveria usar `docker-compose.yml` na raiz.
- A rede exigida era `bridge`.
- As imagens precisavam ser `linux/amd64`.
- O limite agregado da solucao era `1 CPU` e `350 MB`.

## O que isso significa para este bootstrap

- Faz sentido manter um app HTTP rodando em `9999`.
- Nao faz sentido fingir persistencia, vetor ou tuning final antes do contrato.
- O proximo loop precisa escolher boundaries de score, vetores e topologia.
