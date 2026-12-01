# Entrega final — Caminhos da Unifor

Este documento responde aos três itens pedidos para a entrega final no Moodle. O [README](README.md) traz a descrição completa do projeto.

- **Jogo:** Caminhos da Unifor — O Desafio do Conhecimento.
- **Equipe:** Carlos Huan, Eugenio, Márcio Paulo e Samuel De Francesco.
- **Instituição:** Universidade de Fortaleza (Unifor).

## 1. Jogo finalizado

### O que é o jogo

Caminhos da Unifor é um jogo 2D de gerenciamento casual, visto de cima, para um ou dois jogadores. O calouro precisa salvar o Festival de Saúde e Cultura do campus atendendo colegas de vários cursos: coleta componentes nas bancadas, monta kits numa mesa e entrega cada kit ao primeiro aluno da fila certa antes que a paciência dele acabe.

### Mecânicas e funcionalidades implementadas

- **Campanha completa:** quatro fases em sequência (Biblioteca Central, Parque Esportivo/Praça, Espaço Cultural e Festival). Cada fase é liberada ao concluir a anterior, e cada conclusão rende um pin cultural.
- **Atendimento:** cada jogador carrega um item por vez. Os componentes depositados na mesa viram o kit automaticamente quando a receita fica completa. Há 15 componentes e 7 kits.
- **Filas e paciência:** três filas por fase, com paciência individual, alunos ansiosos e uma seta que indica o aluno mais urgente.
- **Movimento dos alunos:** eles entram pelo portal central e saem pela porta à direita, seguindo o corredor tracejado.
- **Eventos:** rajadas de vento com aviso e um veterano rival que troca os materiais de lugar.
- **Acolhimento:** a partir da segunda fase, um aluno quase sem paciência pode ser acolhido.
- **Pontuação:** combo, bônus por paciência e penalidades por entrega errada (−10) e por aluno que desiste (−20).
- **Modos:** Normal (com cronômetro) e Tranquilo (sem cronômetro), cada um com progresso próprio.
- **Cooperativo local:** dois jogadores no mesmo computador, com teclado ou gamepad.
- **Interface:** menu animado, preparação da dupla, mapa do campus, HUD de atendimento, pausa com receitas, álbum de pins e opções de acessibilidade (escala de 100/125/150%, paleta alternativa, efeitos reduzidos e remapeamento de teclas).
- **Save:** o progresso é gravado automaticamente ao concluir uma fase, com arquivo de backup.

### Como jogar até o final

1. Instale o [Godot 4.7](https://godotengine.org/download/), versão Standard.
2. Baixe o repositório, abra `project.godot` no Godot e pressione **F5**.
3. Escolha **Jogar**, o modo, a quantidade de jogadores e os controles.
4. No mapa, entre na Biblioteca e atinja a meta de pontos. Repita nas fases seguintes até concluir o Festival, que encerra a campanha e completa os quatro pins.

Controles do jogador 1: **WASD** para mover, **E** para interagir, **Q** para descartar e **Espaço** para acolher. **Esc** pausa e mostra as receitas.

### Evidências de que o jogo pode ser concluído

- **Testes automatizados:** mais de 3.700 verificações passam no Godot 4.7.2. Entre elas, um teste percorre o ciclo coletar → montar → entregar e conclui as quatro fases com gravação do progresso. Os comandos estão no [README](README.md#como-verificar).
- **Simulação de partidas:** rodamos 40 partidas por fase com um jogador automático. No modo Tranquilo, todas as fases foram concluídas por jogadores de todos os níveis simulados, sozinho ou em dupla.
- **Pacote do jogo:** a exportação gera um pacote que abre sem erros.

**Limitações conhecidas:** os testes rodaram em Linux, e os gamepads foram simulados. No modo Normal jogado sozinho, as fases 3 e 4 são difíceis para um jogador iniciante; o modo Tranquilo garante a conclusão.

## 2. Repositório Git

- **Link:** <https://github.com/zMarcio/Sprits-cd> (público).
- **Branch com a versão final:** `main`.
- **Código-fonte completo:** cenas, scripts, dados, arte, áudio, testes e documentação estão no repositório. Não há dependências além do Godot.

### Organização

```text
scenes/        # Cena principal da campanha
scripts/
  jogo/        # Regras da rodada, receitas, filas, A*, heap, save e cena da fase
  jogador/     # Movimento, controles e cooperativo
  ui/          # Menus, mapa, HUD, pausa e estilo visual
data/          # Fases, receitas, pins e parâmetros de balanceamento (JSON)
personagens/   # 16 personagens com sprites e animações
assets/        # Itens, estações, interface, logo e mapa do campus
backgrounds/   # Fundos dos quatro locais
audio/         # Música e efeitos sintetizados
tests/         # Testes automatizados e capturas
specs/         # Especificações e decisões de design
docs/          # Arquitetura, instalação e evidências
docs-inicio/   # GDD e documento narrativo originais
```

Para entender o código, comece por:

- [Arquitetura e fluxo do jogo](docs/arquitetura.md);
- [Especificações](specs/README.md) e [decisões de design](specs/decisions.md);
- [Diferenças em relação ao GDD](README.md#diferenças-em-relação-ao-gdd).

## 3. Vídeo de gameplay (YouTube)

> **Reservado.** Esta seção será preenchida depois que o vídeo for gravado e publicado.

- **Link do vídeo:** _a preencher_
- **Duração:** _a preencher_ (máximo de 20 minutos)
- **Modo e jogadores usados na gravação:** _a preencher_

O vídeo deve mostrar:

- o jogo em funcionamento, do menu inicial até o final da campanha;
- as principais mecânicas: coleta, montagem, entrega, filas, eventos e acolhimento;
- a conclusão do jogo, com o Festival vencido e os quatro pins no álbum.
