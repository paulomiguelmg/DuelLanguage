# Os quatro mundos e a voz da Deusa

## Briefing para a versão de teste

A base é a [dev b682b08](https://github.com/paulomiguelmg/DuelLanguage/commit/b682b08), cena `Bridge.tscn`. O Pátio ensina afirmações e pedidos. A Ponte, a Revanche e a Margem já usam frases variáveis. O mapa ainda termina em dois destinos futuros. O jogador aprende a ordenar blocos, mas falta um motivo para dizer aquilo naquele momento.

## Regra de criação

O mago apagou lembranças que mantinham a Deusa das Palavras em contato com as pessoas. Cada testemunha precisa dizer algo para recuperar um trecho da história. Antes de apresentar uma estrutura, mostrar quem fala, o que aconteceu e por que a mensagem faz falta. No treino, dar um exemplo. Na aplicação, mudar a situação e retirar a resposta. Uma tentativa incorreta mantém os blocos editáveis. A frase aceita produz um efeito que se vê na arena.

| Mundo | Motivo para falar | Primeiro recorte jogável |
|---|---|---|
| A1 · Vale de Tinta | O Guardião reconhece o viajante pelos hábitos. Um pedido de ajuda abre a passagem. Uma negação corrige uma pista falsa. | Tutorial no Pátio, Ponte, Revanche, Margem e chefe no Posto de Vigia |
| A2 · Porto da Névoa | Uma testemunha precisa contar o que aconteceu ontem no cais. | Passado simples para reconstituir a travessia |
| B1 · Arquivo dos Ecos | O arquivo procura alguém com experiência para interpretar uma pista. | Present perfect para relatar experiências sem data definida |
| B2 · Portão do Santuário | Duas versões da história divergem. A ordem dos acontecimentos identifica o relato verdadeiro. | Past perfect para situar uma ação antes de outra no passado |

As faixas do [roteiro de inglês](trilha-de-ingles.md) organizam a dificuldade. Concluir um capítulo não certifica proficiência. Nesta fatia, os três mundos seguintes recebem uma missão inicial cada, com orientação e aplicação na arena. Manter o percurso no mapa, permitir revisitar fases e preservar perfis antigos.

## Chefe e teste

No Posto, a Raposa do Eclipse guarda uma lembrança. O duelo por turnos permite ler sem cronômetro. Recuperar o Guardião, repelir a ameaça e desfazer a mentira com a Barreira são ações distintas. Por exemplo, um aliado precisa de ajuda para vigiar a ponte. Montar *Can you watch the bridge?* libera a Repulsão. O teste direto deve funcionar mesmo sem coleção e manter intacta a progressão da campanha.

## Decisões em aberto e validação

Observar se o jogador sabe começar sem instrução externa, entende por que a frase ajuda, consegue corrigir um erro e reconhece a mesma estrutura em outro contexto. Medir se o chefe comunica a próxima ação e se a dificuldade de leitura cabe no celular. Testar vitória, derrota, saída, repetição, salvamento, perfis anteriores e bloqueios da campanha. Ajustar a duração e o número de missões depois do primeiro teste.

## Entrega jogável na dev

A [versão a1f9447](https://github.com/paulomiguelmg/DuelLanguage/commit/a1f9447) abre em `Bridge.tscn`. O [mapa](capturas/mapa.png) mostra oito etapas. Toque no nome de um mundo para consultar a missão e o requisito de entrada. A vitória destaca a próxima fase. É possível voltar às anteriores. O jogo mantém a coleção e o histórico da campanha no perfil local.

### Primeiro contato e chefe

1. Em **Pátio do Guardião → Iniciar tutorial**, toque na carta, monte uma rotina e confirme. O Guardião aparece na ponte. Na [segunda parte](capturas/tutorial.png), abrir uma porta ou janela deixa entrar o vento que afasta a raposa. A carta é emprestada no treino. A primeira vitória na Ponte concede Repulsão para a coleção.
2. A Revanche muda o vocabulário. Na Margem, o mago adulterou o diário de Lia. As negativas corrigem as informações sobre o trajeto e preparam a Barreira.
3. No **Posto de Vigia**, a [Raposa do Eclipse](capturas/chefe.png) exige três mensagens precisas. Uma rotina permite o reconhecimento, um pedido mobiliza o aliado e uma negação corrige uma mentira. Os blocos extras podem formar uma frase gramatical que diz outra coisa. O enunciado especifica a intenção. Há três variantes por turno.
4. O cristal começa com três pontos. O primeiro erro de cada turno é gratuito. Outros erros diferentes tiram um ponto cada. **Dica** indica o primeiro bloco a revisar e depois mostra o modelo. **Continuar** registra o resultado. **Testar chefe** permite jogar o encontro avulso em qualquer perfil sem gravar coleções ou etapas.

### Como a nova estrutura chega à arena

Cada mundo depois de A1 estreia com uma missão. O painel superior situa o jogador na história. O exemplo e a regra aparecem no treino. Depois, a carta destacada exige outra pista sem o modelo. A primeira tentativa não tem limite de tempo. A onda só começa após a resposta correta.

| Mundo | Exemplo do treino | Uma resposta possível na arena | Consequência |
| --- | --- | --- | --- |
| A2 | *I saw the boat yesterday.* | *We found a key on the dock.* | O relato da travessia invoca o Guardião na névoa. |
| B1 | *I have seen the symbol.* | *We have heard the bell.* | A experiência ajuda o Guardião a seguir a pista com Perseguição. |
| B2 | *I had read the message before we arrived.* | *I had checked the gate before I got home.* | A sequência dos fatos prepara a Barreira. O jogador escolhe quando tocar de novo para usá-la. |

A defesa usa a mesma ponte ilustrada com iluminação e efeitos próprios. Em cada mundo, a estrutura da missão vale também para as cartas seguintes. O poder de cada carta permanece fixo. As três situações de aplicação de cada mundo alternam após acertos e voltam ao início após um ciclo. O progresso é gravado ao terminar a fase. Fechar e reabrir a montagem mantém a mesma situação.

### Evidência e limites

- O teste de inglês enumera 42 respostas válidas nas 12 fichas de A2 a B2, contando os modelos guiados. Valida alternativas, rotação e formas verbais incorretas. Os blocos delimitam o que pode ser dito.
- Os testes do jogo cobrem as oito etapas em duas sequências. Uma percorre o Pátio até a Margem e verifica a compatibilidade com perfis antigos. A outra parte de um perfil com a Margem concluída, vence o chefe e as três missões, recarrega o perfil e revisita B1.
- A conferência visual em 1280 × 720 corrigiu texto fora do painel do tutorial e largura das abas do mapa. Falta testar com jogadores no celular. Observar se entendem a troca de contexto, se a tela comporta os blocos mais longos e se a primeira onda de cada mundo exige decisões suficientes.

Para reproduzir os testes depois de importar o projeto, rode na raiz do repositório

```sh
godot --headless --script tests/duel.gd
godot --headless --script tests/english_worlds.gd
godot --headless --script tests/eclipse.gd
godot --headless --script tests/journey.gd
```
