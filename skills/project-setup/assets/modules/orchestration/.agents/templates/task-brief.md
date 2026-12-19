# Pedido de tarefa

<!-- Enviado pelo orquestrador a um agente. Curto: as regras estão no contrato do papel, não aqui. -->

| Campo | Valor |
|---|---|
<!-- kit:if plans_repo -->
| Tarefa | `PLAN-000/T0` — <título> |
<!-- kit:else -->
| Tarefa | `SPEC-000/T0` — <título> |
<!-- kit:endif -->
<!-- kit:if ui -->
| Papel | <product / designer / architect / engineer / reviewer> (ver `.agents/roles/<papel>.md`) |
<!-- kit:else -->
| Papel | <product / architect / engineer / reviewer> (ver `.agents/roles/<papel>.md`) |
<!-- kit:endif -->
| Autor revisado | <em tarefa de revisão: agente, modelo, esforço e fornecedor do autor e a versão a revisar; nas demais, "não se aplica"> |
| Classe | <R0 / R1 / R2> |
| Degrau | <agente, modelo e esforço> — <motivo da escolha em uma linha> |
| Base | <branch e commit de partida> |
| Trilha | <nome da trilha> — <justificativa da escolha> |
| Gates aplicáveis | <quais gates se aplicam e por que> |
| Dúvidas impeditivas | <quais dúvidas bloqueiam o início, ou "nenhuma"> |

## Objetivo

<!-- O que precisa estar verdadeiro ao final, em uma ou duas frases. -->

## Referências

<!-- kit:if ui -->
<!-- Artefatos que a tarefa cumpre: especificação, critérios de aceite, ADRs, design aprovado. -->
<!-- kit:else -->
<!-- Artefatos que a tarefa cumpre: especificação, critérios de aceite, ADRs. -->
<!-- kit:endif -->

-

## Regras aplicáveis

<!-- kit:if safety -->
<!-- Seções de princípios, processo, artefatos e segurança que o agente deve ler para esta tarefa, com link para cada
uma. Em qualquer tarefa que envolva operação irreversível, inclusive testes, cópias de segurança e recursos somente
de leitura, a política de segurança entra sempre, inteira. Em tarefa R2, o revisor lê os documentos completos. -->
<!-- kit:else -->
<!-- Seções de princípios, processo e artefatos que o agente deve ler para esta tarefa, com link para cada uma.
Em tarefa R2, o revisor lê os documentos completos. -->
<!-- kit:endif -->

- `docs/governance/artifacts.md`, seção Catálogo (locais dos artefatos), sempre.
-

## Arquivos permitidos

<!-- Sempre dentro das permissões do papel. Qualquer arquivo fora desta lista exige escalada. -->

-

## Critérios de pronto

<!-- Específicos desta tarefa, além da Definition of Done. Quando pertinente, inclua casos-limite e comportamento
existente que deve ser preservado, sem acrescentar requisitos à especificação. -->

-

## Verificação e dependências

<!-- Quando pertinente, indique como verificar a entrega, inclusive comandos, e as entregas ou contratos dos quais
ela depende. Registre limitações de execução conhecidas. Rascunhos temporários de relatório ficam fora do
repositório. -->

## Fora do escopo

-
