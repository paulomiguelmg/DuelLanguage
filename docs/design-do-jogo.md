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

## Versão para teste — uma escolha difícil na segunda onda

Na versão `fbff57d`, a Barreira dura quatro segundos, o Guardião pode perseguir alvos automaticamente e a vitória libera Repulsão. O teste do duelo já demonstra uma vitória com Invocação e Perseguição. Isso torna a abertura acessível, mas deixa uma pergunta de design: em que situação vale trocar de ordem? Além disso, repetir os mesmos três blocos na mesma carta permite memorizar uma sequência. A revanche é a oportunidade de verificar se o jogador entendeu a frase.

A versão de teste inclui as três etapas abaixo. Na segunda onda, o aviso permanece no portal por 4,5 segundos depois da entrada da batedora. Os três reforços começam a entrar ao fim desse intervalo, separados por 0,55 segundo. A Barreira mantém seus quatro segundos de duração. No Treino, o botão Repetir reinicia a simulação com duas raposas. A vitória libera o estudo e o uso de Repulsão no mesmo perfil.

### Experiência para testar

1. **Treino opcional.** Depois de ouvir e montar *The guardian can block the foxes*, solte duas raposas de treino. Deixe o jogador ver uma delas parar e experimentar a carta novamente, sem dano ao cristal. Ele aprende tanto o inglês quanto o alcance do poder.
2. **Segunda onda.** Uma raposa isolada cruza o meio da ponte. Atrás dela, o portal anuncia um grupo por meio de silhuetas visíveis antes da chegada. Perseguir a primeira ameaça, recuar para o cristal ou erguer a muralha diante do grupo são decisões com consequências diferentes. Ajuste o intervalo de entrada até que pelo menos duas estratégias sejam viáveis. Preserve a primeira onda como referência para comparar a dificuldade.
3. **Erro durante o combate.** Mantenha os blocos selecionados e permita retirar só o trecho errado. Reserve a explicação e a narração para o Treino. Confira no celular se ainda dá para ver o grupo se aproximando enquanto a mão monta a frase.
4. **Revanche.** Use o desbloqueio de Repulsão para experimentar uma segunda aplicação de *can*: *The guardian can repel the foxes.* Bloquear segura o grupo no lugar, repelir devolve distância quando ele já atravessou a muralha. O Treino apresenta o verbo novo. Na revanche, retire a frase-modelo e observe qual poder o jogador escolhe. A forma proposta para Repulsão modifica a ordem atual *Repel the foxes* e pode ser testada após a vitória.

### Progressão depois da primeira experiência

Nos duelos livres, apresente a carta que pode ser conquistada e a estrutura praticada antes de começar. Uma primeira vitória concede a carta e a revanche oferece uma situação favorável para experimentá-la. Na campanha, a libertação da Deusa das Palavras pode avançar quando um guardião é vencido aplicando uma família de estruturas em contexto. Perguntas servem para descobrir informação, e condicionais permitem preparar uma reação futura. Amplie o baralho quando houver uma decisão de combate distinta para a nova estrutura.

### Como decidir se vale implementar mais

Compare a segunda onda atual com a variante usando a mesma mão, integridade e duração de barreira. Comece com jogadores iniciantes em inglês. Observe se percebem o anúncio, que ordem escolhem e se conseguem explicar o resultado. Em seguida, experimente a variante de Repulsão e observe se conseguem montar a nova frase sem modelo e escolher quando usá-la. Se a montagem estiver correta, mas o efeito surpreender o jogador, revise a comunicação visual ou o vocabulário. Se ele entender a ameaça e ainda assim sempre vencer deixando Perseguição ativa, revise a onda. Esses são critérios de um teste futuro.

## Formato para as próximas mudanças grandes

Antes de alterar o jogo, documente o seguinte.

1. **Visão geral atual.** Resuma o objetivo do duelo, o fluxo do jogador, as regras, as cartas, o ritmo e a progressão que a mudança pode afetar.
2. **Proposta e escopo.** Descreva o que muda na prática, com um exemplo de ação, frase e efeito. Identifique as decisões em aberto.
3. **Objetivo de aprendizado.** Registre a estrutura trabalhada, como ela é apresentada e em que nova situação o jogador pode reaplicá-la.
4. **Validação.** Defina o que observar no duelo, na revanche e no celular, conforme o escopo. Depois de testar, registre a regra que entrou no jogo e o que o teste mostrou.

## Briefing proposto — Santuário das Palavras e Pátio do Guardião

Hoje o jogador abre a ponte e escolhe o duelo de três ondas ou o treino de uma carta. A proposta dá a cada escolha um lugar no mundo da Deusa das Palavras.

**Tela inicial.** Em uma composição horizontal, o Guardião está junto a um cristal apagado da Deusa. Ao fundo, a ponte iluminada convida ao duelo. Duas ações grandes ficam visíveis desde o primeiro toque: **Duelar** abre a ponte e **Treinar** abre o pátio. O cristal conta a história pela imagem. O jogador pode entrar direto na partida. Essa primeira versão pode reaproveitar a ponte, o cristal e o Guardião.

**Área de treino.** O pátio abre com a Barreira de Tinta selecionada. A carta mostra seu poder e a lição “Expressar capacidade com can”. O jogador ouve *The guardian can block the foxes*, monta a frase em blocos e escolhe quando soltar duas raposas. A câmera enquadra a muralha e a primeira raposa que para diante dela. O cristal está protegido durante o exercício. Há ações para repetir, trocar de carta e voltar ao santuário.

**Segundo exercício.** Antes da primeira vitória, a carta Repulsão aparece como silhueta com a indicação “Conquiste ao vencer o duelo da ponte”. Depois da vitória, o pátio propõe “As raposas passaram da muralha. Faça-as recuar”. O jogador troca *block* por *repel* para resolver o problema. Pode ouvir a frase se precisar. Assim, a mesma estrutura expressa duas capacidades com consequências visíveis.

**Teste no celular.** Entregue o aparelho em modo paisagem a alguém que nunca jogou. Peça que treine a Barreira e entre no duelo. Observe se encontra os dois destinos sem ajuda, se consegue ver a raposa parar enquanto toca nos controles e se escolhe Repulsão para recuperar espaço depois de desbloqueá-la. A posição dos botões e o enquadramento do impacto dependem desse teste.

**Versão implementada para teste.** A cena inicial continua sendo `Bridge.tscn`. O Santuário abre com o Guardião ao lado do cristal escurecido. No Pátio, montar a frase prepara o poder. **Soltar raposas** inicia o exercício, e a ativação fica a cargo do jogador. No desafio de Repulsão, as raposas começam do lado do cristal. **Repetir** prepara uma nova tentativa. Ao terminar um duelo, é possível jogar de novo, treinar ou voltar ao Santuário.

O teste automatizado percorreu os dois exercícios, a defesa da ponte, a vitória e o carregamento da carta desbloqueada. As duas telas foram conferidas em uma janela de 800 × 450. A leitura, o conforto dos botões por toque e a compreensão do objetivo ainda precisam de teste em aparelho físico.
