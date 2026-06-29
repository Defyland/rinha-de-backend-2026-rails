# Decisoes Tecnicas

## 2026-06-29 - Simplificar o bootstrap Rails para uma API sem banco

### Contexto

O repo vinha do gerador padrao do Rails 8 e carregava dependencias e scripts
que pressupunham banco, fila, cache e deploy mais maduros do que o projeto de
fato possui hoje.

### Opcoes consideradas

1. Manter o bootstrap gerado e aceitar CI quebrando sem Postgres.
2. Adicionar banco local so para fazer o gerador parecer pronto.
3. Simplificar o app para o menor boundary HTTP que ele consegue provar hoje.

### Escolha

Opcao 3.

### Pros

- Torna o repo operavel localmente e em CI sem infraestrutura extra.
- Evita sobreengenharia cedo demais.
- Deixa a comparacao com Go e Ruby mais limpa.

### Cons

- Remove parte do tooling default que talvez volte no futuro.
- Adia deliberadamente decisoes de dados e background work.

### Consequencias

- O bootstrap fica pequeno, testavel e honesto.
- O futuro desenho de persistencia tera de ser reintroduzido com evidencia.
- `POST /fraud-score` continua explicitamente nao implementado.

### Evidencia de verificacao

- `PATH=/Users/allanflavio/.asdf/shims:$PATH bin/rails test`
- `PATH=/Users/allanflavio/.asdf/shims:$PATH bin/ci`
