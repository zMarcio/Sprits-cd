# Personagens

Esta pasta contém os 16 personagens do jogo. Cada um fica em sua própria pasta, com uma folha de sprites de frente e costas e um ciclo curto de caminhada. A campanha usa esses sprites originais; os protagonistas são o Calouro e a Caloura.

## Elenco

- **01 a 04:** Calouro, Caloura, Chanceler e Veterano rival.
- **05 a 07:** Medicina com livro, Direito e Medicina com óculos.
- **08 a 10:** Educação Física com bola, garrafa e toalha.
- **11 a 13:** Praça com maçã, chá e cartilha de saúde.
- **14 a 16:** Artes com pincel, Design com cordel e Cultura com sanfona.

São 12 estudantes e 4 personagens centrais, totalizando 96 poses em 16 folhas.

## Conteúdo de cada pasta

```text
01_calouro/
  spritesheet.png      # PNG transparente exclusivo do personagem
  frente_parado.tres   # Poses individuais (AtlasTexture) que recortam o PNG
  frente_passo_1.tres
  frente_passo_2.tres
  costas_parado.tres
  costas_passo_1.tres
  costas_passo_2.tres
  animacoes.tres       # SpriteFrames com idle_down, walk_down, idle_up e walk_up
  personagem.tscn      # Cena com movimento e colisão nos pés
  regioes.json         # Coordenadas dos recortes
  README.md
```

As poses `.tres` referenciam o PNG sem duplicar pixels, então o PNG deve ficar junto delas. As margens dos recortes alinham o centro e a base dos pés. A caminhada roda a 7 quadros por segundo, na sequência passo 1 → parado → passo 2 → parado. Não há vistas laterais, corrida nem animações de interação desenhadas; os deslocamentos horizontais reutilizam a última orientação vertical.

## Galeria

A galeria `demo/galeria.tscn` mostra os 16 personagens. Abra a cena no editor e pressione **F6**. Clique em um personagem e use **WASD** ou as **setas** para andar; **Tab** seleciona o próximo e **V** alterna a galeria entre frente e costas.

A verificação automática da galeria carrega as 16 cenas e as 64 animações e simula o movimento:

```sh
godot --headless --path . --script res://demo/verificar.gd
```

## Reutilizar em outro projeto

Copie `scripts/personagem.gd` e as pastas desejadas de `personagens/`, mantendo os caminhos. Arraste `personagem.tscn` para a fase; a origem fica nos pés. Para usar como NPC, desmarque `Controlavel` e controle o deslocamento pelo seu código. Se quiser apenas o visual, atribua `animacoes.tres` ao campo **Sprite Frames** de um `AnimatedSprite2D`. As cenas reduzem os personagens para cerca de 84 pixels de altura; não use Hframes/Vframes, porque as AtlasTexture já compensam o alinhamento.

A arte foi gerada a partir do elenco da primeira entrega e dos documentos do projeto. As costas são interpretações novas, coerentes com as roupas.
