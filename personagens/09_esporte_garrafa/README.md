# Esporte · garrafa

`spritesheet.png`: imagem original transparente exclusiva deste personagem, seis poses.
Linha superior: frente (parado, passo 1, passo 2). Linha inferior: costas (parado, passo 1, passo 2).

Arraste `personagem.tscn` para uma cena do Godot 4.3+. Ou atribua `animacoes.tres` ao campo Sprite Frames de um AnimatedSprite2D.
Cada pose também está separada como recurso AtlasTexture `.tres`, sem duplicar a imagem.
`regioes.json` registra os recortes. Os recursos compensam margens para manter centro e pés alinhados.
Para modificar a imagem, mantenha as regiões ou ajuste os AtlasTexture correspondentes.
