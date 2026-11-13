# Interface — texturas independentes

PNGs RGBA transparentes, com paleta azul/verde/laranja e contornos escuros:

| Arquivo | Dimensões |
| --- | --- |
| slot_transporte.png |96×96|
| balao_pedido.png |192×128|
| seta_urgencia.png |64×64|
| vento_aracati.png |64×64|
| coracao_saude.png |64×64|
| livro_educacao.png |64×64|
| sanfona_cultura.png |64×64|
| paciencia_moldura.png |192×64|
| paciencia_verde.png |156×24|
| paciencia_amarela.png |156×24|
| paciencia_vermelha.png |156×24|

Use o slot para representar o único item transportado. O slot vazio já tem fundo azul e não contém componentes. O balão está vazio para receber ícones como nós separados; a cauda aponta para o aluno. Escale as texturas para o HUD da resolução640×360 e use filtro Nearest.

A moldura de paciência tem centro transparente. O preenchimento pode ser usado numa TextureProgressBar de156×24, aproximadamente na posição(18,20) de um Control com a moldura192×64. Ajuste a posição no editor conforme a composição final. Verde/amarelo/vermelho têm a mesma forma e alfa; são variantes visuais, não definem limiares de paciência. O estado crítico deve também usar símbolo/seta, sem depender apenas de cor.

Estas são texturas de apresentação: não implementam HUD, inventário, paciência ou regras de urgência.
