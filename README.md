# DuelLanguage — A Ponte de Tinta

A [campanha dos quatro mundos](docs/mundos-e-tutorial.md) tem oito etapas. No [mapa](docs/capturas/mapa.png), escolha **Pátio do Guardião → Iniciar tutorial** para descobrir como montar frases e ativar cartas. **Testar chefe** abre a [Raposa do Eclipse](docs/capturas/chefe.png) sem alterar o progresso.

Na campanha, vencer o chefe no Posto de Vigia abre A2. O Porto da Névoa, o Arquivo dos Ecos e o Portão do Santuário estreiam com uma missão cada. O avanço segue de A1 até B2.

Protótipo para um jogador em Godot 4.4 ou superior, com arena ilustrada em 2D, criaturas animadas por poses e seis cartas com arte própria. A interface está em português e as ordens são dadas em inglês.

## Atualizar a cópia local

Com o Git instalado, clone o projeto uma vez com `git clone -b dev https://github.com/paulomiguelmg/DuelLanguage.git`. Se você já clonou o repositório e ainda não vê os scripts, execute `git switch dev` e depois `git pull --ff-only origin dev` na pasta do projeto.

Salve o trabalho no Godot. No Windows, dê dois cliques em **Atualizar.bat** ao lado de `project.godot`. No Linux ou macOS, execute `./Atualizar.sh` no terminal. O script muda para a `dev`, baixa a atualização e mostra o último commit. Ele para se detectar mudanças em arquivos rastreados ou se o avanço exigir mesclar históricos. Cópias extraídas de um ZIP não têm o histórico do Git.

## Jogar

Baixe este projeto, extraia o ZIP, importe `project.godot` no Godot e pressione **F6** com Bridge.tscn aberta ou **F5** para iniciar o projeto.

A jornada começa no mapa. Para abrir o duelo avulso, escolha **Modos de jogo → Duelar**, clique em **Invocação** e forme **Summon the guardian**. Clique em cartas para montar ordens com o mouse. A câmera lenta reduz o ritmo da simulação durante a montagem. O botão no topo alterna com o tempo real.

Proteja o cristal durante três ondas. Cada raposa que chega tira dois pontos de integridade. A vitória desbloqueia **Repulsão** para a revanche e salva a carta no perfil local do jogo.

## Treino e Barreira de Tinta

Em **Modos de jogo**, escolha **Treinar** para ouvir a frase **The guardian can block the foxes.** e praticar sua montagem. Volte ao menu para iniciar o duelo. Depois de invocar o Guardião, use **Barreira de Tinta**, a última carta azul à direita da mão, antes de as raposas cruzarem o meio da ponte. A frase ergue uma barreira por quatro segundos e inicia a recarga de doze segundos.

No treino, monte a frase, toque em **Soltar raposas** e escolha quando usar o poder contra duas raposas. **Repetir** permite tentar outro momento. Durante a segunda onda, observe as três silhuetas no portal depois da entrada da batedora. Após a primeira vitória, escolha **Treinar → Repulsão** para ouvir o verbo novo e depois experimente a carta na revanche.
