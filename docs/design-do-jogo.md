# DuelLanguage — regras e mecânicas

Este documento reúne a visão geral da versão jogável e o briefing da próxima mudança. Antes de implementar uma mudança grande, registre aqui ou em um briefing vinculado o que o jogador faz hoje, o que deve mudar e como a nova versão será testada.

O [briefing dos quatro mundos](mundos-e-tutorial.md) documenta a campanha de oito etapas disponível na dev, com tutorial narrativo, chefe de teste e missões de A1 a B2.

A [revisão de mecânicas e cartas](revisao-de-mecanicas-e-cartas.md) descreve o estado da campanha após a Margem do Rio e as prioridades para a próxima versão.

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

## Proposta de trilha de inglês no Pátio

O [briefing curricular](trilha-de-ingles.md) detalha os objetivos por faixa, os bancos de frases, a revisão entre sessões e a próxima unidade para o modo experimental.

Hoje o treino começa pela Barreira e permite estudar Repulsão após a primeira vitória. A proposta é abrir o Pátio com **Continuar a trilha** e **Praticar uma carta**. O primeiro caminho sugere o próximo desafio. O segundo atende quem acabou de ganhar uma carta ou quer testar um poder antes da revanche. Cada capítulo ensina o jogador a fazer algo que antes dependia de adivinhação ou ajuda.

| Etapa | O que o jogador aprende | Situação proposta |
| --- | --- | --- |
| Básico · Dar uma ordem | Reconhecer alvo e ação. Usar o imperativo. | Ouve *Guard the crystal*, identifica o cristal e vê o Guardião recuar até ele. Depois escolhe entre proteger e perseguir conforme a posição da raposa. |
| Básico · Dizer o que é possível | Formar afirmações e negações com *can* e *can’t*. | A Barreira usa *The guardian can block the foxes*. Para introduzir a negação, uma futura carta de selo impede uma ação da raposa com *The fox can’t cross the bridge*. |
| Básico a intermediário · Descobrir uma rota | Fazer perguntas de sim ou não e com *where*. | *Can the fox cross the river?* revela uma capacidade. *Where is the fox going?* revela o destino da batedora. A resposta orienta onde posicionar o Guardião. |
| Intermediário · Ler a próxima onda | Distinguir uma rotina, algo em curso, um evento passado e uma previsão. | O relatório do batedor mostra *The fox crossed the bridge* ou *The fox is crossing the bridge*. O jogador escolhe entre defender o cristal e interceptar na ponte. Em outra rodada, *The foxes will return* permite preparar o reforço. |
| Intermediário · Preparar uma reação | Ligar condição e consequência. | *If the fox crosses the bridge, raise the barrier* programa uma defesa contra o restante da onda. Mudar o gatilho muda quando o poder dispara. |
| Avançado · Investigar e rever decisões | Usar perguntas negativas para conferir expectativas, perguntas indiretas para investigar e hipóteses sobre o passado para analisar uma derrota. | Uma marca contradiz a rota prevista. *Didn't the fox cross the bridge?* confere a suspeita. *Find out where the fox went* envia o batedor atrás do destino real. No replay, *If we had guarded the crystal, we could have stopped the fox* permite testar a hipótese na mesma onda. |

**Ritmo da lição.** Primeiro o jogador ouve uma frase e vê sua consequência. Depois monta os blocos com ajuda. Por fim, recebe uma situação diferente e escolhe a frase pelo efeito desejado. Uma ordem correta que resolve outro problema deve produzir seu próprio efeito. O Pátio permite observar a consequência, tentar de novo ou pedir uma pista. No duelo, a carta conserva a mesma relação entre frase e poder.

**Progresso.** A primeira vitória continua concedendo Repulsão. O avanço na trilha depende de aplicar a estrutura em uma situação nova. Uma etapa concluída pode voltar como desafio curto em outra sessão. O tom de azul ajuda a localizar a dificuldade, acompanhado pelo nome da etapa e pelo objetivo escrito. A posição exata das perguntas negativas na sequência depende de quando o jogador já entende a expectativa que elas expressam.

**Primeiro recorte para testar.** Usar Invocação e Proteção para ensinar ação e alvo, depois Barreira para introduzir *can*. Ao desbloquear Repulsão, apresentar duas situações em ordem variável, com as raposas antes e depois da muralha. Observar se o jogador escolhe *block* ou *repel* de acordo com a posição delas e monta a frase sem modelo. Registrar pedidos de áudio ou pista separadamente da escolha tática. As etapas seguintes são propostas para expansão.

## Experimento proposto — uma Barreira, dois alvos

A trilha do básico ao avançado, as lições de *can*, o desbloqueio de Repulsão e as regras das três ondas continuam como referência de evolução. Este experimento opcional no Pátio usa a mesma arte da arena para comparar duas afirmações no presente simples. O sorteio escolhe a primeira ameaça, e a rodada seguinte apresenta a outra. As frases são escritas à mão. O jogador decide o alvo.

*The guardian protects the bridge* ergue a muralha no meio da ponte. *The guardian protects the crystal* a ergue perto do cristal. Ambas são válidas. Se a missão for impedir a travessia, defender o cristal deixa a raposa passar do meio. Se ela já passou, uma muralha no meio aparece atrás dela. Um erro de ordem permite editar a montagem. Uma decisão tática produz o efeito escolhido. O jogador pode ouvir o modelo no ensaio e experimentar depois uma rodada sem a frase-modelo.

Para o futuro, testar a ligação entre dificuldade linguística, contexto e força da carta. Repulsão pode explorar o presente perfeito em *The fox has crossed the bridge*. Uma possível carta Reversão pode explorar o passado perfeito em *The fox had crossed the bridge before the barrier appeared*. Comparar a escolha de tempos com significado à dificuldade de ordenar mais blocos. Antes de integrar ao duelo, observar se um jogador consegue escolher ponte ou cristal em duas situações diferentes sem ajuda e explicar o que a muralha protegeu.

**Teste disponível no Godot.** No Santuário, abra **Treinar → Barreira de Tinta → Teste: dois alvos**. Ouça o modelo, forme a frase e observe onde a raposa para. Em **Próximo desafio**, a ameaça muda e o modelo de áudio sai. **Repetir situação** permite comparar os dois alvos diante da mesma ameaça. **Voltar ao Pátio** retorna à lição de *can*. O exercício usa a arena de treino e não concede cartas.

A verificação automatizada percorreu os dois cenários com os dois alvos, uma frase fora de ordem, a correção, o áudio e o retorno ao Pátio. A comparação com jogadores em celular permanece para o teste de aprendizagem.

**Acesso para teste.** Ao abrir o jogo com F5, o Santuário oferece **Desafio da Barreira: ponte ou cristal?**. Esse botão abre diretamente o exercício das duas afirmações. Na arena de teste, as placas **PONTE** e **CRISTAL** localizam os dois alvos, e a frase escolhida identifica qual deles recebeu a barreira.

## Movimento do Guardião — ajuste para teste

Ao alternar Perseguição e Proteção, o Guardião pode inverter a direção entre dois quadros. O ajuste propõe frear o deslocamento anterior antes de correr para o novo destino. Durante a corrida, o passo acompanha a distância percorrida. A preparação do escudo deve desembocar no contato com a raposa e em um retorno gradual à postura de guarda. Comparar a mesma perseguição e o retorno ao cristal, verificando também o dano e a conclusão das três ondas.

**Resultado no Godot.** A velocidade agora tem direção. Ao trocar de ordem em corrida, o Guardião perde velocidade antes de voltar. A pose de corrida acompanha o passo com inclinação e elevação a partir dos pés. O avanço do escudo atinge o máximo no instante do impacto. Os testes automáticos verificaram a frenagem, a chegada ao cristal, o acerto na raposa e a conclusão das três ondas.

**Correção da orientação do escudo.** O Guardião aborda a raposa pelo lado em que se encontra e fixa a direção do golpe ao iniciá-lo. Mesmo quando o alvo cai ou uma nova ordem manda o Guardião recuar, o escudo conserva essa direção até terminar de recolher. O teste de regressão reproduziu a virada prematura nos dois lados e verificou a correção ao derrotar o alvo.

**Regra de orientação em combate.** Ao ser invocado, o Guardião olha para o portal. Ele pode recuar até o cristal com o escudo apontado para a ponte. A posição da ameaça determina para que lado ele olha. Se uma raposa atravessar sua posição, ele pode virar para acompanhá-la depois de recolher o escudo. Enquanto espera sozinho, conserva a última orientação. O alvo da ordem tem prioridade e, fora do alcance da ordem, ele acompanha a raposa mais avançada.

**Briefing — investida de escudo.** Durante a aproximação, o Guardião caminha. Ao entrar na distância de ataque, firma os pés e se lança em uma linha curta na direção da raposa. A posição real do Guardião avança com a arte. O golpe verifica o contato ao fim do avanço. A direção fica comprometida até o escudo recolher. Proteção, Perseguição e Resistência continuam usando deslocamento normal entre ataques.

**Resultado no Godot.** O ataque pode começar a 2,35 unidades. O Guardião firma os pés por 0,085 segundo e avança até 1,25 unidade, com o contato previsto em 0,205 segundo. O relógio do ataque acompanha a câmera lenta. Os testes verificaram avanço real, direção do escudo, um único acerto por golpe e a possibilidade de errar quando Repulsão tira a raposa do alcance.

**Revisão — caminhada e retorno ao posto.** A investida fica registrada como experimento anterior. A versão para teste volta ao ataque de contato. A caminhada usa a pose de guarda, com as botas alternando apoio e elevação conforme a distância percorrida. O ciclo acompanha o sentido do deslocamento, inclusive ao recuar de frente para a ameaça, e termina quando o Guardião para.

**Verificação.** No duelo, a fase da passada inverte quando ele anda para trás e as botas param no posto. A preparação do golpe mantém a posição do Guardião. O teste também percorre o impacto nas duas direções, as três ondas e a revanche.

## Estratégia proposta — do treino à revanche

Na Ponte de Tinta, o jogador protege o cristal durante três ondas. O Pátio apresenta Barreira e, depois da primeira vitória, Repulsão. O teste de dois alvos já demonstra que trocar um trecho da frase pode mudar o lugar da muralha. No duelo atual, o jogador escolhe a carta pelo nome e recebe o verbo correspondente durante a montagem. Isso permite praticar a ordem dos blocos. Para observar se o jogador compreendeu o verbo, precisamos dar a ele mais de uma frase possível diante da mesma situação. Em nove simulações no Godot, Perseguição e Proteção venceram com o cristal intacto nas três configurações atuais de rota, mantendo uma única ordem depois de invocar. Resistência perdeu nas três. Vale testar onde trocar de ordem passa a ter valor.

### Primeiro experimento para a revanche

1. **Pátio.** Demonstre duas frases com áudio e com o efeito das cartas na arena. *The guardian can block the foxes* ergue uma muralha e detém a passagem. *The guardian can repel the foxes* empurra as raposas de volta. Em um ensaio curto, toque uma das frases sem texto e deixe o jogador escolher a animação correspondente.
2. **Revanche de uma onda.** Depois do desbloqueio de Repulsão, ofereça um desafio jogável na ponte, com variantes de posição preparadas de antemão. Em uma delas, manter a passagem fechada por alguns segundos dá tempo para o Guardião assumir o posto. Na outra, o grupo já passou da linha e recuperar distância protege o cristal. Uma raposa isolada ainda dá margem para Perseguição. Use a posição das raposas, uma marca no chão e a contagem do objetivo para comunicar a situação sem nomear o verbo.
3. **Escolha com consequência.** No teste, o mesmo espaço de montagem oferece *The guardian*, *can*, *block the foxes* e *repel the foxes*. O trecho escolhido aciona o poder correspondente, com as regras de duração e alcance do duelo. Uma frase fora de ordem permite edição. Uma frase válida executa seu efeito mesmo quando a decisão falha. O sucesso do encontro depende de manter a linha ou ganhar espaço pelo tempo necessário. Qualquer jogada que cumpra o objetivo conta.
4. **Outra situação.** Na segunda tentativa, troque a posição ou a ordem de entrada das raposas e retire o modelo. Dê ao jogador a oportunidade de usar a mesma estrutura para uma decisão diferente.

### Como comparar e decidir

Prepare um encontro curto, com a mesma posição inicial, mão e objetivo nas duas versões. Em uma, o jogador escolhe a carta pelo nome atual e monta a frase. Na outra, os dois verbos aparecem no mesmo compositor. Varie a ordem das versões e a posição inicial entre jogadores. Comece com quatro a seis pessoas iniciantes no celular em paisagem. Registre a primeira escolha, a ordem dos blocos, o uso de pista, o tempo até ativar a carta e o resultado na arena. Depois peça que expliquem o efeito e joguem uma situação nova. Use as observações para decidir se vale ampliar o teste. A amostra serve para detectar dificuldades de leitura, montagem e tomada de decisão.

Antes de chamar jogadores, verifique duas sequências viáveis por cenário. Compare a margem de tempo, a integridade e a recarga. A sequência com melhor resultado deve variar conforme a situação. Se uma carta sempre vencer, ajuste a posição inicial, o objetivo ou o tempo disponível. Se os jogadores reconhecerem o verbo na escuta, mas errarem o objetivo, revise os sinais visuais do duelo. Se acertarem pela interface, mas confundirem os verbos na escuta ou na segunda situação, ajuste a demonstração no Pátio e teste de novo. Observe também se os blocos continuam legíveis enquanto a ameaça se aproxima e se a câmera lenta dá tempo suficiente para escolher.

### Escopo de produção

Dê acesso à revanche na tela de vitória e reutilize o compositor e a execução de Barreira e Repulsão. A posição inicial das raposas deve ser definida pelo cenário e a frase deve determinar o efeito. Preserve a progressão de desbloqueio. A trilha já registrada segue como referência. Reconhecimento de rotas por meio de perguntas é o próximo candidato depois de validar a escolha entre os dois verbos. Tempos como presente perfeito e passado perfeito ficam para situações em que importa, respectivamente, o efeito de um evento na arena atual ou a ordem dos acontecimentos numa revisão da onda.

A revisão partiu de `eddfc82`, com entrada em `Bridge.tscn`. As 181 verificações automatizadas da versão atual passaram no Godot. O encontro comparativo e os testes com jogadores fazem parte da proposta.

## Proposta — ativar cartas formando frases variadas

Na Ponte de Tinta, o jogador seleciona uma carta e monta a ordem já associada ao poder. A nova proposta dá à carta dois atributos visíveis, o efeito na arena e a estrutura de inglês exigida. A carta escolhida determina o efeito. As palavras disponíveis variam a cada desafio, e qualquer frase prevista pelas regras do exercício que cumpra a estrutura pode liberar o poder. O texto pode vir de situações como escola, casa, transporte ou lazer. Na ficção, montar a frase ativa a carta.

| Carta ou poder | Estrutura | Exemplos que ativariam o mesmo poder |
| --- | --- | --- |
| Invocação | Afirmação no presente simples | *I play after school.* ou *We study after school.* |
| Repulsão | Pergunta de sim ou não com *can* | *Can you open the window?* ou *Can you close the window?* |
| Poder especial a definir | Pergunta indireta | *Could you tell me where the library is?* Depois, trabalhar uma oração interna negativa, como em *Do you know why the door isn’t open?* |
| Poder futuro a definir | Presente perfeito para falar de experiência | *I have never tried sushi.* ou *We have never tried sushi.* |

A dificuldade indica a estrutura praticada. A força da carta depende também do alcance, do efeito e da recarga. Use afirmações e perguntas diretas primeiro. Apresente perguntas indiretas simples antes de combinar a estrutura com negação. No Pátio, contraste *Where is the library?* com *Could you tell me where the library is?*. Na montagem, separe *the library* de *is* para o jogador decidir a ordem.

### Primeiro teste jogável proposto

- **Invocação.** Peça uma afirmação sobre algo que acontece depois da aula. Ofereça `I`, `We`, `play`, `study` e `after school`. O jogador escolhe os blocos necessários. Aceite também combinações válidas como *We play after school*. Um erro permite editar só o trecho necessário.
- **Repulsão.** Peça uma pergunta sobre abrir ou fechar a janela. Ofereça `Can`, `you`, `open`, `close` e `the window`. As duas perguntas corretas carregam Repulsão. Use pontuação automática e dê feedback sobre a posição de *can*. Compare uma montagem em que a carta dispara ao confirmar com a opção de prepará-la e tocar novamente para liberar o poder no momento tático. Comece testando essa segunda opção na janela curta de combate.
- **Repetição.** Apresente as estruturas no Pátio. Depois use uma situação nova, sem frase-modelo, em uma revanche de uma onda. Comece com uma montagem de cada carta por tentativa para medir o custo no ritmo. Registre erros de ordem, pistas, tempo até o efeito e se o jogador ainda conseguiu agir a tempo. Depois, dê um banco inédito da mesma estrutura para observar aplicação fora do exemplo visto.

O protótipo pode reutilizar o compositor por toque e os efeitos das cartas. Defina os bancos e as combinações aceitas em dados revisados por exercício, incluindo combinações cruzadas naturais. Teste pelo menos duas respostas válidas por item, a correção de ordem sem consumir a carta, o uso único da carga e a troca de vocabulário na revanche. A digitação livre fica como etapa futura, depois de testar a escrita por blocos no celular.

A revanche de *block* e *repel* continua registrada como variante em que o sentido da frase escolhe o efeito. Use-a como referência para comparar a nova variante em situações equivalentes, com composição de tamanho semelhante. Observe em qual o jogador entende melhor o inglês apresentado, consegue usar outra frase e sente que ainda está decidindo durante o duelo.

**Recorte implementado.** No Santuário, **Treinar → Ativar cartas com frases** abre a prática guiada de Invocação e de pergunta com *can*. Depois da primeira vitória no duelo da ponte, **Revanche de frases · 1 onda** aparece na tela de vitória e no Santuário. Invocação acontece ao confirmar a afirmação. Repulsão fica preparada até o jogador tocar na carta com raposas na arena e pode ser usada uma vez por tentativa. A revanche alterna dois bancos de vocabulário e usa quatro raposas. As demais cartas usam as regras do duelo. O comparativo com disparo imediato e o teste de aprendizagem com jogadores ficam para a próxima avaliação.

## Mapa da jornada do Guardião

O Santuário ganha um acesso ao **Mapa da jornada**. A primeira rota reaproveita três experiências jogáveis. **Pátio do Guardião** pratica rotinas e pedidos com *can*. **Ponte de Tinta** enfrenta as três ondas e libera Repulsão. **Revanche da Ponte** reaplica o inglês em uma onda com outro vocabulário. O Guardião avança até o próximo ponto e as etapas anteriores podem ser revisitadas. As conclusões são registradas no perfil local. Perfis com Repulsão já conquistada preservam a vitória da ponte.

Os destinos futuros aparecem no caminho. **Margem do Rio** abre espaço para hábitos e negações. **Posto de Vigia** trabalha perguntas para descobrir rotas. **Portão do Santuário** prepara condições e decisões com mais de um poder. A [trilha de inglês](trilha-de-ingles.md) orientará a divisão desses destinos em fases. O mapa registra a conclusão das atividades do jogo. Para avaliar aprendizagem, o piloto ainda precisa observar a formulação sem modelo em uma situação inédita.

A validação percorre perfil novo, retorno ao mapa, derrota e vitória, perfil antigo e reabertura do jogo. Os destinos futuros só mostram o objetivo planejado.

### Campanha começa no mapa

A abertura leva à posição do Guardião na rota. O Pátio abre a Ponte, e a vitória na Ponte abre a Revanche. Ao concluir uma fase da campanha, o jogo retorna ao mapa e destaca a próxima. Em caso de derrota, o mapa mantém a fase selecionada para tentar de novo. É possível revisitar as fases concluídas. **Modos de jogo** dá acesso ao duelo livre, ao treino e aos desafios avulsos.

A referência de progressão é uma sequência de fases com objetivos próprios e repetição rápida. O DuelLanguage aplica esse formato à defesa do cristal e à montagem de frases. [Level Devil no Steam](https://store.steampowered.com/app/3242750/Level_Devil/)

### Revisão de naturalidade das cartas

O primeiro recorte trata duas situações. No duelo de ordens, o inglês descreve o que de fato acontece. *Defend the bridge* manda o Guardião defender a ponte, *Repair the crystal* recupera a integridade e *The guardian can push the foxes back* descreve o recuo da Repulsão. No modo de frases variadas, a carta continua indicando o poder. O enunciado dá uma razão cotidiana para dizer a frase. Uma sala abafada pede que alguém abra a porta ou a janela. Uma pessoa com as mãos ocupadas pede ajuda com a bolsa. A lição apresenta *Can you…?* como pedido nessas situações.

A primeira revisão reaproveita os blocos e aceita duas ou mais respostas naturais por exercício. No teste, confira alternativas, ordem, efeito, troca de vocabulário e correspondência entre texto e áudio da Repulsão. Os capítulos posteriores seguem a [trilha de inglês](trilha-de-ingles.md).
