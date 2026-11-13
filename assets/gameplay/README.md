# Assets de gameplay — Caminhos da Unifor

Pacote atualizado: **39 PNGs individuais transparentes**, com galeria independente para Godot 4.

- 15 componentes (12 do GDD e 3 para alunos padrão/ENADE).
- 7 kits, incluindo Kit de Preparação para o ENADE aprovado.
- 6 móveis/variações: fonte, mesa, balcão e três variações genéricas da bancada de montagem.
- 11 elementos de interface.

## Usar no Godot

Copie `assets/gameplay` para a mesma posição na raiz do seu projeto. Arraste os PNGs para Sprite2D ou TextureRect. Use filtro Nearest. Componentes e kits têm128×128; na resolução interna640×360, exiba-os a32×32 ou64×64 conforme necessário. Móveis/estados têm192×128. Posicione o Sprite2D pela base e acrescente colisões e áreas de interação na implementação.

Abra `assets/gameplay/galeria/galeria.tscn` e pressione F6. O ZIP também contém um projeto separado para visualizar com F5; não substitua o project.godot do seu jogo ao copiar os assets.

## Decisões atuais da spec2

Cada jogador carrega um item. Componentes ficam na bancada; completar a receita correta faz autocraft. A receita ENADE aprovada é Bolsa reutilizável + Bloco de anotações + Guia de Preparação para o ENADE. Cada mesa comporta a receita inteira, e no cooperativo existem duas mesas utilizáveis pelos dois jogadores. Ao aproximar-se, a futura UI da bancada permitirá escolher qual item retirar. Uma entrega errada perde combo e pontos; o valor da perda e o destino do kit errado ainda serão definidos.

Essas são regras documentadas: o pacote contém arte e galeria, sem implementar inventário, UI de retirada, montagem, entrega ou pontuação.

## Três bancadas genéricas

Os arquivos ativos são `montagem/bancada_montagem_01.png`, `bancada_montagem_02.png` e `bancada_montagem_03.png`, todos192×128. O tampo é vazio e as variações são somente cosméticas. Sobreponha os componentes e resultados como sprites separados: a mesma mesa deve servir a Medicina, Direito, ENADE e qualquer receita aprovada. A arte não determina capacidade, tempo ou especialização de receita. Consulte `montagem/README.md`.

As versões anteriores com componente ou kit já desenhados no tampo permanecem no checkout como histórico e não são arquivos ativos do ZIP.

## Guia e kit ENADE

`componentes/guia_preparacao_enade.png` é o novo guia com checklist/lápis, sem texto ou logotipo oficial. `kits/kit_preparacao_enade.png` representa o kit cuja receita foi aprovada em DEC-24.

Os arquivos antigos `guia_festival.png` e `kit_preparacao_enade_proposta.png` ficam preservados no checkout para compatibilidade e histórico, mas não são itens ativos do manifesto nem entram no ZIP atualizado. Os originais de geração permanecem em `fontes/`, `source_furniture_ui/` e `montagem/fontes/`; não são dependências da galeria.

## Interface e origem

O slot é uma moldura para sobrepor o item carregado. O balão recebe ícones de pedido. A barra combina moldura e preenchimentos em três cores; veja `interface/README.md`.

Arte criada com image_gen e extraída/normalizada mecanicamente com ImageMagick. `manifest.json` contém os39arquivos ativos, dimensões, proveniência e SHA-256. Folhas originais e seus registros foram preservados; o ZIP leve contém apenas arte pronta, documentos e recursos da galeria.

## Arquivos individuais

| Categoria | Arquivo | Nome | Dimensões |
| --- | --- | --- | --- |
| componentes | [livro_biologia.png](componentes/livro_biologia.png) | Livro de Biologia | 128×128 |
| componentes | [estetoscopio.png](componentes/estetoscopio.png) | Estetoscópio | 128×128 |
| componentes | [vade_mecum.png](componentes/vade_mecum.png) | Vade Mecum | 128×128 |
| componentes | [caneta.png](componentes/caneta.png) | Caneta | 128×128 |
| componentes | [maca.png](componentes/maca.png) | Maçã | 128×128 |
| componentes | [agua.png](componentes/agua.png) | Água | 128×128 |
| componentes | [cha_camomila.png](componentes/cha_camomila.png) | Chá de Camomila | 128×128 |
| componentes | [cartilha_saude_mental.png](componentes/cartilha_saude_mental.png) | Cartilha de Saúde Mental | 128×128 |
| componentes | [xilogravura.png](componentes/xilogravura.png) | Xilogravura | 128×128 |
| componentes | [cordel.png](componentes/cordel.png) | Cordel | 128×128 |
| componentes | [sanfona.png](componentes/sanfona.png) | Sanfona | 128×128 |
| componentes | [zabumba.png](componentes/zabumba.png) | Zabumba | 128×128 |
| componentes | [bolsa_reutilizavel.png](componentes/bolsa_reutilizavel.png) | Bolsa reutilizável | 128×128 |
| componentes | [bloco_anotacoes.png](componentes/bloco_anotacoes.png) | Bloco de anotações | 128×128 |
| componentes | [guia_preparacao_enade.png](componentes/guia_preparacao_enade.png) | Guia de Preparação para o ENADE | 128×128 |
| kits | [kit_medicina.png](kits/kit_medicina.png) | Kit de Medicina | 128×128 |
| kits | [kit_direito.png](kits/kit_direito.png) | Kit de Direito | 128×128 |
| kits | [combo_energia.png](kits/combo_energia.png) | Combo Energia | 128×128 |
| kits | [kit_antiestresse.png](kits/kit_antiestresse.png) | Kit Antiestresse | 128×128 |
| kits | [varal_cordel.png](kits/varal_cordel.png) | Varal de Cordel | 128×128 |
| kits | [trio_forro.png](kits/trio_forro.png) | Trio de Forró | 128×128 |
| kits | [kit_preparacao_enade.png](kits/kit_preparacao_enade.png) | Kit de Preparação para o ENADE | 128×128 |
| mobiliario | [fonte_materiais.png](mobiliario/fonte_materiais.png) | Fonte de materiais | 192×128 |
| mobiliario | [mesa_montagem.png](mobiliario/mesa_montagem.png) | Mesa de montagem | 192×128 |
| mobiliario | [balcao_entrega.png](mobiliario/balcao_entrega.png) | Balcão de entrega | 192×128 |
| interface | [slot_transporte.png](interface/slot_transporte.png) | Espaço de transporte | 96×96 |
| interface | [balao_pedido.png](interface/balao_pedido.png) | Balão de pedido | 192×128 |
| interface | [seta_urgencia.png](interface/seta_urgencia.png) | Seta de urgência | 64×64 |
| interface | [vento_aracati.png](interface/vento_aracati.png) | Ventos do Aracati | 64×64 |
| interface | [coracao_saude.png](interface/coracao_saude.png) | Saúde | 64×64 |
| interface | [livro_educacao.png](interface/livro_educacao.png) | Educação | 64×64 |
| interface | [sanfona_cultura.png](interface/sanfona_cultura.png) | Cultura | 64×64 |
| interface | [paciencia_moldura.png](interface/paciencia_moldura.png) | Moldura de paciência | 192×64 |
| interface | [paciencia_verde.png](interface/paciencia_verde.png) | Paciência verde | 156×24 |
| interface | [paciencia_amarela.png](interface/paciencia_amarela.png) | Paciência amarela | 156×24 |
| interface | [paciencia_vermelha.png](interface/paciencia_vermelha.png) | Paciência vermelha | 156×24 |
| mobiliario | [bancada_montagem_01.png](montagem/bancada_montagem_01.png) | Bancada genérica 01 | 192×128 |
| mobiliario | [bancada_montagem_02.png](montagem/bancada_montagem_02.png) | Bancada genérica 02 | 192×128 |
| mobiliario | [bancada_montagem_03.png](montagem/bancada_montagem_03.png) | Bancada genérica 03 | 192×128 |

Nenhum commit ou push foi realizado. Arte e galeria não implementam gameplay.
