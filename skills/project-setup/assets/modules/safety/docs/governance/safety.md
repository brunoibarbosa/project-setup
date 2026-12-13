# Política de segurança para operações irreversíveis

O projeto pode ler e alterar dados, serviços ou equipamentos que pertencem ao usuário e estão em uso. Esta política
define o que pode ser executado em ambiente real, como uma operação irreversível acontece e como experimentos são
feitos sem risco. Ela se aplica ao produto, ao desenvolvimento e a qualquer ferramenta auxiliar.

Esta política tem precedência sobre prazos, funcionalidades e conveniência. Na dúvida, não execute.

## Definições

- **Operação irreversível:** qualquer ação que não pode ser desfeita com segurança em caso de falha, ou que altera
  estado fora do controle do projeto. Exemplos: gravar em hardware, escrever em banco de produção, aplicar migração,
  excluir dados, enviar mensagem ou cobrança a terceiros.
- **Confirmado:** executado e conferido no ambiente real, na versão e na configuração que o produto vai encontrar,
  com o experimento registrado em pesquisa (`RES`).
- **Documentado:** descrito em fonte pública confiável (documentação oficial, especificação do padrão, projeto aberto
  amplamente usado). Serve para planejar um experimento; não é usado pelo produto até ser confirmado.
- **Observado:** visto em leitura ou em execução passiva, sem confirmação. Serve apenas de registro; não é usado pelo
  produto.

## Regras fundamentais

1. **Nenhum comando, formato ou caminho desconhecido é usado em ambiente real.**
2. **O estado original é preservado** sempre que a operação puder alterá-lo.
3. **Não há teste aleatório.** Cada experimento responde a uma pergunta técnica específica, escrita antes de começar.
4. **Funcionalidade sem mecanismo descoberto não é improvisada.** A interface pode ser implementada, e a integração
   pendente fica isolada até o mecanismo ser confirmado.

## O que pode ser executado

| Origem do formato | Uso permitido |
|---|---|
| **Confirmado** no ambiente real, por experimento registrado | Pode ser usado pelo produto |
| **Documentado** em fonte pública confiável | Apenas como base para planejar um experimento; não é usado pelo produto até ser confirmado |
| **Observado** em leitura, sem confirmação | Apenas registro; não é executado |

- **Confirmado** significa executado e conferido de volta com o resultado esperado, na versão e na configuração
  conferidas, com o experimento registrado como pesquisa.
- Operações de leitura também precisam ser conhecidas: só se executa uma consulta cujo formato está confirmado como
  sem efeito sobre o estado.
- Código de outros projetos serve somente para estudo. O comportamento é reimplementado; o código não é copiado.

## Nunca

- Atualizar, alterar ou regravar firmware de equipamento sem confirmação e sem o gate.
- Trocar identificadores de fabricante, produto, série ou conta sem confirmação.
- Usar comandos de fábrica, calibração, recuperação ou modo de atualização sem confirmação.
- Executar código de atualização de terceiros.
- Operar em ambiente que não foi conferido com o mantenedor.
- Repetir a operação em laço ou sem limite de tentativas.

## Antes de executar

Uma operação só começa quando todas as condições abaixo são verdadeiras:

1. **Identidade conferida:** o ambiente é o conferido, identificado por versão, modelo, instância, conta ou
   combinação equivalente.
2. **Estrutura conferida:** quando o sistema permite saber a versão, o esquema ou as capacidades, o que ele informa é
   igual ao que foi conferido. Se for diferente, nada é executado e o usuário é informado.
3. **Canal exclusivo:** nenhuma outra operação no mesmo recurso está em andamento. Consultas periódicas e escutas
   ficam suspensas até o fim. Se outro programa estiver usando o recurso, nada é enviado.
4. **Dados válidos:** o estado desejado foi validado contra os limites e as regras do domínio. Isso vale também para
   dados vindos de arquivo, cuja integridade e versão são conferidas antes.
5. **Rollback pronto:** a cópia de segurança ou o caminho de desfazer foi gravado e conferido. Se não puder ser
   gravado, a operação é cancelada antes de qualquer escrita.

## Como uma operação acontece

1. **Ler** o estado atual.
2. **Guardar uma cópia de segurança** do estado lido, em local durável. Se a cópia não puder ser gravada e conferida,
   a operação é cancelada.
3. **Calcular a diferença** entre o estado atual e o desejado; executar somente o que muda.
4. **Executar.**
5. **Ler de volta e conferir** o que foi feito.
6. Se a conferência falhar: **restaurar o estado original** a partir da cópia, conferir de novo e avisar o usuário.
7. Se a restauração também falhar ou o recurso for desconectado no meio: parar, manter a cópia de segurança,
   informar ao usuário o estado conhecido e como restaurá-lo depois. Não há novas tentativas automáticas em
   sequência.

Uma operação que não pode ser conferida não é feita.

Quando o estado mudou desde a última leitura conhecida (por exemplo, por outro programa ou pelo próprio usuário), o
estado atual passa a ser a referência. A mudança nunca é desfeita silenciosamente.

## Frequência

- Operações acontecem por ação explícita do usuário, nunca a cada movimento de um controle da tela.
- Cada operação tem um número limitado de tentativas; não há repetição contínua nem execução em laço.

## Recursos sem mecanismo confirmado

Um recurso que o ambiente possui, mas cuja escrita não foi confirmada, aparece apenas para leitura. Nenhum valor é
deduzido ou testado por tentativa.

## Experimentos em ambiente real

Experimentos acontecem apenas pelo gate de operação irreversível definido em [process.md](process.md#gates):

1. A pergunta técnica é escrita antes, junto com o que se espera observar.
2. O mantenedor é avisado do que vai mudar e libera o experimento.
3. Cada execução faz uma única operação reversível, seguindo as seções "Antes de executar" e "Como uma operação
   acontece", com um caminho de desfazer.
4. Ao final, o ambiente volta ao estado anterior, conferido.
5. O resultado é registrado como pesquisa, mesmo quando a resposta é negativa.

Se o ambiente estiver em uso, a mudança de comportamento perceptível é anunciada antes. Se estiver em repouso,
pede-se ao mantenedor que o prepare; nada é forçado.

## Testes

Testes automatizados nunca se comunicam com ambiente real, dados reais ou serviços de produção. Use sistemas
simulados, gravações e estados em memória. Como isso é garantido está na
[estratégia de testes](../quality/test-strategy.md).

## Revisão

Toda mudança que executa operação irreversível, altera a sequência de execução ou adiciona um comando a um ambiente
real passa por revisão de segurança feita por um contribuidor diferente do autor, antes da integração.

## Exemplos

| Domínio | Operação irreversível | Salvaguardas esperadas |
|---|---|---|
| Hardware | Gravar configuração em memória não volátil | Ler antes, copiar, gravar só a diferença, reler e restaurar |
| Banco de dados | Migração de esquema ou exclusão em massa | Cópia verificada, transação, janela de execução e rollback ensaiado |
| Serviço externo | Enviar mensagem, cobrança ou publicação | Confirmação do destinatário, limite de tentativas e registro do que foi enviado |
| Arquivos do usuário | Sobrescrever ou remover | Cópia, confirmação e caminho de restauração |
