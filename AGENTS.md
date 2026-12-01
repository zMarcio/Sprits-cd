# Instruções para agentes e colaboradores

## Objetivo

Mantenha o projeto Godot de Caminhos da Unifor e a rastreabilidade entre bug, spec, teste e correção. Este arquivo orienta a execução; instruções atuais do usuário prevalecem.

## Ler antes de modificar

- `README.md` e `docs/instalacao/README.md`: execução e controles.
- `CONTRIBUTING.md` e `docs/bugs/README.md`: padrão de relato/correção.
- `specs/IMPLEMENTACAO_INTEGRADA.md`, a spec afetada e decisões posteriores em `specs/decisions.md`.

Os documentos originais em `specs/sources/` são históricos. Não altere extratos para fazê-los parecer decisões atuais. A implementação integrada foi autorizada em DEC-65; não reintroduza o antigo gate de aprovação entre specs sem uma nova instrução do usuário.

## Bugs

1. Localize a issue existente. Quando autorizado a registrar no GitHub, use o formulário `bug_report.yml` ou o mesmo corpo pelo CLI/API. Se faltar acesso, prepare o relato local e informe que ainda não foi publicado; prossiga com o trabalho autorizado que puder fazer.
2. Um defeito por issue. Título: `[BUG][SPEC-XX] resumo`, de SPEC-01 a SPEC-10. Em TRIAGEM, identifique a spec antes de concluir a classificação. Nunca invente número de issue, commit, reprodução ou resultado.
3. Registre spec principal, requisitos/cenários existentes, specs relacionadas, versão, ambiente, reprodução, esperado/observado e evidências. O guia contém a tabela de classificação.
4. Corrija conforme a decisão vigente. Para mudança de regra, identifique a proposta e atualize a spec quando aprovada; parâmetros de teste não são aprovações implícitas de design.
5. Use branch `fix/<issue>-spec-<xx>-<resumo>` quando houver issue e trabalho isolado. Preserve mudanças do usuário. Sem issue publicada, use uma branch local descritiva sem número fictício e registre a pendência.
6. No PR, use `[SPEC-XX] resumo (#issue)` e `Closes #issue`, com rastreabilidade e evidência de validação. Sem PR/merge, relate o estado real. Publicação direta segue a autorização explícita da sessão.

Solicitações de documentação e funcionalidades não são bugs por definição; aplique o fluxo adequado ao pedido, sem fabricar uma issue de defeito.

## Implementação e verificação

- Engine de referência: Godot 4.7 (testado em 4.7.2), renderer Compatibility; entrada `scenes/jogo/campanha.tscn`.
- Preserve um item transportado, montagem direta e regras aprovadas nas specs. Reutilize dados de `data/` em vez de duplicar fórmulas no HUD.
- Execute verificações relevantes e acrescente regressão quando útil. Documentação/modelos pedem validação estática; não crie testes de gameplay para uma alteração só de texto.
- Informe passou/falhou/não executado. Não confunda testes headless com render, gamepad simulado com hardware, ou sucesso automatizado com aceite humano.
- Não versione `.godot/`, saves pessoais, temporários ou credenciais.

## Arte e áudio

O repositório guarda somente a arte e o áudio que o jogo carrega. Versões anteriores, folhas de geração e ferramentas de recorte foram removidas em 30/11/2026 e ficam recuperáveis no commit `4aacf30`.

- Personagens: os 16 de `personagens/`, com sprites originais de frente e costas (DEC-68). Não crie poses novas sem pedido.
- Fundos: os quatro PNGs de `backgrounds/`, referenciados por `data/fases.json`.
- Menu e mapa: `assets/ui/menu/campus_pixel_v2.png` (capa), `logo_pixel_v3.png` (logo) e `campus_mapa_unifor.png` (rota do campus). Os prompts de geração ficam ao lado, em `PROMPT*.md`.
- Pins: `assets/ui/pins/`, um par vazio/completo por fase.
- Itens: 15 componentes e 7 kits em `assets/gameplay/`, ligados por `data/catalogo.json`.
- Estações: bancada de coleta `assets/gameplay/mobiliario/topdown/bancada_base.tres` e passa-pratos `assets/gameplay/entrega/passa_pratos_topdown.tres`. Mesas, balcão, filas, barras de paciência e seta de urgência são desenhados por código.
- Interface: quatro ícones em `assets/gameplay/interface/` e as fontes Barlow em `assets/ui/fontes/` (licença OFL).
- Áudio: trilha e eventos em `audio/`; passos e ações dos personagens em `audio/personagens/`, gerados por `audio/personagens/gerar.py`.

Ao trocar uma arte, substitua o arquivo em uso, atualize a referência no código ou em `data/` e remova a versão anterior; não mantenha variantes sem uso. Preserve a proveniência (`manifest.json`, manifestos de `entrega/` e `PROMPT*.md`).
- Commit, push, abertura de issue e PR seguem a autorização existente. Não peça novamente confirmação de uma ação já autorizada; informe limitações concretas quando houver impedimento.
