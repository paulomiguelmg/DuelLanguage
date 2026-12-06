# DuelLanguage — A Ponte de Tinta

Protótipo para um jogador em Godot 4.4 ou superior, com arena ilustrada em 2D, criaturas animadas por poses e seis cartas com arte própria. A interface está em português e as ordens são dadas em inglês.

## Jogar

Baixe este projeto, extraia o ZIP, importe `project.godot` no Godot e pressione **F6** com Bridge.tscn aberta ou **F5** para iniciar o projeto.

Escolha **Iniciar duelo**, clique em **Invocação** e forme **Summon the guardian**. Clique em cartas para montar ordens com o mouse. A câmera lenta reduz o ritmo da simulação durante a montagem. O botão no topo alterna com o tempo real.

Proteja o cristal durante três ondas. Cada raposa que chega tira dois pontos de integridade. A vitória desbloqueia **Repel the foxes** para a revanche e salva a carta no perfil local do jogo.

## Testar a carta Reconhecimento

Depois de invocar o Guardião, ouça os três exemplos com **can** e prossiga para a onda. Antes que apareça a primeira raposa, escolha **Reconhecimento** e monte **Can the foxes cross the bridge?**. Toque em um bloco selecionado para removê-lo. A resposta revela se a onda segue pela ponte ou pelos caminhos laterais. Na revanche, a carta propõe uma pergunta diferente sobre o Guardião.
