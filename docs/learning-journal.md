# Learning Journal

## Como este journal usa evidências

- Base primária:
  working tree atual, `README.md`, `Gemfile`, `Dockerfile`, `.github/workflows/ci.yml`
  e o fato explícito de que ainda não existe histórico de commits.

## O que o histórico não prova

- Não há histórico de commits para provar evolução.
- Não há implementação do desafio para provar throughput, latência ou correção.

## 1. Objetivo do projeto

O objetivo atual deste repo não é ensinar a solução da Rinha; é ensinar a
disciplina de não começar a implementação antes de entender as restrições.

Ao terminar esta leitura, o leitor deve conseguir:

- listar o que já foi preparado;
- listar o que ainda está totalmente em aberto;
- explicar por que a próxima etapa correta é arquitetura, não controller.

## 2. Como ler o repositório primeiro

1. Leia `README.md`.
2. Leia `.ruby-version`, `.tool-versions` e `Dockerfile`.
3. Leia `Gemfile` e `.github/workflows/ci.yml`.
4. Leia `config/routes.rb` e `app/controllers/application_controller.rb` para
   confirmar que a superfície da competição ainda não existe.

## 3. História disponível

- Ainda não há commits.
- O que existe é uma working tree bootstrapada localmente com Rails.
- O artefato mais importante agora é `README.md`, porque ele fixa as regras do
  desafio antes da arquitetura.

## 4. Decisões provisórias já visíveis

- Bootstrap Rails em vez de começar do zero:
  pró: tooling e CI já preparados.
  contra: pode empurrar decisões de framework cedo demais.

- Segredo local removido:
  pró: evita lixo de credencial no bootstrap.
  contra: deixa claro que a parte importante ainda nem começou.

## 5. Comandos de terminal que um specialist usaria aqui

```bash
git status --short
cat README.md
bundle exec rails routes
bin/ci
```

## 6. Próximas perguntas

- Qual boundary separa score síncrono de indexação vetorial?
- O que precisa viver no processo HTTP e o que pode virar worker?
- Rails ainda faz sentido depois de ler o enunciado inteiro?
