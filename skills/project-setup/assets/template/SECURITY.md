# Política de segurança — {{PROJECT}}

Esta política resume os riscos do projeto e como relatar vulnerabilidades. A regra operacional para qualquer ação
que não pode ser desfeita com segurança está na [política de segurança para operações irreversíveis](docs/governance/safety.md).

## Escopo

- **O que o produto faz:** {{DESCRIPTION}}
- **Sistemas externos e dados tocados:** {{DOMAIN}}
- **Operações irreversíveis:** {{IRREVERSIBLE}}

## Proibições

1. Nenhuma operação irreversível fora do gate definido no [processo](docs/governance/process.md#gates).
2. Nenhum comando, formato ou caminho desconhecido é usado em ambiente real; o produto só usa mecanismos
   confirmados.
3. Nenhum segredo, credencial, token ou dado pessoal é versionado.
4. Nenhum teste automatizado toca dados reais, ambiente de produção ou serviço externo sem simulação.
5. Nenhum código de terceiros é copiado sem verificar licença e origem.

## Reporte responsável de vulnerabilidades

Se você encontrar uma falha que possa causar perda de dados, indisponibilidade, dano a um equipamento ou exposição
de informação:

1. **Não abra uma issue pública** quando o problema representar risco real.
2. Use **Security Advisories** no repositório do GitHub ou o canal privado indicado pelo mantenedor.
3. Informe:
   - versão do produto e ambiente (sistema, versão, configuração relevante);
   - passos exatos para reproduzir e mensagens de erro;
   - impacto observado e se há perda ou corrupção de dados;
   - evidências somente de leitura, quando aplicável.

O mantenedor confirma o recebimento, avalia o impacto e combina o prazo de correção e divulgação.
