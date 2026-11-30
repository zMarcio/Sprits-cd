# Contribuir com o projeto

Este padrão vale para pessoas e assistentes de IA. Comece pelo [guia de instalação](docs/instalacao/README.md), pela [cobertura vigente](specs/IMPLEMENTACAO_INTEGRADA.md) e pelo [guia de bugs por spec](docs/bugs/README.md).

## Fonte das regras

1. Instruções atuais do usuário e decisões aprovadas para o projeto.
2. Decisões mais recentes em [specs/decisions.md](specs/decisions.md) e a consolidação em [IMPLEMENTACAO_INTEGRADA.md](specs/IMPLEMENTACAO_INTEGRADA.md).
3. Requisitos/cenários da spec responsável.
4. Documentos-fonte históricos, preservados em `specs/sources/`.

Uma correção restaura o comportamento vigente. Uma alteração de regra ou balanceamento deve ser identificada como proposta e refletida na spec quando aprovada; não transforme um parâmetro provisório em decisão aprovada por conta própria. Preserve os documentos-fonte históricos.

## Fluxo de uma correção

1. **Issue:** use o formulário **Bug por spec** ou registre o mesmo conteúdo por CLI/API. Pesquise duplicatas e defina uma spec principal. Padronize título como `[BUG][SPEC-02] ...`; números de spec têm dois dígitos. Se o autor marcou TRIAGEM, classifique a issue antes de concluir a investigação.
2. **Reprodução:** registre versão, ambiente, passos e comportamento esperado/observado. Se não conseguir reproduzir, documente o que tentou; não declare o defeito corrigido só por hipótese.
3. **Branch:** `fix/<issue>-spec-<xx>-<resumo>`. Exemplo: `fix/123-spec-02-retirada-unica`. Uma issue deve corresponder a um problema, mesmo quando envolve outras specs.
4. **Implementação:** corrija a causa e mantenha o escopo associado à issue. Preserve a arte original e evite incluir caches, saves pessoais, credenciais ou artefatos temporários.
5. **Verificação:** execute o cenário afetado. Acrescente teste de regressão quando necessário e útil; não crie testes que apenas repitam a implementação. Registre passou/falhou/não executado, com ambiente e limitações. A aprovação humana é separada do resultado técnico.
6. **PR:** título `[SPEC-02] Corrige retirada duplicada (#123)`. Corpo com problema, resultado, spec/requisito, validação e `Closes #123`. Para outra spec, troque o código. O modelo de PR já contém esses campos.
7. **Fechamento:** o merge na branch padrão permite que o GitHub feche a issue pelo `Closes`. Sem merge, deixe a issue aberta e informe o estado real. Se houver publicação direta autorizada, vincule issue/commit e siga a validação acordada; não invente PR ou aprovação.

Documentação e funcionalidades novas seguem o escopo da solicitação; não precisam receber uma issue de bug fictícia. Use as autorizações existentes para publicar: este guia não exige pedir novamente uma permissão já dada. Sem acesso ao GitHub, prepare o relato local, informe a limitação e continue a parte autorizada que puder executar.

## Registrar uma issue com CLI ou IA

Escreva o corpo em um arquivo Markdown com as mesmas seções do [exemplo do guia](docs/bugs/README.md#4-conteúdo-da-issue). Use dados reais; o exemplo abaixo só mostra o comando:

```sh
gh issue create \
  --repo zMarcio/Sprits-cd \
  --title "[BUG][SPEC-02] Descrição real do problema" \
  --body-file /tmp/relato-bug.md
```

Anote o número/URL retornado pelo GitHub. Esse comando cria a issue de fato; só execute quando a publicação estiver autorizada. Não crie uma segunda issue se já houver uma para o mesmo defeito. A classificação no título/corpo é obrigatória; etiquetas são complementares e não pressupomos etiquetas personalizadas instaladas.

## Branch, commit e PR

Exemplo **após existir a issue #123** e numa cópia sem alterações não relacionadas:

```sh
git fetch origin main
git switch -c fix/123-spec-02-retirada-unica origin/main
```

Não descarte mudanças locais para seguir o exemplo. Se houver trabalho em andamento, preserve-o e escolha uma forma segura de isolar a correção.

Commit sugerido:

```text
fix(spec-02): impede retirada duplicada do kit (#123)
```

Descrição do PR:

```markdown
## Problema e resultado
<Condição que causava o defeito e comportamento após a correção.>

## Rastreabilidade
- Issue: #123
- Spec principal: SPEC-02
- Requisitos/cenários: INV-12; INV-A06
- Specs relacionadas: SPEC-01

## Validação
<Comandos/cenários executados, resultado e limites.>

Closes #123
```

Substitua todos os marcadores por dados reais. Não marque campos de validação como concluídos sem executá-los.

## Verificações disponíveis

Use **Godot 4.7** (testado em 4.7.2). Após a importação, escolha os testes pertinentes à mudança:

```sh
godot --headless --path . --fixed-fps 60 --script res://tests/spec_01_test.gd
godot --headless --path . --script res://tests/integracao/modelos_test.gd
godot --headless --path . --fixed-fps 60 --script res://tests/integracao/cena_test.gd
godot --headless --path . --fixed-fps 60 --script res://tests/integracao/opcoes_test.gd
godot --headless --path . --fixed-fps 60 --script res://tests/features/f01_test.gd
godot --headless --path . --fixed-fps 60 --script res://tests/features/f02_f04_test.gd
godot --headless --path . --fixed-fps 60 --script res://tests/features/f02_movimento_test.gd
godot --headless --path . --fixed-fps 60 --script res://tests/features/f05_f06_test.gd
godot --headless --path . --script res://demo/verificar.gd
```

As regressões das correções ficam em `tests/correcoes/a0X_test.gd` e rodam da mesma forma. Alguns testes regravam os arquivos `*_resultado.json` com a versão do Godot usada; só versione essa alteração quando ela fizer parte da entrega.

A verificação visual pode usar `tests/integracao/visual_test.gd` em sessão gráfica e o [roteiro humano](tests/VALIDAR_INTEGRADO.md). Os testes usam arquivos próprios de save. Em ambiente restrito, configure diretórios XDG de teste graváveis; veja a [documentação integrada](specs/IMPLEMENTACAO_INTEGRADA.md).

Mudanças apenas em documentação e modelos de issue/PR pedem revisão de links, exemplos e estrutura YAML; não exigem rodar a campanha inteira. Verificar Godot/Linux não equivale a verificar Windows, controles físicos ou aceite humano.
