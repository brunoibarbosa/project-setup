# Princípios de engenharia

Estes princípios orientam todas as decisões do projeto, sejam elas tomadas por pessoas ou por agentes de IA. Quando
uma regra, um processo ou um documento entrar em conflito com um princípio, o princípio prevalece e o conflito deve
ser registrado e resolvido.

## Princípios

### 1. Independência de ferramentas

Nenhuma regra, especificação ou decisão depende de uma ferramenta de IA específica. O projeto deve continuar
compreensível e executável por qualquer pessoa ou agente que leia este repositório.

**Na prática:** instruções específicas de uma ferramenta ficam em adaptadores finos, que apenas apontam para os
documentos oficiais.

### 2. Desenvolvimento guiado por especificação

A especificação é a fonte de verdade do comportamento esperado. O código implementa a especificação; quando os dois
divergem, a divergência é um defeito em um deles e deve ser resolvida explicitamente.

**Na prática:** comportamento novo começa pela especificação, ou pela atualização dela, antes do código.

### 3. Fonte única de verdade

Cada informação tem um único lugar oficial. Os demais documentos fazem referência a ele em vez de repeti-lo.

**Na prática:** um resumo é aceitável quando acompanhado do link para a fonte; uma cópia não é.

### 4. Rastreabilidade útil

Objetivos, requisitos, especificações, decisões, código e testes possuem relações explícitas onde isso agrega
verificação e contexto, sem burocracia excessiva.

**Na prática:** registrar apenas relações reais em `related:` e nos testes/commits. Uma relação forçada é pior do que
nenhuma.

### 5. Arquitetura primeiro

Decisões estruturais são investigadas e registradas antes de condicionarem a implementação.

**Na prática:** uma decisão difícil de reverter exige um ADR antes do código que depende dela.

### 6. Documentação como código

Documentação e especificações são versionadas junto com o código, revisadas como código e atualizadas no mesmo
trabalho que altera o comportamento descrito.

### 7. Documentação proporcional ao risco

A quantidade de documentação é proporcional ao risco e ao tamanho da mudança (ver as trilhas em [process.md](process.md)).
Planos de execução são temporários; o conhecimento permanente fica nas especificações, ADRs e documentos de produto.

### 8. Decisões explícitas

Decisões importantes registram contexto, alternativas consideradas, justificativa e consequências.

### 9. Qualidade desde o projeto

Qualidade, segurança, testes e critérios de aceite fazem parte da definição do trabalho, não de uma etapa posterior.

### 10. Supervisão humana

Decisões críticas passam por revisão e aprovação do mantenedor. Agentes propõem, executam e revisam; a aprovação
final é humana.

### 11. Interoperabilidade entre agentes

Agentes diferentes trabalham sobre os mesmos artefatos e convenções e conseguem continuar o trabalho uns dos outros.

### 12. Manutenibilidade

O fluxo e o código devem ser simples de entender e de evoluir. Uma estrutura nova só é criada quando há algo real para
colocar nela.

### 13. O domínio do usuário vem primeiro

<!-- kit:if safety -->
O produto pode tocar dados, serviços ou equipamentos que pertencem ao usuário. Nenhuma funcionalidade justifica
arriscar esse domínio. Toda operação irreversível é precedida de cópia ou caminho de rollback, restrita ao que
precisa mudar e conferida depois.

**Na prática:** comando ou formato desconhecido nunca é usado em ambiente real; investigação de risco responde a
uma pergunta técnica específica e é feita com aprovação do mantenedor. Ver [safety.md](safety.md).
<!-- kit:else -->
O produto protege os dados, a privacidade e o ambiente de quem o utiliza. Nenhum segredo, dado pessoal ou ação
destrutiva sem confirmação ou isolamento em testes é aceitável.
<!-- kit:endif -->

### 14. Só o que foi verificado

Um comportamento só é oferecido como pronto quando foi confirmado no ambiente em que precisa funcionar. O que ainda
não foi confirmado é tratado como pendente, nunca como pronto.

<!-- kit:if ui -->
### 15. Design antes do código

Toda mudança visual é desenhada e aprovada antes de ser implementada.
<!-- kit:endif -->
