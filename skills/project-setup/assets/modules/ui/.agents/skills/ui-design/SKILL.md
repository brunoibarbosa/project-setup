---
name: ui-design
description: Desenhar telas, componentes e textos visíveis antes da implementação e conferir a implementação contra o design aprovado. Use em qualquer mudança visual (tela, layout, componente, ícone, cor ou texto da interface).
---

# Design de interface

## Objetivo

Produzir um design aprovável que atenda ao requisito e aos padrões de interface, e garantir que a implementação
corresponda a ele.

## Quando usar

- Qualquer mudança visual, antes de qualquer código.
- Conferência visual depois que a mudança foi implementada.

## Entradas

- Requisito ou especificação que motiva a mudança.
- [Padrões de interface](../../../docs/governance/ui-standards.md).
- Design vigente das telas afetadas.

## Passos

### Desenho

1. Entender o que o usuário precisa conseguir fazer na tela e o que o requisito exige.
2. Partir dos componentes e padrões existentes; criar um componente novo apenas quando nenhum existente servir.
3. Cobrir os estados relevantes: normal, vazio, carregando, erro, desabilitado e somente leitura. Conferir espaço
   disponível, textos longos, redimensionamento e combinações de elementos opcionais quando aplicáveis.
4. Escrever os textos visíveis seguindo os padrões de interface e preencher o formato mínimo da seção **Interface** da
   especificação (estrutura e layout, tabela de estados visíveis, textos visíveis principais e referência externa opcional).
<!-- kit:if orchestration -->
5. Verificar com o papel `architect` qualquer dúvida sobre o que a tecnologia de interface consegue desenhar.
6. Apresentar o design ao mantenedor. Não versionar peças ou imagens de design no repositório; a aprovação é
   registrada pelo mantenedor, com data, na seção **Interface** da especificação; o designer nunca a registra.
<!-- kit:else -->
5. Verificar qualquer dúvida sobre o que a tecnologia de interface suporta na arquitetura do projeto.
6. Apresentar o design ao mantenedor. Não versionar peças ou imagens de design no repositório; a aprovação é
   registrada pelo mantenedor, com data, na seção **Interface** da especificação.
<!-- kit:endif -->

### Conferência

1. Obter capturas ou inspeções da implementação, conforme a estratégia de testes.
2. Comparar com o design aprovado, estado por estado.
3. Listar cada divergência com local e o que era esperado.

## Saídas

- Seção **Interface** da especificação preenchida no formato mínimo (estrutura e layout, estados visíveis, textos principais e referência externa opcional).
- Design pronto para a aprovação do mantenedor.
- Relatório de conferência visual.

## Critérios de qualidade

- Nenhuma implementação começa antes da aprovação do design.
- O registro na seção **Interface** detalha layout, estados visíveis e textos principais (sem aprovação em frase genérica).
- Todos os estados relevantes foram desenhados.
- Os textos seguem os padrões de interface.
- A conferência compara contra o design aprovado, não contra preferência pessoal.
