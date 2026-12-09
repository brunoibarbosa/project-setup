# Padrões de código

Regras para todo o código do projeto. As decisões estruturais por trás delas estão nos ADRs; aqui fica como
aplicá-las no dia a dia. A estratégia de testes está em [test-strategy.md](../quality/test-strategy.md). Stack,
comandos e ferramentas estão no [perfil do projeto](project-profile.md).

## Idioma

- Nomes, comentários e mensagens de log em inglês.
- Textos visíveis ao usuário no idioma definido no [perfil do projeto](project-profile.md).

## Arquitetura

- Dependências apontam em uma direção: o núcleo não depende da interface nem dos adaptadores externos.
- As portas para o mundo externo são interfaces definidas no núcleo; as implementações reais ficam nos adaptadores.
- O aplicativo apenas compõe: liga a interface ao núcleo e aos adaptadores. Decisões de domínio pertencem ao núcleo.
- **Núcleo funcional, casca imperativa:** o núcleo calcula (estado, diferença, plano de ação, resultado da
  conferência); a entrada e a saída ficam nos adaptadores.
- Comunicação com sistemas externos nunca acontece na thread da interface.
- Uma integração nova entra como implementação nova das interfaces existentes, sem mudar o aplicativo.

## Design de tipos

- **SOLID, adaptado à linguagem:** interfaces pequenas e com uma responsabilidade; quem precisa de menos recebe uma
  interface menor; dependências por abstrações, não por tipos concretos dos adaptadores.
- **Estados inválidos não representáveis:** valores com limites são tipos próprios que só podem ser construídos
  dentro dos limites. Um valor inválido não chega à montagem de uma operação.
- Erros e estados são explícitos no tipo, não em comentários nem em variáveis globais.
- Herança simulada, objetos "faz-tudo" e padrões de projeto sem necessidade concreta não são usados.

## Erros

- Funções que podem falhar retornam um erro tipado do domínio, com contexto suficiente para diagnosticar.
- Nenhum erro é ignorado silenciosamente; se não pode ser tratado, sobe com contexto.
- Sem `unwrap`/`expect`/`panic` como forma de tratamento de erro em código de produção. Uma exceção só é aceita em
  invariante comprovada, com a mensagem explicando por quê.
- Mensagens de erro dizem o que aconteceu e o que fazer.

## Código inseguro

- Se a linguagem permitir código inseguro, ele é proibido no núcleo e só existe onde não há alternativa.
- Cada bloco inseguro tem um comentário explicando por que as condições estão garantidas.
- Blocos inseguros são pequenos e ficam atrás de uma função segura.
- Se a linguagem não tem código inseguro, esta seção é removida.

## Documentação

- Todo item público tem comentário de documentação.
- Comentários explicam o porquê; o código diz o quê.
- Formatos de arquivo, protocolos e contratos citam, no comentário, o documento onde estão descritos.
- Um `TODO` registra o motivo e o identificador do trabalho que o resolve, quando houver.

## Testes

- Lógica e contratos são escritos com o teste primeiro, usando dados gravados e sistemas simulados.
- Adaptadores externos e interface são testados junto com o código, por testes de integração, capturas e validação
  manual.
- Toda implementação de uma mesma interface passa pela mesma bateria de testes de contrato.
- Dados de referência gravados nunca são gerados novamente a partir do código que verificam.

## Formatação e lint

- O formatter do projeto é obrigatório; a configuração fica versionada.
- O lint não pode ter avisos.
- Um `allow` de lint só é aceito com um comentário que justifique a exceção.
- Comandos exatos no [perfil do projeto](project-profile.md).

## Dependências

- Uma dependência nova precisa de motivo e é avaliada por tamanho, manutenção, licença e segurança.
- Uma dependência só é declarada quando passa a ser usada.
- Lints e configurações comuns ficam em um único lugar; os específicos ficam junto do código que os justifica.
- Toda dependência incorporada ao artefato distribuído aparece no aviso de terceiros do projeto, quando houver.

## Segurança

- Nenhum segredo, credencial, token ou dado pessoal é versionado ou escrito em log.
- Toda entrada externa é validada antes de ser usada em uma operação.
- Operações irreversíveis seguem a [política de segurança](safety.md).
- Dados reais do usuário nunca são usados em teste; use fixtures sintéticas ou uma pasta temporária.

## Verificações

Antes de cada commit que toca código, formatação e lint; antes de entregar ou integrar, também os testes:

```
scripts/verify.sh
```

Modos:

- `scripts/verify.sh`: verificação completa, antes de integrar;
- `scripts/verify.sh -- <argumentos>`: formatação, lint e testes focados;
- `scripts/verify.sh --staged`: formatação e lint, usado pelo hook.

O hook `.githooks/pre-commit` é ativado uma vez por clone, e vale também para as worktrees do clone:

```
git config core.hooksPath .githooks
```

O hook verifica a árvore de trabalho, não apenas o que foi preparado para o commit. Nunca se contorna o hook com
`--no-verify`; uma falha é corrigida ou relatada.

Fazem parte da Definition of Done de [process.md](process.md).

## Versionamento

- Versionamento semântico. A versão muda apenas pelo workflow de versão.
- O histórico de mudanças segue o formato Keep a Changelog.
