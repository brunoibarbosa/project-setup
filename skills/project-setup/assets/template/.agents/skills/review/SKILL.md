---
name: review
description: Revisar um trabalho feito por outro autor quanto à conformidade com a especificação, aos padrões do projeto, à documentação e à segurança, produzindo um relatório com problemas localizados. Use antes de integrar qualquer entrega.
---

# Revisão

## Objetivo

Encontrar, antes da integração, o que impede o trabalho de cumprir a especificação, os padrões ou a política de
segurança, com problemas localizados e acionáveis.

## Quando usar

- Antes de integrar qualquer entrega de código ou de documentação.
- Na conferência visual de uma mudança de interface (pelo papel `designer`).
- Na revisão de segurança de mudanças que executam operação irreversível.
- Na revisão de segurança de mudanças que alteram a sequência de execução de uma operação.
- Na revisão de segurança de mudanças que adicionam um comando a um ambiente real.

## Entradas

- A diferença do trabalho e o relatório de entrega.
- Especificação, plano, ADRs e padrões aplicáveis.

## Passos

1. Confirmar que o revisor não é o autor do trabalho e identificar no relatório a versão examinada: commit, ou base
   e identificação reproduzível da diferença quando houver alterações sem commit. Se não for possível identificá-la,
   registrar a limitação.
2. Verificar se a diferença ficou dentro dos arquivos permitidos e das permissões do papel do autor.
3. Para cada critério de aceite tocado, conferir se há implementação e verificação.
4. Procurar comportamento que não está na especificação.
5. Conferir os padrões de código e de interface aplicáveis.
6. Conferir se a documentação afetada foi atualizada. Quando pertinente, examinar a aplicação das mesmas regras nos
   caminhos afetados, responsabilidades duplicadas, ordem de eventos, concorrência, falhas parciais, repetição,
   desconexão e recuperação de estado.
7. Quando a mudança executa operação irreversível: verificar a sequência de segurança, os formatos usados (apenas
   confirmados) e os caminhos de erro.
8. Registrar cada problema com local, gravidade (bloqueia, deve corrigir, sugestão) e o critério violado. Em nova
   rodada, informar o escopo efetivamente revisado e as verificações pendentes.

## Saídas

Relatório de revisão no modelo `.agents/templates/review-report.md`: resultado (aprovado, aprovado com ressalvas,
reprovado), problemas, conformidade com os critérios de aceite e resultado da revisão de segurança.

## Critérios de qualidade

- Cada problema aponta um local e um critério, não uma preferência.
- Nenhuma correção feita pelo revisor: o trabalho volta ao autor.
- Risco ao domínio do usuário sempre bloqueia, mesmo fora do escopo revisado.
