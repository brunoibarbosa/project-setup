---
name: investigation
description: Investigar com segurança como um sistema externo se comporta (leitura, fontes públicas e experimentos liberados), registrando o que é observado e o que é confirmado. Use antes de suportar um formato ou recurso de terceiro, ou quando uma dúvida técnica bloqueia uma especificação.
---

# Investigação

## Objetivo

Responder a uma pergunta técnica específica sobre um sistema, formato ou comportamento, sem arriscar o domínio do
usuário, e deixar a resposta registrada com evidência.

## Quando usar

- Antes de oferecer um recurso de terceiro que depende de formato não confirmado.
- Quando uma especificação de integração depende de um mecanismo ainda não confirmado.
- Quando o sistema se comporta de forma diferente do registrado.

## Entradas

- A pergunta técnica, escrita antes de começar.
- [Política de segurança](../../../docs/governance/safety.md).
- Pesquisas e especificações de integração existentes.

## Passos

1. Escrever a pergunta e o que se espera observar.
2. Procurar a resposta primeiro em fontes públicas confiáveis e nas pesquisas já registradas.
3. Distinguir observação passiva de consulta enviada ao sistema. Consultar somente em formato confirmado como sem
   efeito sobre o estado, conforme a política; registrar o visto como **observado**.
4. Se a pergunta só puder ser respondida com escrita, preparar o experimento conforme a política: uma operação
   reversível, cópia de segurança, conferência por leitura e caminho de desfazer.
5. Pedir a liberação do mantenedor pelo gate. Sem liberação, parar aqui.
6. Executar, conferir e devolver o ambiente ao estado anterior.
7. Registrar o resultado como **confirmado** ou **refutado**, com as evidências.
8. Registrar tudo em uma pesquisa (`RES`), inclusive respostas negativas.
9. Guardar os dados gravados da conversa com o sistema para uso como referência nos testes.

## Saídas

- Pesquisa (`RES`) em `docs/knowledge/research/`.
- Dados gravados da conversa com o sistema, quando houver.
- Insumos para a especificação de integração.

## Critérios de qualidade

- Nenhuma operação fora do gate.
- Cada resultado está marcado como observado ou confirmado.
- A pergunta foi respondida ou declarada sem resposta; nada foi deduzido por tentativa.
- Código de outros projetos foi usado apenas como estudo.
- Scripts ou roteiros pontuais criados para conduzir a pesquisa não são mantidos no repositório; o método e os
  resultados ficam registrados na `RES`.
