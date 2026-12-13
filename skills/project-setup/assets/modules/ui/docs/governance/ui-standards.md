# Padrões de interface

Regras de apresentação comuns a todas as telas do projeto. Toda mudança visual segue o gate de mudança visual de
[process.md](process.md#gates): o design é aprovado antes do código. Stack e tecnologia de interface estão no
[perfil do projeto](project-profile.md).

## Princípios

- Uma tela ou componente já aprovado é reaproveitado antes de se criar um novo.
- Cada recurso aparece com o nome, uma descrição em linguagem simples e o controle.
- O que a tela mostra reflete o estado real lido da fonte de verdade; a tela não inventa valor.
- A interface não promete o que a tecnologia não consegue entregar.

## Textos

- No idioma definido no [perfil do projeto](project-profile.md).
- Frases curtas, que explicam o efeito da opção.
- Botões com só a primeira letra maiúscula ("Aplicar", "Salvar alterações").
- Mensagens de erro dizem o que aconteceu e o que fazer ("Não foi possível salvar; verifique a conexão e tente novamente").
- Nada de jargão interno, sigla não explicada ou mensagem genérica de falha.

## Estados e situações

- Todo componente que muda de estado é desenhado em todos eles: normal, passando o mouse, apertado, desabilitado e,
  quando se aplica, vazio, carregando, erro e somente leitura.
- Selos de situação (por exemplo, somente leitura) aparecem de forma clara e consistente, sem poluir o controle.
- Um controle somente leitura mostra o valor lido esmaecido, com indicação visual clara fora da parte esmaecida.
- O estado de carregamento não bloqueia a tela inteira quando só uma parte está sendo atualizada.

## Ações

- No máximo uma ação primária por área da tela.
- Ações destrutivas (excluir, limpar, desconectar) pedem confirmação e dizem o que será perdido.
- Uma ação que pode ser desfeita oferece o caminho de desfazer quando fizer sentido.
<!-- kit:if safety -->
- Nenhuma operação irreversível acontece sem o gate definido na [política de segurança](safety.md).
<!-- kit:endif -->

## Cores e componentes

- Cores são tokens do tema; não há cores soltas nas telas.
- Peças repetidas (barras, dicas, ícones, controles) são componentes compartilhados, não cópias.
- Imagens e ícones têm limites de dimensão e nunca são ampliados além do arquivo real.
- O contraste de texto e de controles atende ao mínimo de acessibilidade definido no projeto.

## Acessibilidade

- Foco visível em todo elemento interativo.
- Navegação por teclado para as ações principais.
- Texto alternativo em imagens que carregam informação.
- Nenhuma informação depende só de cor.
- Áreas de toque e espaçamento suficientes para uso com mouse, teclado ou toque.

## Limites da tecnologia

<!-- kit:if orchestration -->
- Dúvidas sobre o que a tecnologia de interface consegue desenhar são resolvidas com o papel `architect`.
<!-- kit:else -->
- Dúvidas sobre o que a tecnologia de interface consegue desenhar são validadas contra a arquitetura e a stack do projeto.
<!-- kit:endif -->
- Animações contínuas, gradientes suaves e transformações são avaliados contra o custo e a qualidade do
  renderizador usado pelo projeto.
<!-- kit:if orchestration -->
- Quando a tecnologia não suporta o desenho aprovado, o design é ajustado com o `architect` e aprovado de novo.
<!-- kit:else -->
- Quando a tecnologia não suporta o desenho aprovado, o design é ajustado e aprovado novamente antes da implementação.
<!-- kit:endif -->

## Aprovação

- O design é apresentado ao mantenedor antes de qualquer código.
<!-- kit:if orchestration -->
- O mantenedor registra a aprovação, com data, na seção **Interface** da especificação; o designer nunca a registra.
<!-- kit:else -->
- O mantenedor registra a aprovação, com data, na seção **Interface** da especificação.
<!-- kit:endif -->
- A conferência visual compara a implementação com o design aprovado, estado por estado.
