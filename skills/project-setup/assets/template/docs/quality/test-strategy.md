# Estratégia de testes

O projeto é desenvolvido e testado em um computador em uso, com sistemas externos reais disponíveis. Por isso os
testes têm duas obrigações além de verificar o comportamento: **não atrapalhar quem está usando o computador** e
**não arriscar o domínio do usuário** ([safety](../governance/safety.md)). Comandos e stack estão no
[perfil do projeto](../governance/project-profile.md).

## Níveis

| Nível | O que verifica | Como |
|---|---|---|
| Unidade | Regras, modelos, formatos e cálculos | Teste primeiro, com dados de referência |
| Contrato | Que toda implementação de uma interface se comporta igual | Uma mesma bateria aplicada a cada implementação |
| Integração | Sequências completas entre partes do sistema | Sistemas simulados que repetem conversas reais gravadas |
| Adaptadores | Chamadas ao sistema, à rede ou a serviços externos | Testes de integração quando possível; validação manual registrada quando não |
| Interface | Telas, estados e textos | Janela fora da área visível, capturas conferidas contra o design aprovado |
| Validação | Critérios de aceite no ambiente real | Relatório de validação (`VAL`), pelo gate de operação irreversível |

## Dados de referência

- Conversas reais, respostas de serviço, arquivos exportados e estados observados são guardados como dados de
  referência junto aos testes.
- Os dados de referência são fixos: nunca são gerados novamente a partir do código que verificam. Uma mudança neles
  exige nova captura e o motivo registrado.
- Dados gravados não podem conter informação pessoal do usuário.
- Casos sintéticos derivados da especificação ficam separados dos dados gravados.

## Sistemas externos simulados

- Um sistema simulado responde com base em uma conversa gravada ou em um estado de memória.
- Um sistema simulado nunca repassa nada a um ambiente real.
- Uma operação pedida durante um teste com simulação altera apenas o estado simulado.
- Toda implementação de uma mesma interface entra na mesma bateria de contrato.

## Interface sem atrapalhar

- A janela de teste abre fora da área visível e sem tomar o foco.
- Em modo de teste não há ícone na área de notificação, atalhos globais nem ganchos de teclado e mouse.
- Cliques e capturas são feitos pelo próprio aplicativo; o cursor do usuário nunca é movido e nenhum clique real é
  enviado.
- Testes que salvam dados usam uma pasta temporária no lugar da pasta do usuário.
- Os testes limpam o que criam: toda pasta ou arquivo temporário é removido ao fim do teste, inclusive quando ele
  falha.
- Compilar não é verificar: a captura é conferida antes de se considerar a tela pronta.

## Ambiente real

- Diagnóstico em ambiente real é feito por ferramenta de console, somente leitura.
- Qualquer escrita em ambiente real durante desenvolvimento ou teste é um experimento e segue a seção
  [Experimentos em ambiente real](../governance/safety.md#experimentos-em-ambiente-real).
- Testes automatizados nunca se comunicam com ambiente real, dados reais ou serviços de produção.

## Rastreabilidade

- Testes de aceite citam o critério que verificam, no formato `SPEC-xxx AC-n`.
- Uma especificação só passa a `Implemented` quando cada critério de aceite tem um teste ou uma validação registrada.

## Execução

A suíte inteira roda com o comando de testes do [perfil do projeto](../governance/project-profile.md), sem ambiente
real conectado e sem interação, e faz parte da Definition of Done.
