# A01 — Rejeitar save incompleto e confirmar gravação real

Status: **concluída e integrada ao main pelo PR #9** (`06f2105`). Issue encerrada como `completed`, confirmado em 15/11/2026. Verificação técnica registrada; isso não certifica Windows, gamepads físicos ou aceite humano completo.

Issue GitHub: [#1](https://github.com/zMarcio/Sprits-cd/issues/1) — encerrada como concluída pelo PR #9.

## Rastreabilidade

- Achado: A01 da auditoria de 13/11/2026, revisão `5aa8fe92ae55b1b241f394a092ea7f54d9b332d8`.
- Spec principal: [SPEC-07 — Campanha e save](../07-fases-campanha-e-save.md).
- Requisitos/cenários existentes: CAM-09, CAM-11, CAM-A08; DEC-49 e DEC-52.
- Relacionada: [SPEC-08](../08-interface-acessibilidade-audio.md), feedback do resultado.
- Prioridade sugerida: P1 — pode impedir avanço com falsa confirmação de salvamento.

## Contexto e reprodução

Ambiente observado: Godot 4.6.3/Linux, Compatibility; reprodução headless e render real com arquivos artificiais isolados. A conclusão de rodada foi controlada para exercitar o caminho de persistência. Não é uma afirmação de que toda vitória falhe.

1. Em uma cópia de teste, criar save principal com versão 1, `normal={"0":{}}` e `tranquilo={}`.
2. Manter backup válido com `normal={"0":{"passed":true,"best":750}}` e `tranquilo={}`.
3. Carregar o principal e concluir a Biblioteca com a meta atingida.
4. Observar pin, mensagem de gravação e acesso à próxima fase.

Esperado: rejeitar o registro incompleto, recuperar o backup válido com aviso e confirmar somente gravações bem-sucedidas.

Observado: o principal é considerado válido. `complete()` acessa `previous.best` ausente e gera erro; a interface informa “PIN CONQUISTADO!” e “Progresso salvo.”, mas o pin não é concedido e `unlocked=[0]`. O botão de próxima fase aparece sem conseguir avançar.

Código a investigar: `scripts/jogo/progresso.gd`, `valid()`, `load_save()` e `complete()`; `scripts/jogo/jogo.gd`, `show_result()`.

## Requisitos de correção

| ID | Contrato verificável |
| --- | --- |
| A01-REQ-01 | Validar a estrutura de cada registro de fase antes de aceitá-lo. Registro existente exige `passed` booleano e `best` inteiro não negativo; campos ausentes ou de tipo inválido não podem ser considerados válidos por valores padrão de consulta. Um modo sem fases registradas continua válido. |
| A01-REQ-02 | Principal incompleto/inválido com backup válido deve usar a recuperação já aprovada e emitir aviso. Não promover dados inválidos à cópia de segurança nem apagar as evidências de corrupção. |
| A01-REQ-03 | Concluir uma fase não pode produzir exceção não tratada por registro inválido. Falha de persistência retorna estado de erro explícito e mantém progresso da sessão conforme DEC-49/52. Não anunciar persistência antes de confirmá-la. |
| A01-REQ-04 | A tela de resultado deve distinguir conquista da sessão de gravação em disco. “Progresso salvo” exige sucesso real; erro deve oferecer a nova tentativa prevista, sem falsa liberação visual desacoplada do progresso em memória. |
| A01-REQ-05 | Preservar separação entre Normal/Tranquilo, pins já conquistados e maior pontuação. Um erro de save não autoriza zerar a campanha nem substituir recorde por pontuação inferior. |

## Cenários de aceite

| ID | Dado / quando | Resultado esperado |
| --- | --- | --- |
| A01-AC-01 | Principal com fase `{}` e backup válido; carregar | Principal rejeitado; backup recuperado com aviso, sem acesso a chave ausente. |
| A01-AC-02 | Fase sem `best`, sem `passed`, com `best` negativo ou com tipos inválidos | Cada caso é rejeitado ou tratado explicitamente antes do uso, sem falsa validação. |
| A01-AC-03 | Save válido com modos vazios; primeira vitória | Pin da sessão concedido, save gravado, próxima fase liberada e reabertura recupera esse estado. |
| A01-AC-04 | Falha real de escrita ao concluir uma fase | Sem mensagem de sucesso; progresso da sessão mantido; nova tentativa de salvar disponível. |
| A01-AC-05 | Principal/backup inválidos | Política de preservação e aviso vigente aplicada; nenhuma exceção ou anúncio falso de recuperação/gravação. |
| A01-AC-06 | Repetir fase com recorde/pin anterior em um modo | Recorde maior e pin preservados; o outro modo permanece inalterado. |

## Evidências da auditoria

- [Resultado reproduzido](../../docs/auditorias/2026-11-13/evidencias/A01-save.json).
- [Log gráfico](../../docs/auditorias/2026-11-13/evidencias/A01-save.log).
- [Captura da falsa confirmação](../../docs/auditorias/2026-11-13/capturas/vitoria_save_falso.png).

## Escopo e validação pendente

A implementação poderá alterar validação, tratamento de erro e sincronização do resultado. Não muda metas, pontuação ou formato de campanha e não autoriza reset destrutivo de saves.

O caso original foi coberto por regressão e render com save artificial recuperado. Consulte o relatório de execução; Windows e aceite humano permanecem pendentes.

## Implementação e evidência pós-correção

Implementação autorizada pelo usuário em 14/11/2026. Verificações executadas, capturas e limitações: [relatório do lote A01–A08](../../docs/correcoes/2026-11-14/README.md). A reprodução histórica acima permanece para rastreabilidade; não representa o estado atual da branch. A09 não foi incluído.
