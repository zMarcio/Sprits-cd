# Specs de correção — A01 a A08

O usuário aprovou o registro de specs/issues para estes oito achados. **Implementação não autorizada nesta etapa. A09 não está incluído.** A reprodução original confirma o defeito, não o sucesso de uma correção.

| Achado | Spec principal | Contrato de correção | Relato para GitHub | Issue |
| --- | --- | --- | --- | --- |
| A01 | SPEC-07 | [Spec](A01-save-incompleto.md) | [Relato pronto](../../docs/auditorias/2026-11-13/relatos/A01.md) | Pendente · [abrir formulário](https://github.com/zMarcio/Sprits-cd/issues/new?template=bug_report.yml&title=%5BBUG%5D%5BSPEC-07%5D+Save+incompleto+anuncia+sucesso+sem+conceder+progresso) |
| A02 | SPEC-08 | [Spec](A02-conflito-de-controles.md) | [Relato pronto](../../docs/auditorias/2026-11-13/relatos/A02.md) | Pendente · [abrir formulário](https://github.com/zMarcio/Sprits-cd/issues/new?template=bug_report.yml&title=%5BBUG%5D%5BSPEC-08%5D+Troca+de+gamepad+para+teclado+permite+Enter+acionar+P1+e+P2) |
| A03 | SPEC-08 | [Spec](A03-foco-opcoes.md) | [Relato pronto](../../docs/auditorias/2026-11-13/relatos/A03.md) | Pendente · [abrir formulário](https://github.com/zMarcio/Sprits-cd/issues/new?template=bug_report.yml&title=%5BBUG%5D%5BSPEC-08%5D+Op%C3%A7%C3%B5es+n%C3%A3o+acompanham+o+foco+e+deixam+controles+fora+da+tela) |
| A04 | SPEC-08 | [Spec](A04-avisos-sobrepostos.md) | [Relato pronto](../../docs/auditorias/2026-11-13/relatos/A04.md) | Pendente · [abrir formulário](https://github.com/zMarcio/Sprits-cd/issues/new?template=bug_report.yml&title=%5BBUG%5D%5BSPEC-08%5D+Avisos+de+ansiedade+e+acolhimento+se+sobrep%C3%B5em+no+cart%C3%A3o) |
| A05 | SPEC-08 | [Spec](A05-fila-oculta.md) | [Relato pronto](../../docs/auditorias/2026-11-13/relatos/A05.md) | Pendente · [abrir formulário](https://github.com/zMarcio/Sprits-cd/issues/new?template=bug_report.yml&title=%5BBUG%5D%5BSPEC-08%5D+Cart%C3%A3o+de+pedido+oculta+o+quinto+aluno+da+fila) |
| A06 | SPEC-02 | [Spec](A06-prontidao-no-balcao.md) | [Relato pronto](../../docs/auditorias/2026-11-13/relatos/A06.md) | Pendente · [abrir formulário](https://github.com/zMarcio/Sprits-cd/issues/new?template=bug_report.yml&title=%5BBUG%5D%5BSPEC-02%5D+Sucessor+%C3%A9+atendido+antes+de+chegar+%C3%A0+frente+da+fila) |
| A07 | SPEC-08 | [Spec](A07-dicas-contextuais-mesa.md) | [Relato pronto](../../docs/auditorias/2026-11-13/relatos/A07.md) | Pendente · [abrir formulário](https://github.com/zMarcio/Sprits-cd/issues/new?template=bug_report.yml&title=%5BBUG%5D%5BSPEC-08%5D+Dicas+da+mesa+anunciam+retirada+quando+a+a%C3%A7%C3%A3o+%C3%A9+dep%C3%B3sito) |
| A08 | SPEC-09 | [Spec](A08-oclusao-mesa.md) | [Relato pronto](../../docs/auditorias/2026-11-13/relatos/A08.md) | Pendente · [abrir formulário](https://github.com/zMarcio/Sprits-cd/issues/new?template=bug_report.yml&title=%5BBUG%5D%5BSPEC-09%5D+Personagem+atr%C3%A1s+da+mesa+%C3%A9+desenhado+sobre+o+tampo) |

## Bloqueio de publicação das issues

As issues **ainda não foram criadas**. A API `api.github.com` retorna CONNECT 403 pela política de rede do ambiente, tanto em GraphQL quanto REST. O push Git em `github.com` funciona e permite publicar estes documentos/evidências. É necessário liberar o domínio da API para concluir consulta de duplicatas e criação automática.

Os links acima abrem o formulário com o título; preencher/enviar no GitHub cria a issue. Os relatos Markdown preservam o conteúdo para CLI/API, conforme [o padrão do projeto](../../docs/bugs/README.md). Não substituem números/URLs reais de issues.

`issues.json` contém os oito títulos, caminhos e estados. Quando o acesso estiver disponível, pesquisar duplicatas, reutilizar issue existente quando apropriado e registrar o número/URL retornado. A autorização atual cobre esse registro, não a implementação das correções.

Exemplo para o relato A01, depois da pesquisa de duplicatas:

```sh
gh issue create --repo zMarcio/Sprits-cd --title "[BUG][SPEC-07] Save incompleto anuncia sucesso sem conceder progresso" --body-file docs/auditorias/2026-11-13/relatos/A01.md
```

Após autorização específica para implementar, seguir branch `fix/<issue>-spec-<xx>-<resumo>`, verificação pertinente e PR vinculado, sem inventar número de issue ou declarar aceite antes de testar.

Evidências: [auditoria de 13/11/2026](../../docs/auditorias/2026-11-13/README.md).
