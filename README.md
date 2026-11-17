# Caminhos da Unifor — protótipo em Godot

Protótipo integrado com campanha de quatro fases e pacote de 16 personagens, cada um em sua própria pasta, com frente, costas e um ciclo curto de caminhada. Use **Godot 4.6.3** para executar e testar o projeto.

## Baixar, testar e reportar problemas

- [Como baixar o ZIP, clonar e abrir no Godot](docs/instalacao/README.md).
- [Como reportar um bug e escolher sua spec](docs/bugs/README.md).
- [Abrir uma issue de correção no GitHub](https://github.com/zMarcio/Sprits-cd/issues/new?template=bug_report.yml).
- [Padrão de contribuição e correção](CONTRIBUTING.md) · [Instruções para IA/agentes](AGENTS.md).

Bugs usam o título **`[BUG][SPEC-XX] descrição`**, por exemplo `[BUG][SPEC-02] Kit duplica ao retirar da mesa`. O formulário pede spec, versão, reprodução, esperado/observado e evidências; ao enviá-lo no GitHub, a issue é criada. Se não souber a spec, use TRIAGEM conforme o guia. Cada correção deve vincular a issue, o requisito e sua validação.

## Novo layout de atendimento (F01)

A campanha tem câmera fixa sobre a planta, três filas com pedidos individuais e decoração temática na área de trabalho. Os sprites originais dos personagens foram mantidos por decisão do usuário. Veja a [spec da feature #10](specs/features/F01-topdown-atendimento-mapas.md) e as [capturas e validação](docs/features/F01/README.md).

## Bancadas, fundos e alunos por mapa (F02–F04)

Materiais ficam sobre bancadas de estoque. Pegue um componente, leve à mesa de montagem e complete o kit. O fundo original do lugar aparece ao redor da planta, com móveis e piso correspondentes dentro da área do jogador. Os sprites originais continuam em uso.

| Mapa | Alunos | Tipos de materiais |
| --- | --- | --- |
| Biblioteca | Medicina e Direito | 4 |
| Parque/Praça | Educação Física e ENADE | 7 |
| Cultural | Artes/Design e ENADE | 7 |
| Festival | Todos os perfis | 15 |

Pedidos, montagem, receitas da pausa e componentes respeitam o mesmo escopo. [Specs, fotos e validação](docs/features/F02-F04/README.md).

## Janelas de entrega e bancadas vistas de cima (F05–F06)

Três passa-pratos de cozinha vistos de cima mostram os kits apoiados no tampo após a entrega aceita. Parede e balcão acompanham o asset com azulejos claros, acabamento azul e madeira. As bancadas de coleta têm tampo superior, componentes separados e foco por material. Os sprites originais continuam em uso. [Specs, fotos e testes atuais](docs/features/F05-paredes/README.md). Implementação disponível na branch do PR #11, para avaliação humana. [Verificação final das quatro fases](docs/auditorias/2026-11-15/README.md).

## Jogar a campanha integrada

Requer **Godot 4.6.3**. Importe `project.godot`, aguarde as imagens e pressione **F5**.

Menu → Jogar/Continuar → modo Normal ou Tranquilo → protagonistas/controles → mapa. A campanha tem Biblioteca, Parque/Praça, Espaço Cultural e Festival. Conclua as fases para conquistar seus pins culturais.

- P1: **WASD**, **E** interagir, **Q** descartar, **Espaço** acolher.
- P2: **setas**, **Enter**, **Shift direito**, **Ctrl direito**.
- Gamepad associado: analógico/direcional, **A**, **X**, **Y**; **Start** pausa.
- Nas mesas: toque em interação seleciona o próximo item; segure **0,4 s** para retirar. Com item nas mãos, interação deposita componente compatível ou entrega no balcão.
- **Esc** abre pausa, receitas e opções. Dois jogadores compartilham duas mesas e o mesmo objetivo.

Há sete kits, três filas por mapa, ansiedade, vento direcional, rival, pontuação/combo, quatro pins, álbum, opções e save com backup. O Modo Tranquilo não tem cronômetro e conserva progresso separado.

Veja [o roteiro de teste integrado](tests/VALIDAR_INTEGRADO.md) e [a cobertura por spec, parâmetros provisórios e limites](specs/IMPLEMENTACAO_INTEGRADA.md). A sala antiga de validação da Spec 1 foi preservada em `scenes/validacao/spec_01.tscn` (F6) e no menu.

## Abrir a galeria original

1. Baixe e extraia o ZIP ou clone este repositório.
2. No Godot, escolha **Importar** e selecione `project.godot`.
3. Aguarde a importação das imagens e pressione **F6** na cena `demo/galeria.tscn`, para executar a galeria; **F5** abre a campanha integrada.
4. Clique em um dos 16 personagens. Use **WASD** ou **setas** para andar. **Tab** seleciona o próximo; **V** alterna a galeria inteira entre frente e costas.

O ciclo é inicial, com três poses por direção: parado e duas variações de passo. Há pequenas variações de desenho entre poses. O pacote cobre frente/costas; deslocamentos horizontais usam a última orientação vertical. Não inclui vistas laterais, corrida ou animações de interação.

## Pastas

```text
personagens/
  01_calouro/
    spritesheet.png          # PNG transparente exclusivo do personagem
    frente_parado.tres       # Textura individual, recorte já configurado
    frente_passo_1.tres
    frente_passo_2.tres
    costas_parado.tres
    costas_passo_1.tres
    costas_passo_2.tres
    animacoes.tres            # SpriteFrames pronto
    personagem.tscn          # Cena com movimento e colisão nos pés
    regioes.json              # Coordenadas e dimensões dos recortes
    README.md
  02_caloura/
  ...
  16_cultura_sanfona/
scripts/personagem.gd        # Controle compartilhado
demo/galeria.tscn             # Apresentação interativa
demo/verificar.gd            # Validação sem janela
project.godot
```

Cada personagem tem seu próprio PNG. As seis poses individuais são arquivos `.tres` do tipo **AtlasTexture**, que referenciam esse PNG: o Godot pode usá-los como texturas separadas sem precisar recortar manualmente ou duplicar pixels. Preserve o PNG junto aos `.tres`. As margens dos recortes alinham o centro e a base dos pés.

## Elenco

| Pastas | Personagens |
| --- | --- |
| 01–04 | Calouro, Caloura, Chanceler, Veterano rival |
| 05–07 | Medicina com livro, Direito, Medicina com óculos |
| 08–10 | Educação Física com bola, garrafa e toalha |
| 11–13 | Praça: maçã, chá e cartilha de saúde |
| 14–16 | Artes com pincel, Design com cordel e Cultura com sanfona |

Total: 12 estudantes e 4 personagens centrais; 96 poses distribuídas em 16 folhas.

## Usar no seu jogo

Copie a pasta `scripts` e as pastas desejadas de `personagens` para a raiz do outro projeto, mantendo os caminhos. Arraste `personagem.tscn` para sua fase. A origem do personagem fica nos pés. A velocidade pode ser ajustada no Inspector. Para NPC, desmarque `Controlavel` e implemente seu deslocamento no controlador do jogo.

Se preferir apenas o visual, adicione um `AnimatedSprite2D` e atribua `animacoes.tres` ao campo **Sprite Frames**. As animações disponíveis são `idle_down`, `walk_down`, `idle_up` e `walk_up`. A caminhada roda a 7 quadros por segundo na sequência passo 1 → parado → passo 2 → parado. Ajuste o FPS no editor conforme a velocidade de deslocamento.

As imagens originais são grandes. As cenas prontas já reduzem os personagens para aproximadamente 84 pixels de altura. Para usar na resolução de jogo 640×360, reduza a escala do `AnimatedSprite2D` pela metade para aproximadamente 42 pixels, sem alterar a escala do `CharacterBody2D`; ajuste também sua colisão. Não use Hframes/Vframes: os recursos AtlasTexture já compensam o alinhamento dos desenhos.

## Compartilhar no GitHub

Todos os arquivos necessários estão neste diretório. A pasta `.godot/` é cache local e já está no `.gitignore`. Versione os PNG, `.tres`, `.tscn`, `.gd`, `.uid`, arquivos `.import` e `project.godot`. Os colegas podem clonar e abrir o projeto sem instalar dependências adicionais além do Godot.

Se usar o ZIP em um repositório já existente, copie os arquivos preservando outras alterações. O envio de commit e push deve ser feito no branch escolhido pela equipe. Este pacote não pressupõe que houve publicação no GitHub.

## Validação

Após importar as imagens no editor, o teste funcional pode ser executado pelo terminal:

```sh
godot --headless --path . --script res://demo/verificar.gd
```

Ele carrega as 16 cenas e 64 animações, verifica as texturas, observa o avanço dos frames, troca os personagens da galeria e simula movimento para frente/costas e parada. Não é uma avaliação automática da qualidade artística.

## Referências

Arte gerada a partir do elenco da primeira entrega e dos documentos DOCX do projeto. As costas são interpretações novas consistentes com as roupas. O PDF de storyboards não foi inspecionado devido ao limite de transferência; os protagonistas continuam como propostas originais.

## Produção de vídeos

A skill [Game Pitch Video Director](.agents/skills/game-pitch-video/SKILL.md) reúne as instruções para criar trailers narrativos de 60 segundos, investigar os materiais do jogo, distinguir imagens conceituais de gameplay real e validar a exportação final.
