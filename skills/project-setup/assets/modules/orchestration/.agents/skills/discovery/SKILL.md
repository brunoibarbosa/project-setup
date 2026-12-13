---
name: discovery
description: Entender um problema ou oportunidade antes de decidir o que construir. Use quando chegar um pedido novo, uma ideia ou um problema observado que ainda não tem requisito, ou quando o escopo de um trabalho não estiver claro.
---

# Descoberta

## Objetivo

Chegar a um entendimento claro do problema, de quem ele afeta, do escopo e do que fica fora dele, sem decidir
implementação.

## Quando usar

- Pedido novo do mantenedor que ainda não tem requisito.
- Problema observado em uso ou em validação.
- Trabalho em andamento cujo escopo ficou incerto.

Não use para correções dentro de uma especificação existente (trilha curta).

## Entradas

- O pedido ou o problema, nas palavras de quem trouxe.
- Visão do produto (`docs/product/vision.md`), requisitos e regras existentes, quando já houver.
- [Perfil do projeto](../../../docs/governance/project-profile.md) para stack, domínio e restrições.

## Passos

1. Reescrever o problema em uma frase, sem solução embutida.
2. Identificar quem é afetado e em que situação.
3. Levantar o que já existe no produto e nos artefatos sobre o assunto.
4. Listar restrições conhecidas: segurança, plataforma, decisões aceitas.
5. Separar fatos, hipóteses e perguntas em aberto.
6. Fazer ao mantenedor apenas as perguntas que mudam o resultado.
7. Definir escopo e fora do escopo.
8. Quando houver investigação, registrá-la como pesquisa (`RES`), com o template.

## Saídas

- Visão do produto atualizada, quando o entendimento do produto mudou.
- Pesquisa (`RES`), quando houve investigação.
- Lista de requisitos candidatos para a skill `requirements`.

## Critérios de qualidade

- Nenhum fato inventado: o que não se sabe está marcado como pergunta ou hipótese.
- O problema pode ser entendido por quem não participou da conversa.
- Escopo e fora do escopo estão explícitos.
- Nenhuma tecnologia ou implementação foi decidida aqui.
