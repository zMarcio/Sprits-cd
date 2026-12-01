# Caminhos da Unifor — O Desafio do Conhecimento

Jogo 2D de gerenciamento casual, feito em Godot, em que um ou dois jogadores montam kits e atendem alunos da Unifor para salvar o Festival de Saúde e Cultura do campus.

Repositório: <https://github.com/zMarcio/Sprits-cd>

A entrega final para a disciplina (jogo, repositório e vídeo) está resumida em [ENTREGA.md](ENTREGA.md).

## Resumo para quem vai avaliar

- **Problema:** criar um jogo jogável do início ao fim que una mecânicas de atendimento sob pressão de tempo, temas da vida universitária (Medicina, Direito, Educação Física, Artes, ENADE e saúde mental) e estruturas de dados aplicadas.
- **Solução:** uma campanha com quatro fases no campus (Biblioteca, Parque/Praça, Espaço Cultural e Festival). Em cada fase o jogador coleta componentes, monta kits numa mesa e entrega cada kit ao primeiro aluno da fila certa antes que a paciência acabe.
- **Algoritmos implementados à mão:** filas FIFO, min-heap de urgência, A* com cache para a rota dos alunos, BFS para liberar as fases, hash canônico de receitas, validação de dependências com Kahn e pilha para a navegação entre telas.
- **Resultado:** o jogo abre sem erros, e as quatro fases podem ser concluídas e salvas. Mais de 3.700 verificações automatizadas passam na versão atual, incluindo um teste que percorre o ciclo coletar → montar → entregar e a conclusão das quatro fases (veja [Como verificar](#como-verificar)).

## O que foi entregue

**Jogo final e funcional**

- **Campanha completa** com quatro fases liberadas em sequência, metas de pontos, cronômetro, pins culturais e recordes. O fluxo está em [`scripts/jogo/jogo.gd`](scripts/jogo/jogo.gd) e as fases em [`data/fases.json`](data/fases.json).
- **Mecânica central de atendimento:** cada jogador carrega um item por vez, deposita componentes na mesa, o kit é montado automaticamente quando a receita fica completa e é entregue no passa-pratos. As regras estão em [`scripts/jogo/rodada.gd`](scripts/jogo/rodada.gd) e as 7 receitas em [`data/catalogo.json`](data/catalogo.json).
- **Três filas de alunos** com paciência individual, alunos ansiosos (ENADE) e distribuição pela fila menos ocupada.
- **Eventos:** rajadas de vento com aviso que empurram o jogador e trocam componentes, e um veterano rival que bagunça as bancadas e pode ser afastado.
- **Acolhimento:** a partir da segunda fase, um aluno com pouca paciência pode ser acolhido para não abandonar a fila.
- **Pontuação** com combo e penalidades: −10 pontos por entrega errada e −20 por aluno que desiste.
- **Dois modos:** Normal (com cronômetro) e Tranquilo (sem cronômetro), cada um com seu próprio progresso.
- **Cooperativo local** para dois jogadores, no teclado ou em gamepads ([`scripts/jogador/`](scripts/jogador/)).
- **Interface:** menu inicial animado, preparação da dupla, mapa do campus, HUD de atendimento, pausa com receitas, álbum de pins e opções com remapeamento de teclas, escala de interface de 100/125/150%, paleta alternativa e efeitos reduzidos ([`scripts/ui/`](scripts/ui/)).
- **Save** com arquivo de backup e recuperação de arquivo corrompido ([`scripts/jogo/progresso.gd`](scripts/jogo/progresso.gd)).
- **Arte e áudio:** 16 personagens animados ([`personagens/`](personagens/README.md)), cenários, itens e sons originais sintetizados ([`audio/`](audio/ORIGEM.md)).

**Documentação de projeto**

- [Especificações](specs/README.md) das dez áreas do jogo, com as [decisões de design](specs/decisions.md) que substituíram partes do GDD original.
- [Documentos originais do projeto](docs-inicio/): o GDD e o documento narrativo com os 57 storyboards, em `.docx`. Há também [extratos em Markdown](specs/sources/) com cada parágrafo numerado.
- [Evidências de teste](docs/auditorias/2026-11-15/README.md) com capturas renderizadas.
- [Trailer conceitual](videos/README.md) de 60 segundos.

### Fora do escopo e próximos passos

- Não foi testado no Windows nem com gamepads físicos. Os testes rodaram em Linux, e os gamepads foram simulados.
- Os diálogos são apenas em texto, sem dublagem.
- Não há executável nativo no repositório. O jogo é aberto pelo Godot ou exportado como explicado abaixo.
- Os valores de balanceamento e de acolhimento são provisórios e estão em [`data/ajustes.json`](data/ajustes.json).
- O inventário de três itens e a montagem em etapas descritos no GDD original foram substituídos por decisão de design (DEC-18): um item por jogador e montagem direta na mesa.

### Diferenças em relação ao GDD

O jogo segue o [GDD original](docs-inicio/), mas algumas regras foram alteradas durante o desenvolvimento. Cada mudança está registrada em [`specs/decisions.md`](specs/decisions.md), e a DEC-91 consolida como pilha, DAG e chegadas ficaram na versão entregue:

- **Número de fases:** o GDD previa 10 fases (três em cada área e o Festival). O jogo tem quatro, uma por área, com dificuldade crescente (DEC-45).
- **Inventário:** o GDD previa uma pilha de três itens com "desfazer". O jogo usa um item por jogador e a montagem em mesas, no estilo de cozinha cooperativa (DEC-18). A pilha continua presente na navegação entre telas.
- **Receitas por etapas (DAG e Kahn):** com a montagem direta não existem itens intermediários. O algoritmo de Kahn valida o grafo componente → kit ao carregar as receitas, mas não gera etapas de jogo (DEC-28).
- **Chegada dos alunos:** o GDD previa um processo de Poisson. O jogo sorteia o intervalo entre chegadas dentro de limites por fase, para manter o ritmo previsível (DEC-32). Esse sorteio não é um processo de Poisson.
- **Paciência:** o GDD previa uma queda exponencial. O jogo usa 60 segundos por aluno, reduzidos para 30 segundos no final da rodada Normal, o que deixa o tempo restante mais fácil de ler (DEC-87).
- **Ação de Saúde:** o GDD previa encaminhar o aluno ao Parque Esportivo. O jogo usa a ação "acolher", que salva um aluno quase sem paciência a partir da segunda fase. Os valores dessa ação ainda são provisórios.

## Como rodar

**Pré-requisito:** [Godot Engine 4.7](https://godotengine.org/download/), versão Standard (sem .NET). O projeto foi testado com a 4.7.2. Não há outras dependências nem variáveis de ambiente.

1. Clone o repositório (ou baixe o ZIP em **Code → Download ZIP** e extraia a pasta inteira):

   ```sh
   git clone https://github.com/zMarcio/Sprits-cd.git
   cd Sprits-cd
   ```

2. Abra o Godot, clique em **Importar**, escolha o arquivo `project.godot` e aguarde a importação das imagens.
3. Pressione **F5** para jogar. O jogo abre em tela cheia.

Também é possível abrir direto pelo terminal: `godot --path .` (se o Godot estiver instalado pelo Flatpak, use `flatpak run org.godotengine.Godot --path .`).

**Controles**

- Jogador 1: **WASD** move, **E** interage, **Q** descarta e **Espaço** acolhe.
- Jogador 2: **setas** movem, **Enter** interage, **Shift direito** descarta e **Ctrl direito** acolhe.
- Gamepad: analógico ou direcional move, **A** interage, **X** descarta, **Y** acolhe e **Start** pausa.
- Junto da mesa e com as mãos livres, toque em interagir para escolher o item e segure por 0,4 s para retirá-lo.
- **Esc** abre a pausa, as receitas e as opções.

**Roteiro de uma partida:** Jogar → escolher modo, dupla e controles → mapa → Biblioteca → ler a orientação do Chanceler → coletar, montar e entregar até a meta. O roteiro detalhado para testar está em [`tests/VALIDAR_INTEGRADO.md`](tests/VALIDAR_INTEGRADO.md).

**Gerar um pacote do jogo:** o comando abaixo exporta o conteúdo para o arquivo `caminhos.pck` (cerca de 85 MB), na pasta acima do projeto. Ele roda com `godot --main-pack ../caminhos.pck`. Gerar um executável nativo exige instalar os templates de exportação do Godot 4.7.

```sh
godot --headless --path . --export-pack Linux ../caminhos.pck
```

## Como verificar

Os testes são scripts do próprio Godot e rodam sem janela. Cada um imprime `PASS` por verificação e termina com um resumo JSON contendo `"status":"passed"` e `"failures":[]`. Execute na raiz do projeto. Num clone novo, importe os recursos primeiro (leva alguns minutos na primeira vez):

```sh
godot --headless --path . --import
```

Depois rode as suítes:

```sh
godot --headless --path . --fixed-fps 60 --script res://tests/spec_01_test.gd               # 21 verificações: movimento, colisão e cooperativo
godot --headless --path . --script res://tests/integracao/modelos_test.gd                    # 50: receitas, filas, heap, A*, BFS e save
godot --headless --path . --fixed-fps 60 --script res://tests/integracao/cena_test.gd        # 31: ciclo completo e conclusão das 4 fases
godot --headless --path . --fixed-fps 60 --script res://tests/integracao/opcoes_test.gd      # 8: opções, pausa e confirmação de saída
godot --headless --path . --fixed-fps 60 --script res://tests/features/f01_test.gd           # 1.101: layout top-down e filas
godot --headless --path . --fixed-fps 60 --script res://tests/features/f02_f04_test.gd       # 2.195: bancadas e escopo por mapa
godot --headless --path . --fixed-fps 60 --script res://tests/features/f02_movimento_test.gd # 122: partidas reais nos 4 mapas
godot --headless --path . --fixed-fps 60 --script res://tests/features/f05_f06_test.gd       # 173: entrega e coleta
godot --headless --path . --script res://demo/verificar.gd                                   # galeria dos 16 personagens
```

As regressões das correções A01 a A07 ficam em `tests/correcoes/` e rodam da mesma forma, por exemplo `res://tests/correcoes/a01_test.gd`.

Observações:

- Alguns testes regravam os arquivos `*_resultado.json` com a versão do Godot usada. Isso é esperado.
- As capturas de tela já geradas estão em [`tests/evidencias/`](tests/evidencias/) e em [`docs/`](docs/auditorias/2026-11-15/README.md). Para gerá-las de novo é preciso uma sessão gráfica: `godot --path . --audio-driver Dummy --fixed-fps 60 --script res://tests/integracao/visual_test.gd`.
- Os testes automáticos não substituem jogar: Windows, gamepads físicos e o equilíbrio de dificuldade dependem de teste humano.

## Estrutura do projeto

```text
project.godot          # Configuração do Godot; cena inicial scenes/jogo/campanha.tscn
scenes/                # Cenas: campanha (jogo) e sala de validação da Spec 1
scripts/
  jogo/                # Regras da rodada, receitas, filas, A*, heap, save e cena da fase
  jogador/             # Movimento, controles e cooperativo
  ui/                  # Menus, mapa, HUD, pausa e estilo visual
data/                  # Fases, receitas, pins e parâmetros de balanceamento (JSON)
personagens/           # 16 personagens com sprites e animações
assets/                # Itens, móveis, interface, logo e mapa do campus
backgrounds/           # Fundos dos quatro locais
audio/                 # Música e efeitos sintetizados
demo/                  # Galeria de personagens e sua verificação
tests/                 # Testes automatizados, resultados JSON e capturas
specs/                 # Especificações, decisões de design e extratos do GDD
docs-inicio/           # GDD e documento narrativo originais (.docx)
docs/                  # Arquitetura, instalação, guia de bugs e evidências de testes
videos/                # Trailer conceitual
.github/               # Modelos de issue e pull request
```

Uma descrição de cada módulo está em [`docs/arquitetura.md`](docs/arquitetura.md).

## Decisões técnicas

- **Godot com GDScript e renderer Compatibility:** é gratuito, exporta para Linux e Windows e roda em máquinas modestas, como as de laboratório.
- **Algoritmos próprios:** A*, heap e BFS foram escritos à mão (sem `AStarGrid2D`) porque demonstrar estruturas de dados era um requisito do projeto. O teste de navegação compara o custo do A* próprio com o do Godot.
- **Regras separadas do desenho:** `rodada.gd` não depende da cena, o que permite testar as regras sem abrir janela.
- **Dados em JSON:** fases e receitas ficam em `data/`, então o balanceamento muda sem mexer no código.
- **Desenvolvimento guiado por especificações:** cada regra tem uma spec e uma decisão registrada, e cada correção aponta para uma issue e um teste.

## Documentação adicional

- [Arquitetura e fluxo do jogo](docs/arquitetura.md)
- [Guia de instalação detalhado](docs/instalacao/README.md)
- [Roteiro de teste manual](tests/VALIDAR_INTEGRADO.md)
- [Especificações](specs/README.md), [decisões de design](specs/decisions.md) e [cobertura implementada](specs/IMPLEMENTACAO_INTEGRADA.md)
- [Como reportar bugs](docs/bugs/README.md) e [como contribuir](CONTRIBUTING.md)
- [Personagens e galeria](personagens/README.md) e [assets de gameplay](assets/gameplay/README.md)

## Autores

- Carlos Huan
- Eugenio
- Márcio Paulo
- Samuel De Francesco

Universidade de Fortaleza (Unifor).
