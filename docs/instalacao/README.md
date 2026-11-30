# Baixar e executar Caminhos da Unifor

Este repositório contém o projeto-fonte do jogo. Para executar esta versão, use o **Godot 4.7 Standard**, sem .NET, disponível na [página de download do Godot](https://godotengine.org/download/). O projeto foi testado com a versão 4.7.2. Não é necessário instalar Python ou dependências de programação para jogar.

## Opção 1 — Baixar ZIP pelo GitHub

1. Abra [zMarcio/Sprits-cd](https://github.com/zMarcio/Sprits-cd).
2. Clique em **Code → Download ZIP**. Também é possível [baixar o ZIP do main diretamente](https://github.com/zMarcio/Sprits-cd/archive/refs/heads/main.zip).
3. Extraia **toda a pasta**. Mantenha `project.godot`, `scripts/`, `scenes/`, `data/`, `assets/`, `audio/`, `backgrounds/` e `personagens/` juntos.
4. Abra o Godot e clique em **Importar / Import**. Escolha `project.godot` dentro da pasta extraída.
5. Aguarde a importação das imagens e do áudio. Pressione **F5** para abrir o jogo.

Se o navegador pedir autenticação, entre na conta que tem acesso ao repositório. Baixar somente `project.godot` não traz os outros arquivos necessários.

## Opção 2 — Clonar com Git

```sh
git clone https://github.com/zMarcio/Sprits-cd.git
cd Sprits-cd
git rev-parse --short HEAD
```

Importe `project.godot` no Godot e pressione F5. Para atualizar uma cópia sem alterações locais:

```sh
git pull --ff-only origin main
```

Se houver alterações locais, preserve seu trabalho antes de atualizar. Não use reset forçado para seguir este guia.

## Começar uma partida

1. Escolha **Jogar / Continuar**.
2. Selecione Normal ou Tranquilo, individual ou cooperativo, protagonista e controles.
3. Abra a Biblioteca no mapa e confirme a orientação do Chanceler.
4. Colete componentes, deposite na mesa, retire o kit pronto e entregue ao primeiro aluno da fila correspondente.

| Ação | P1 no teclado | P2 no teclado | Gamepad associado |
| --- | --- | --- | --- |
| Mover | WASD | Setas | Analógico esquerdo / direcional |
| Interagir | E | Enter | A |
| Descartar | Q | Shift direito | X |
| Acolher | Espaço | Ctrl direito | Y |
| Pausar | Esc | Esc | Start |

Com as mãos livres junto da mesa, **toque** em interação para selecionar um item e **segure 0,4 s** para retirá-lo. Cada jogador transporta um único item. No cooperativo existem duas mesas compartilhadas. Receitas completas estão disponíveis no menu de pausa.

O Modo Tranquilo não tem limite de tempo da rodada. Ele mantém pins, fases liberadas e recordes separados do Normal. As fases seguintes são liberadas após concluir a anterior.

## Identificar a versão para um relato

- **Clone:** execute `git rev-parse --short HEAD` e informe o resultado na issue.
- **ZIP do main:** informe a data do download e, se possível, o commit exibido no topo da [página do repositório](https://github.com/zMarcio/Sprits-cd).
- **Pacote de teste com `build-info.json`:** informe os dados desse arquivo. Se não houver hash de commit, diga isso; não adivinhe.

Anote também a versão exata do Godot, o sistema operacional, o modo, a fase e o controle utilizado.

## Onde ficam os saves

O projeto usa a pasta de dados do Godot chamada `CaminhosDaUnifor`, com `campanha.cfg` e `campanha.backup.cfg`. No editor, **Projeto → Abrir pasta de dados do usuário** permite localizá-la. Não apague o save para tentar reproduzir um defeito sem preservar uma cópia.

## Próximos passos

- [Roteiro para testar a versão integrada](../../tests/VALIDAR_INTEGRADO.md).
- [Como reportar um bug e associá-lo à spec correta](../bugs/README.md).
- [Abrir o formulário de bug no GitHub](https://github.com/zMarcio/Sprits-cd/issues/new?template=bug_report.yml).
- [Cobertura atual, parâmetros provisórios e limitações](../../specs/IMPLEMENTACAO_INTEGRADA.md).

A validação automatizada mais recente foi executada em Godot 4.7.2/Linux; versões anteriores do projeto foram testadas em 4.6.3/Linux e as features F10 e F11 em 4.7.1/Windows. Windows e gamepads físicos continuam sujeitos a teste. O relato deve indicar o ambiente em que o problema aconteceu.
