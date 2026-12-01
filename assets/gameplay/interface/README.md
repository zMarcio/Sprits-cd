# Interface — ícones de eventos e áreas

Quatro PNGs RGBA transparentes de 64×64, usados pelo HUD das fases:

- `vento_aracati.png`: aviso de rajada dos Ventos do Aracati.
- `coracao_saude.png`: área de Saúde.
- `livro_educacao.png`: área de Educação.
- `sanfona_cultura.png`: área de Cultura.

Use filtro Nearest. As barras de paciência, o balão de pedido, a seta de urgência e o espaço de transporte são desenhados por código em `scripts/ui/atendimento_hud.gd`. Os PNGs antigos desses elementos foram removidos por não serem usados e podem ser recuperados no commit `4aacf30`.
