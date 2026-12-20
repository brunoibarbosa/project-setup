# Estratégia de testes

<!-- kit:if safety -->
Os testes têm duas obrigações além de verificar o comportamento: **serem isolados e repetíveis** e **nunca arriscarem
o domínio ou o ambiente real do usuário** ([safety](../governance/safety.md)). Comandos e stack estão no
[perfil do projeto](../governance/project-profile.md).
<!-- kit:else -->
Os testes verificam o comportamento esperado de forma isolada, determinística e segura, sem depender de dados reais
ou serviços externos em produção. Comandos e stack estão no [perfil do projeto](../governance/project-profile.md).
<!-- kit:endif -->

## Níveis

| Nível | O que verifica | Como |
|---|---|---|
| Unidade | Regras, modelos, formatos e cálculos | Teste primeiro, com fixtures e dados de referência |
| Contrato | Que toda implementação de uma interface se comporta igual | Uma mesma bateria aplicada a cada implementação |
| Integração | Sequências completas entre partes do sistema | Dublês, mocks ou sistemas simulados em memória/local |
| Adaptadores | Chamadas ao sistema, armazenamento, rede ou serviços externos | Testes de integração com ambiente isolado ou simulado |
<!-- kit:if ui -->
| Interface | Telas, componentes, estados, acessibilidade e textos | Testes automatizados de UI, snapshots ou conferência visual |
<!-- kit:endif -->
<!-- kit:if safety -->
| Verificação registrada | Critérios de aceite não automatizáveis | Relatório de verificação (`VAL`, `type: manual`) |
| Validação em ambiente real | Critérios de aceite no ambiente real | `VAL` com `type: real-environment`, pelo gate de operação irreversível |
<!-- kit:else -->
| Verificação registrada | Critérios de aceite não automatizáveis | Relatório de verificação (`VAL`, `type: manual` ou `real-environment`) |
<!-- kit:endif -->

## Camadas deste projeto

<!-- Preenchida na configuração e mantida a cada camada nova: uma linha por camada real, com o comando exato, o
ambiente necessário (containers, simuladores, serviços locais), o tempo esperado e se roda no CI e em qual job.
Camadas lentas ou de integração que estouram o tempo do job ficam em job separado, com limite explícito. -->

| Camada | Comando | Ambiente | Tempo esperado | CI |
|---|---|---|---|---|
| | | | | |

## Dados de referência e fixtures

- Respostas de serviço, payloads, arquivos exportados e estados observados podem ser guardados como fixtures junto aos testes.
- Dados de referência são fixos: nunca são gerados novamente a partir do código que verificam. Uma mudança exige atualização explícita e motivo registrado.
- Fixtures nunca podem conter informação pessoal, credenciais ou dados reais de produção.
- Casos sintéticos derivados da especificação ficam separados de capturas reais anonimizadas.

## Sistemas externos simulados e isolamento

- Sistemas externos durante testes são substituídos por dublês locais, gravações ou estado em memória.
- Testes que gravam arquivos usam diretórios temporários isolados e limpam os artefatos criados ao final (inclusive em falhas).
- Toda implementação de uma mesma interface passa pela mesma bateria de testes de contrato.

<!-- kit:if ui -->
## Interface

- Testes de interface verificam estados relevantes (carregando, vazio, erro, desabilitado, sucesso) e textos esperados.
- Em aplicações desktop ou interativas locais, testes não devem sequestrar foco, cursor ou periféricos do usuário.
<!-- kit:endif -->

<!-- kit:if safety -->
## Ambiente real

- Diagnóstico em ambiente real é feito preferencialmente em modo somente leitura.
- Qualquer escrita em ambiente real durante desenvolvimento ou teste é um experimento e segue a seção
  [Experimentos em ambiente real](../governance/safety.md#experimentos-em-ambiente-real).
- Testes automatizados nunca se comunicam com ambiente real, dados reais ou serviços de produção.
<!-- kit:endif -->

## Rastreabilidade

- Testes de aceite citam o critério que verificam, no formato `SPEC-xxx AC-n`.
- Uma especificação só passa a `Implemented` quando cada critério de aceite tem um teste automatizado ou um relatório de verificação (`VAL`) no repositório. Relatórios de entrega e de revisão não servem de evidência, porque ficam fora do repositório.

## Execução

A suíte inteira roda com `sh scripts/verify.sh` (comandos definidos em `scripts/verify.conf`), sem ambiente real
conectado e sem interação, e faz parte da Definition of Done.
