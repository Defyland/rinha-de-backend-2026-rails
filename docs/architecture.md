# Arquitetura Atual

## Objetivo

Este repo ainda nao tenta resolver fraude. O objetivo atual e oferecer um
bootstrap Rails que:

- sobe uma superficie HTTP minima;
- consegue ser verificado localmente sem banco externo;
- deixa explicito o que falta para virar um candidato de competicao.

## Componentes

- `app/controllers/ready_controller.rb`
  - readiness do bootstrap;
  - retorna `200` com JSON simples.
- `app/controllers/fraud_scores_controller.rb`
  - registra o principal gap do projeto;
  - retorna `501` de forma explicita.
- `config/routes.rb`
  - fixa a superficie minima em `/ready` e `/fraud-score`.
- `test/integration/bootstrap_contract_test.rb`
  - prova que o contrato atual esta de pe.

## Boundary atual

- Dentro do boundary:
  - ciclo de vida HTTP;
  - testes de contrato bootstrap;
  - lint e verificacoes de seguranca.
- Fora do boundary:
  - persistencia;
  - embeddings e busca vetorial;
  - filas, cache e fanout da topologia final;
  - benchmark e submissao.

## Por que remover dependencia de banco agora

- O repo ainda nao tem modelo de dados defensavel.
- Obrigar Postgres neste ponto faria o bootstrap parecer mais maduro do que e.
- Sem banco, `bin/ci` e `bin/rails test` viram provas locais honestas.
