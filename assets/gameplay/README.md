# Assets de gameplay — Caminhos da Unifor

Esta pasta contém apenas a arte que o jogo carrega. Tudo é PNG RGBA transparente, para usar com filtro Nearest.

## Conteúdo

- `componentes/`: 15 componentes de 128×128 (12 do GDD e 3 do kit ENADE). Os caminhos estão em `data/catalogo.json`.
- `kits/`: 7 kits de 128×128, um por receita, incluindo o Kit de Preparação para o ENADE (DEC-24).
- `interface/`: 4 ícones de eventos e áreas usados pelo HUD. Veja [interface/README.md](interface/README.md).
- `mobiliario/topdown/`: a bancada de coleta vista de cima (F06). Veja [o README](mobiliario/topdown/README.md).
- `entrega/`: o passa-pratos visto de cima (F05/DEC-73) e sua reutilização no revestimento da parede (DEC-74). Veja [o README](entrega/README.md).
- `manifest.json`: nome, dimensões, origem do recorte e SHA-256 de cada componente, kit e ícone.

A mesa de montagem, o balcão, as filas, as barras de paciência e a seta de urgência são desenhados por código em `scripts/jogo/` e `scripts/ui/`, sem PNG próprio.

## Origem

A arte foi criada com geração de imagem e recortada e normalizada mecanicamente com ImageMagick, sem logotipos oficiais. As folhas originais de geração, a galeria de conferência, o script de recorte e as variantes que deixaram de ser usadas (móveis frontais, bancadas de montagem, esteira, janela frontal, barras de paciência, balão e slot) foram removidos do repositório. Todos podem ser recuperados no histórico do Git, no commit `4aacf30`. O campo `fonte` do `manifest.json` aponta para essas folhas originais.

## Regras de jogo

As regras de transporte, montagem e entrega estão implementadas em `scripts/jogo/rodada.gd` e descritas na [spec 02](../../specs/02-inventario-e-atendimento.md).
