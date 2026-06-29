# Restricoes Oficiais Registradas

Ultima verificacao manual desta nota: 2026-06-29.

Fonte primaria: [repositorio oficial da Rinha de Backend 2026](https://github.com/zanfranceschi/rinha-de-backend-2026).

## Restricoes confirmadas

- A edicao 2026 esta oficialmente encerrada.
- A API esperada pela competicao expunha `GET /ready` e `POST /fraud-score`.
- O payload de `POST /fraud-score` precisava ser vetorizar em 14 dimensoes.
- A busca considerava os 5 vizinhos mais proximos.
- `fraud_score` era definido como `fraudes / 5`.
- `approved` precisava ser `fraud_score < 0.6`.
- Os indices 5 e 6 usam `-1` quando `last_transaction` e `null`.
- O MCC usa risco padrao `0.5` quando nao existir em `mcc_risk.json`.
- A solucao final exigia load balancer e duas instancias da API.
- A submissao deveria usar `docker-compose.yml` na raiz.
- A rede exigida era `bridge`.
- As imagens precisavam ser `linux/amd64`.
- O limite agregado da solucao era `1 CPU` e `350 MB`.
- O dataset oficial tinha tres arquivos:
  `references.json.gz`, `mcc_risk.json` e `normalization.json`.

## O que isso significa para este estudo Rails

- Faz sentido manter um app HTTP rodando em `9999`.
- Faz sentido implementar a vetorizacao oficial mesmo sem perseguir score.
- Faz sentido ter uma compose de estudo com load balancer e duas APIs.
- Nao faz sentido vender brute force em Ruby como solucao pronta para submissao.
- O proximo loop precisa provar limites de memoria/latencia ou introduzir uma
  estrategia de indexacao realmente defensavel.
