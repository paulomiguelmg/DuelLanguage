# DuelLanguage — regras e mecânicas

Este documento reúne a visão geral da versão jogável e o briefing da próxima mudança. Antes de implementar uma mudança grande, registre aqui ou em um briefing vinculado o que o jogador faz hoje, o que deve mudar e como a nova versão será testada.

## Versão de referência — A Ponte de Tinta

Na [versão original da Ponte de Tinta](https://github.com/paulomiguelmg/DuelLanguage/commit/9fd13b4ea8d597df66817ede9bf634cac61bd5ab), aberta por `Bridge.tscn`, o duelo é para um jogador, em uma arena ilustrada em 2D, com seis cartas e criaturas animadas por poses. A interface está em português e as ordens são montadas em inglês.

1. O jogador começa com **Invocação** e monta **Summon the guardian**.
2. O objetivo é proteger o cristal durante três ondas. Cada raposa que chega tira dois pontos de integridade.
3. A câmera lenta dá tempo para montar a ordem enquanto a arena continua ativa. O botão no topo permite alternar para tempo real.
4. A vitória desbloqueia **Repel the foxes** para a revanche. A carta fica salva no perfil local.

## Briefing da próxima versão — Inglês que muda o duelo

**Status:** implementação na `dev`, para teste no duelo original.

Cada carta deve ter um objetivo de inglês e uma vantagem tática que faça sentido para a frase. O jogador aprende uma estrutura em uma situação guiada, usa a estrutura para agir no duelo e volta a usá-la em um contexto novo.

### Primeiro módulo — afirmação, negação e pergunta com can

Mantenha **Summon the guardian** na abertura. Antes de uma onda, apresente exemplos escritos e falados das três formas, com a ponte como apoio visual.

| Forma | Exemplo | O que o jogador aprende |
|---|---|---|
| Afirmação | **The foxes can cross the bridge.** | Comunicar que as raposas conseguem atravessar. |
| Negação | **The foxes can't cross the bridge.** | Usar **can't** para comunicar que a rota está fora do alcance das raposas. |
| Pergunta | **Can the foxes cross the bridge?** | Colocar **can** antes do sujeito para pedir a informação. |

Durante o duelo, a carta **Reconhecimento** permite montar **Can** + **the foxes** + **cross the bridge?**. A resposta revela se a próxima onda pode atravessar a ponte. O jogador decide se vale a pena descobrir a rota antes de posicionar o guardião ou se já tem informação suficiente para agir.

Se o jogador mantiver a ordem da afirmação ao tentar fazer a pergunta, explique em português: “Para fazer esta pergunta, coloque **can** antes de **the foxes**.” Deixe o jogador reorganizar os blocos na câmera lenta. Na revanche, reutilize a carta em uma situação nova com **Can the guardian reach the crystal?**, sem mostrar a frase-modelo. A afirmação e a negação entram na lição como contraste. O efeito de eventuais cartas próprias para essas formas fica em aberto.

Na arena original, **Reconhecimento** é uma carta azul de pergunta, disponível depois da invocação e antes da primeira raposa de cada onda. Uma das três ondas usa a passagem central e as outras duas entram pelos caminhos laterais. A ordem entre elas varia a cada partida. A resposta em inglês e um efeito na arena indicam a rota. O jogador ainda precisa escolher Resistência, Perseguição ou Proteção conforme a situação. Na revanche, a pergunta sobre o cristal verifica se o Guardião consegue recuar antes da chegada da onda e também informa a rota.

### Progressão das cartas

A cor sinaliza a complexidade do inglês e vem acompanhada de um rótulo, como **Pergunta** ou **Condição**. O poder da carta tem indicação própria. Uma carta com uma frase simples pode continuar valiosa em um baralho avançado.

| Faixa proposta | Estruturas | Exemplo de aplicação |
|---|---|---|
| Azul-claro | Ordens, afirmações e negações curtas | **Summon the guardian.** invoca o guardião. **The bridge is closed.** ativa uma barreira. |
| Azul médio | Perguntas diretas e formas verbais ligadas ao que acontece na arena | **Can the foxes cross the bridge?** revela uma rota. **The foxes are crossing the bridge.** marca uma ameaça em movimento. |
| Azul-escuro | Condições, perguntas indiretas e perguntas negativas | **If they cross the bridge, raise the shield.** prepara uma reação. **Tell me where the foxes are hiding.** revela uma emboscada. |

As faixas são uma proposta de progressão. Considere também o vocabulário, o tamanho da frase e o contexto. Uma pergunta curta com **can** pode ser mais fácil do que uma afirmação longa. Perguntas negativas pedem um contexto que ensine seu uso, como **Can't the guardian block it?** quando o personagem esperava que o guardião conseguisse bloquear.

### Como avaliar a próxima versão

- Observe se o jogador quer usar **Reconhecimento** pela vantagem tática e se a resposta ajuda a decidir onde posicionar o guardião.
- Teste se ele consegue corrigir a ordem dos blocos a partir da dica e formular uma pergunta nova na revanche.
- Teste a montagem por toque e verifique se a câmera lenta dá tempo para pensar durante uma onda.
- Use os resultados do duelo para ajustar o módulo antes de expandir para novos tempos verbais, perguntas indiretas, perguntas negativas e condições.

## Resultado da integração

O teste automatizado do duelo percorreu a lição e o áudio, a correção da frase, a câmera lenta, o encerramento da montagem em tempo real, as duas rotas, a revanche e a coleção salva. O teste com jogadores no celular ainda precisa avaliar o toque, a leitura e se a informação da carta ajuda a escolher a defesa.

## Teste isolado — Reconhecimento

A [cena de teste](../prototipos/reconhecimento/project.godot) demonstra a lição com três exemplos narrados por voz sintética, a montagem por blocos, a correção da ordem e a revelação da rota antes da defesa. Abra o projeto e pressione **F5**. A onda pode vir pela ponte ou pela margem. O jogador pode usar a carta ou posicionar o guardião diretamente. Se proteger o cristal, pode jogar a revanche, que apresenta uma pergunta diferente sem o modelo.

A cena usa uma representação simplificada da arena e testa uma onda por tentativa. A cena registra o teste da ideia antes da integração com o duelo original. O fluxo passou em verificação automatizada no Godot. A interação por toque e a qualidade da narração ainda precisam de teste com jogadores.

## Formato para as próximas mudanças grandes

Antes de alterar o jogo, documente o seguinte.

1. **Visão geral atual.** Resuma o objetivo do duelo, o fluxo do jogador, as regras, as cartas, o ritmo e a progressão que a mudança pode afetar.
2. **Proposta e escopo.** Descreva o que muda na prática, com um exemplo de ação, frase e efeito. Identifique as decisões em aberto.
3. **Objetivo de aprendizado.** Registre a estrutura trabalhada, como ela é apresentada e em que nova situação o jogador pode reaplicá-la.
4. **Validação.** Defina o que observar no duelo, na revanche e no celular, conforme o escopo. Depois de testar, registre a regra que entrou no jogo e o que o teste mostrou.
