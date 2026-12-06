# DuelLanguage — regras e mecânicas

Este documento reúne a visão geral da versão jogável e o briefing da próxima mudança. Antes de implementar uma mudança grande, registre aqui ou em um briefing vinculado o que o jogador faz hoje, o que deve mudar e como a nova versão será testada.

## Versão de referência — A Ponte de Tinta

Na [versão original da Ponte de Tinta](https://github.com/paulomiguelmg/DuelLanguage/commit/9fd13b4ea8d597df66817ede9bf634cac61bd5ab), aberta por `Bridge.tscn`, o duelo é para um jogador, em uma arena ilustrada em 2D, com seis cartas e criaturas animadas por poses. A interface está em português e as ordens são montadas em inglês.

1. O jogador começa com **Invocação** e monta **Summon the guardian**.
2. O objetivo é proteger o cristal durante três ondas. Cada raposa que chega tira dois pontos de integridade.
3. A câmera lenta dá tempo para montar a ordem enquanto a arena continua ativa. O botão no topo permite alternar para tempo real.
4. A vitória desbloqueia **Repel the foxes** para a revanche. A carta fica salva no perfil local.

## Briefing da próxima versão — Treino de can e Barreira de Tinta

O [teste anterior](https://github.com/paulomiguelmg/DuelLanguage/commit/e9906ee2969b8b7a6c5c586a3ac01ecbdefe7e3b) colocava a lição entre a invocação e a primeira onda. O feedback do jogador foi separar a explicação da partida e ligar a estrutura gramatical a um poder específico.

- **Treino.** O menu da Ponte de Tinta oferece **Treino** e **Iniciar duelo**. No treino, o jogador ouve e lê **The guardian can block the foxes.** e aprende a usar **can** seguido de um verbo na forma base. Pode montar a frase da carta sem ondas ou cronômetro.
- **Duelo.** A invocação dá início às ondas. A carta azul **Barreira de Tinta** aparece à direita na mesma mão das demais cartas e usa a mesma montagem do treino e aciona uma barreira animada no meio da ponte. As raposas param na barreira por até quatro segundos de combate. A recarga de doze segundos começa ao ativar a carta.
- **Decisão tática.** Ativar cedo demais pode desperdiçar o efeito. Posicionada no meio da ponte, a barreira ganha tempo para o Guardião interceptar as raposas. A muralha tem sete fileiras curvas de blocos de energia azul com juntas luminosas e ameias no topo. O ponto de impacto acende quando uma raposa alcança a barreira. A frase comunica a capacidade que o poder realiza.
- **Validação.** Entrar e sair do treino sem iniciar ondas, corrigir a ordem dos blocos, jogar desde o início sem lição obrigatória, verificar a barreira no caminho central e lateral e confirmar duração e recarga. O teste com jogadores deve observar se a lição ajuda a usar a carta e se o duelo fica mais fluido.

O teste automatizado incluiu entrada e saída do Treino, correção dos blocos, duração e recarga da barreira, bloqueio nas duas rotas e o progresso da coleção. O teste do ritmo e da leitura no celular continua pendente.

### Progressão das cartas

A cor sinaliza a complexidade do inglês e vem acompanhada de um rótulo, como **Pergunta** ou **Condição**. O poder da carta tem indicação própria. Uma carta com uma frase simples pode continuar valiosa em um baralho avançado.

| Faixa proposta | Estruturas | Exemplo de aplicação |
|---|---|---|
| Azul-claro | Ordens, afirmações e negações curtas | **Summon the guardian.** invoca o guardião. **The bridge is closed.** ativa uma barreira. |
| Azul médio | Perguntas diretas e formas verbais ligadas ao que acontece na arena | **Can the foxes cross the bridge?** revela uma rota. **The foxes are crossing the bridge.** marca uma ameaça em movimento. |
| Azul-escuro | Condições, perguntas indiretas e perguntas negativas | **If they cross the bridge, raise the shield.** prepara uma reação. **Tell me where the foxes are hiding.** revela uma emboscada. |

As faixas são uma proposta de progressão. Considere também o vocabulário, o tamanho da frase e o contexto. Uma pergunta curta com **can** pode ser mais fácil do que uma afirmação longa. Perguntas negativas pedem um contexto que ensine seu uso, como **Can't the guardian block it?** quando o personagem esperava que o guardião conseguisse bloquear.

## Teste isolado — Reconhecimento

A [cena de teste](../prototipos/reconhecimento/project.godot) demonstra a lição com três exemplos narrados por voz sintética, a montagem por blocos, a correção da ordem e a revelação da rota antes da defesa. Abra o projeto e pressione **F5**. A onda pode vir pela ponte ou pela margem. O jogador pode usar a carta ou posicionar o guardião diretamente. Se proteger o cristal, pode jogar a revanche, que apresenta uma pergunta diferente sem o modelo.

A cena usa uma representação simplificada da arena e testa uma onda por tentativa. A cena registra o teste da ideia antes da integração com o duelo original. O fluxo passou em verificação automatizada no Godot. A interação por toque e a qualidade da narração ainda precisam de teste com jogadores.

## Formato para as próximas mudanças grandes

Antes de alterar o jogo, documente o seguinte.

1. **Visão geral atual.** Resuma o objetivo do duelo, o fluxo do jogador, as regras, as cartas, o ritmo e a progressão que a mudança pode afetar.
2. **Proposta e escopo.** Descreva o que muda na prática, com um exemplo de ação, frase e efeito. Identifique as decisões em aberto.
3. **Objetivo de aprendizado.** Registre a estrutura trabalhada, como ela é apresentada e em que nova situação o jogador pode reaplicá-la.
4. **Validação.** Defina o que observar no duelo, na revanche e no celular, conforme o escopo. Depois de testar, registre a regra que entrou no jogo e o que o teste mostrou.
