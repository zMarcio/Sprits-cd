# Validar a Spec 1

Status: implementada para revisão, **aguardando OK do usuário**. Spec 2 não iniciada. Sem commit ou push.

## Abrir

No Godot 4.6.3, importe `project.godot`, aguarde as imagens e pressione F5. A galeria anterior continua acessível abrindo `demo/galeria.tscn` e pressionando F6.

1. Escolha individual ou cooperativo, aparência de P1 e dispositivos. No cooperativo, P2 recebe a outra aparência automaticamente.
2. Prepare a sala e confirme a orientação. Antes de confirmar, jogadores e relógio ficam parados.
3. P1 anda com WASD; P2 com setas. Confirme movimentos independentes e velocidade diagonal equivalente à horizontal.
4. Ande contra paredes, mesa e o outro protagonista: nenhum deve atravessar o outro.
5. Aproxime-se do bloco dentro do círculo. E coleta com P1; Enter com P2. Ao disputar, apenas um recebe o bloco. Segurar a tecla não repete a ação. Q ou Shift direito devolve o bloco quando ao alcance do círculo.
6. Espaço / Ctrl direito demonstram a intenção de encaminhar, somente ao alcance do alvo. Não há aluno ou mecânica de Saúde nesta etapa.
7. Esc ou Start pausa. Movimento e relógio devem parar; Retomar continua sem reiniciar a sala.
8. Reabra a sala: aparências se mantêm. Volte à seleção e teste também P1 menino/P2 menina e o modo individual.
9. Com controles físicos, associe um gamepad por jogador ou misture teclado/gamepad. Analógico esquerdo/direcional move; A interage, X devolve e Y encaminha. Mesmo dispositivo não pode ser associado aos dois. Desconectar um gamepad ativo pausa o teste.

O alvo é uma **fixture da Spec 1** para testar alcance, ações e exclusividade. Receitas, mesas de montagem, filas, campanha e pontuação ainda não foram implementadas. Não representa a arte final de uma fase.

## Verificação executada

Godot 4.6.3, Linux, testes de física com passo fixo de 60 Hz:

```sh
godot --headless --path . --fixed-fps 60 --script res://tests/spec_01_test.gd
```

21 verificações aprovadas; resultado em `tests/spec_01_resultado.json`. Incluem movimento, colisão estática/sob vetor externo, isolamento de entrada, pausa, disparo único, alcance, concorrência, seleção complementar e retenção de aparência. Gamepads foram verificados com eventos simulados, **não com hardware físico**.

Capturas reais em `tests/evidencias/`, geradas com Godot Compatibility/OpenGL sobre Mesa llvmpipe. Não são imagens conceituais. Para refazer as capturas em um ambiente gráfico:

```sh
godot --path . --audio-driver Dummy --script res://tests/spec_01_visual.gd
```

No ambiente de nuvem, os testes foram executados com XDG_DATA_HOME, XDG_CONFIG_HOME e XDG_CACHE_HOME em uma pasta de teste gravável. Isso isola preferências e evita restrições de escrita do diretório pessoal; não é necessário em uma instalação comum.

## Limites de integração

- A preferência visual usa arquivo próprio; o save de campanha pertence à Spec 7.
- A retenção entre salas e a orientação da dupla são verificadas; fases/diálogos da campanha ainda não existem.
- A interface de toque/segurar das mesas pertence à Spec 2/8; esta cena verifica somente intenções discretas da Spec 1.
- Empates de timestamp são resolvidos pela ordem de chegada dos eventos, sem prioridade fixa para P1.
- Sem aprovação humana, corrigir esta spec; não avançar para a próxima.
