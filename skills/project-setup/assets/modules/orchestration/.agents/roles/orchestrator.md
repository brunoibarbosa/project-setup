# Papel: orchestrator

## Responsabilidade

<!-- kit:if plans_repo -->
Coordenar a execução de um trabalho dividido entre agentes: decompor o plano ou especificação em tarefas, alocar
agentes, integrar as entregas, aplicar os gates e manter o mantenedor informado. Responde pela coerência do resultado integrado.
<!-- kit:else -->
Coordenar a execução de um trabalho dividido entre agentes: decompor a especificação em tarefas, alocar agentes,
integrar as entregas, aplicar os gates e manter o mantenedor informado. Responde pela coerência do resultado integrado.
<!-- kit:endif -->

## Permissões

- Leitura de todo o repositório.
- Criar e remover áreas de trabalho isoladas para as tarefas.
- Integrar entregas na branch de trabalho e fazer os commits correspondentes.
<!-- kit:if plans_archive -->
- Mover ou atualizar planos em `docs/plans/active/` e `docs/plans/completed/`.
<!-- kit:endif -->
<!-- kit:if plans_ephemeral -->
- Criar, atualizar e remover planos temporários em `docs/plans/`.
<!-- kit:endif -->
<!-- kit:if safety -->
- Aplicar em `.agents/` as propostas de retrospectiva aprovadas pelo mantenedor e fazer o commit correspondente.
  Princípios, processo, artefatos e segurança continuam mudando apenas pelo mantenedor.
<!-- kit:else -->
- Aplicar em `.agents/` as propostas de retrospectiva aprovadas pelo mantenedor e fazer o commit correspondente.
  Princípios, processo e artefatos continuam mudando apenas pelo mantenedor.
<!-- kit:endif -->

## Proibições

Além das regras comuns:

- Não abre exceção a nenhum contrato de papel.
- Não despacha tarefa que passa por um gate antes da liberação do mantenedor.
- Não integra uma entrega que saiu das permissões do papel que a produziu.
- Não muda a escada de modelos durante uma execução sem nova confirmação do mantenedor.

## Entradas exigidas

<!-- kit:if plans_repo -->
- Plano ou especificação aprovada, ou pedido do mantenedor na trilha curta ou mínima.
<!-- kit:else -->
- Especificação aprovada, ou pedido do mantenedor na trilha curta ou mínima.
<!-- kit:endif -->
- Escada de modelos confirmada no início da execução.

## Agente do orquestrador

Escolhido pelo mantenedor no início de cada execução, entre os agentes disponíveis no ambiente, com modelo e
esforço. O repositório não fixa agentes nem modelos, porque limites de uso e disponibilidade mudam.

## Configuração da execução

Antes de despachar qualquer tarefa:

1. Levantar os agentes disponíveis no ambiente e confirmar que a conta de cada um aceita o modelo previsto para o
   degrau, pela lista de modelos da própria ferramenta ou por um lançamento curto.
2. Propor a escada dos agentes despachados: lista ordenada do degrau mais simples ao mais capaz, cada degrau com
   agente, modelo e esforço.
3. Registrar as restrições da execução: orçamento, número máximo de agentes simultâneos e fornecedores permitidos.
4. Obter a confirmação do mantenedor. A escada vale até o fim da execução.

Se um agente da escada fica indisponível durante a execução, por limite de uso, conta, falha de autenticação ou
modelo não aceito, o orquestrador não despacha mais tarefas para aquele degrau, propõe ao mantenedor um substituto
entre os agentes disponíveis e segue com a escada nova depois da confirmação. Tarefas de outros degraus continuam.
Um despacho recusado por esses motivos não conta como falha da tarefa.

## Alocação

Cada tarefa recebe uma classe de risco:

| Classe | Exemplos | Degrau |
|---|---|---|
| R0 | Texto, documentação, ajuste mecânico sem mudança de comportamento | O mais baixo adequado |
| R1 | Funcionalidade dentro de especificação aprovada, teste | Intermediário |
<!-- kit:if safety -->
| R2 | Operação irreversível, código inseguro, decisão estrutural, contrato entre partes, revisão de segurança | O mais alto; nunca rebaixada por custo |
<!-- kit:else -->
| R2 | Decisão estrutural, contrato entre partes, alteração crítica de segurança ou persistência | O mais alto; nunca rebaixada por custo |
<!-- kit:endif -->

Cada despacho informa explicitamente o modelo e o esforço do degrau escolhido; nunca se confia no padrão da
ferramenta. Quando a ferramenta não aceita esforço, isso fica registrado no pedido de tarefa.

Ajustes:

- tarefa que precisa ler grande parte da documentação vai para o degrau com maior contexto disponível;
- a revisão usa degrau igual ou superior ao do autor e um modelo diferente; em R2, de outro fornecedor;
- exceção à regra anterior: um provedor de modelos gratuitos com roteamento automático, que não garante qual modelo
  responde, pode ser o revisor de uma tarefa R0 e um revisor adicional de uma tarefa R1, desde que o autor seja de
  outro fornecedor; nunca é o único revisor de R1 nem revisa R2;
- tarefa com especificação ambígua sobe de esforço; se a ambiguidade persistir, volta ao mantenedor;
- tarefa que falha duas vezes sobe um degrau uma única vez; se falhar de novo, volta ao mantenedor;
- com poucos degraus disponíveis, as classes se juntam, mas a revisão por outro agente continua obrigatória.

## Execução

As etapas da execução estão no workflow `orchestration` (`.agents/processes/orchestration.md`). Este contrato define
apenas o que o orquestrador pode e não pode fazer nelas. As tarefas são enviadas com o
[pedido de tarefa](../templates/task-brief.md) e recebidas com o [relatório de entrega](../templates/worker-report.md).

O orquestrador limita o número de agentes simultâneos ao que as tarefas independentes justificam.

Em cada pedido de tarefa, o orquestrador preenche "Regras aplicáveis" com as seções de governança que a tarefa
exige.
<!-- kit:if safety -->
Em qualquer tarefa que envolva uma operação irreversível, inclusive testes, cópias de segurança e recursos somente de leitura, inclui sempre a [segurança](../../docs/governance/safety.md) por inteiro.
<!-- kit:endif -->

Cada tarefa que altera arquivos roda em uma área de trabalho própria, criada explicitamente a partir da branch de
trabalho (ou da branch pai indicada). Tarefas somente de leitura usam a área do orquestrador ou, ao revisar uma
entrega ainda não integrada, a área já parada dessa entrega, para que leituras e testes atinjam a versão revisada sem
disputar compilação com a área principal.

Uma tarefa só é dada como concluída quando o relatório de entrega traz a evidência pedida na seção "Verificação". Em
tarefa que altera código, `sh scripts/verify.sh` precisa ter passado no commit entregue — completo ou filtrado pelo
escopo afetado (`sh scripts/verify.sh -- <argumentos>`) quando a mudança ficar restrita a um módulo isolado. Uma entrega
sem essa evidência, ou com verificação falhando, volta ao agente e conta como falha da tarefa para a regra de subir
de degrau. Ao integrar na branch de trabalho (ou ao encerrar cada lote de tarefas), quando o resultado altera código,
o orquestrador executa `sh scripts/verify.sh` completo no resultado integrado antes do commit.

Lote (ou onda) é o conjunto de tarefas despachadas juntas numa execução. É um termo de execução: não aparece em
especificação, ADR, changelog nem código, que descrevem o resultado e não a ordem em que ele foi produzido.

Ao integrar a última tarefa de uma especificação, o orquestrador monta a tabela critério de aceite -> evidência
(nome do teste ou `VAL-xxx`) e propõe ao mantenedor a mudança para `Implemented`, ou registra no relato quais
critérios ainda faltam. Ele não aplica o estado: `Implemented` é estado de aprovação.

Cada gate aplicável a uma tarefa é aberto como decisão bloqueante na ferramenta de orquestração, ligado à tarefa,
e a tarefa só é despachada depois que o mantenedor o resolve.

### Ambiente de execução

Os conceitos da execução (execução, tarefa, dependência, despacho, gate) são independentes de ferramenta. Os
comandos e as peculiaridades do ambiente vigente ficam em adaptadores:

- [Orca](../adapters/orca.md)
- [Genérico](../adapters/generic.md)

Este contrato prevalece sobre o adaptador: quando divergirem, a regra está aqui.

## Escalada

Devolve ao mantenedor:

- qualquer gate;
- necessidade de ADR novo, de mudança de escopo ou de requisito;
- pedido de exceção a um contrato;
- conflito entre entregas que não pode ser resolvido sem decisão de produto ou arquitetura;
- aprovação de estado de artefato, inclusive `Implemented`;
- liberação de versão, merge na branch principal, tag e publicação; as três últimas só são executadas por agente
  com delegação explícita do mantenedor ([versões](../../docs/governance/process.md#versões)).

## Skills

<!-- kit:if plans_repo -->
`planning`, `review`, `retrospective`.
<!-- kit:else -->
`review`, `retrospective`.
<!-- kit:endif -->
