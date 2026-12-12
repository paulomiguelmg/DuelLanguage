---
name: duellanguage
description: Oriente mudanças no DuelLanguage, o jogo de cartas 2D em Godot que ensina inglês por meio de ordens na arena. Use ao criar ou revisar estética, cartas, frases, combate, progressão ou interface para celular. Use também para apresentar o protótipo A Ponte de Tinta e planejar suas próximas iterações.
---

# DuelLanguage

Comece pelo protótipo **A Ponte de Tinta**. Em cada mudança, preserve a ligação entre o significado da frase em inglês e o que acontece na arena. Consulte a build, o código e as capturas quando disponíveis. Use a base abaixo para orientar o trabalho quando só houver documentação.

## Campanha atual

Consulte o [briefing dos mundos](../../../docs/mundos-e-tutorial.md) e o [roteiro de inglês](../../../docs/trilha-de-ingles.md). A cena `Bridge.tscn` abre no mapa. O Pátio é o tutorial e o Posto de Vigia conclui A1. O botão **Testar chefe** mantém o progresso intacto. A2, B1 e B2 têm uma missão inicial cada. Os modos avulsos preservam o duelo de ordens.

Apresente a situação da história antes da estrutura gramatical. Identifique quem fala, para quem e com qual intenção. Mostre um exemplo no treino e exija uma frase diferente na arena. Confira o significado de todas as combinações aceitas, as dicas ao errar e o efeito visível da carta. Rode as quatro suítes indicadas no briefing.

## Base registrada

O [README do protótipo](https://github.com/paulomiguelmg/DuelLanguage/blob/ca28edafcbb5b99aaba973e3c962dd6c3e48629c/README.md) documenta uma arena ilustrada em 2D, criaturas animadas por poses e seis cartas com arte própria. A interface está em português, e as ordens são montadas em inglês selecionando cartas. O projeto usa Godot 4.4 ou superior.

- No Santuário das Palavras, escolha **Duelar** e use **Invocação** para montar `Summon the guardian`.
- Proteja o cristal durante três ondas. Cada raposa que chega reduz sua integridade em dois pontos.
- A câmera lenta reduz o ritmo da simulação durante a montagem. Um botão no topo permite alternar para tempo real.
- A vitória libera a carta Repulsão (*The guardian can repel the foxes*) para experimentar na revanche e salva a carta no perfil local.

## Estética a aprimorar

- Use a arena ilustrada, a arte das seis cartas e as poses das criaturas como referências de continuidade. Ao ter a build ou imagens, registre as escolhas que já funcionam em paleta, iluminação, molduras, tipografia e movimento antes de propor mudanças.
- Faça cristal, guardião e ameaças se distinguirem pela silhueta e pelo movimento. Use animação, som e efeitos concentrados no local da ação para ligar a ordem ao resultado, como uma invocação junto ao cristal.
- Priorize a leitura da frase e das ameaças em tela pequena. Teste seleção, edição da frase e alternância de velocidade por toque, com áreas de interação confortáveis. Diferencie seleção, erro e sucesso também por texto ou forma.
- Para criar arte nova, mantenha ilustração, moldura, ícones e texto em camadas separadas. Use referências do próprio jogo para manter consistência entre cartas e criaturas.

## Mecânica e aprendizado a aprimorar

- A partir de **Treinar**, o Pátio do Guardião permite escolher a carta, ouvir a frase, montá-la e soltar duas raposas para experimentar o poder.
- Apresente a lição e os exemplos guiados no Treino antes do duelo. No duelo, deixe o jogador aplicar a estrutura por meio da carta correspondente e sentir seu efeito na arena.

- Comece com blocos selecionáveis em inglês. Ensine com ordens curtas, como `Summon the guardian`, e apresente depois ordens mais variadas conforme o jogador ganha cartas. Considere digitação como desafio opcional após validar o fluxo por toque.
- Ao desenhar uma carta, especifique a decisão tática que ela abre, as ordens aceitas e o efeito observável. Separe um erro de inglês de uma ordem válida que não se aplica ao estado da arena. Dê feedback breve em português e deixe o jogador corrigir a montagem.
- Aprimore os dois ritmos do duelo. Verifique se a câmera lenta dá tempo para ler e montar a ordem nas ondas mais intensas e se o tempo real continua legível.
- Use a revanche para medir transferência. Depois de desbloquear uma carta, ofereça uma ocasião clara para usá-la e retome uma estrutura já aprendida em outro contexto.
- Trate a campanha da Deusa das Palavras e os duelos livres como direção de expansão. Faça o avanço do baralho introduzir estruturas reutilizáveis em combate e recompense experimentar ordens variadas.

## Fluxo Git do DuelLanguage

- Comece pela branch `dev`. Confira a branch atual e sincronize com `origin/dev` antes de editar.
- Antes de começar a próxima mudança, confirme que o trabalho existente está em um commit publicado na `dev`. Se algum arquivo da versão estiver fora do ambiente, identifique o que falta antes de prosseguir com a implementação.
- Publique primeiro na `dev` o código, as cenas, as artes, os áudios e a documentação necessários para reproduzir a versão. Informe o commit enviado para teste.
- Promova mudanças de `dev` para `main` somente depois do teste e da aprovação explícita do responsável pelo projeto. Faça a promoção por pull request.

## Antes de uma mudança grande

Consulte [Regras e mecânicas](../../../docs/design-do-jogo.md). Antes de alterar o jogo, registre uma visão geral da versão jogável e um briefing da proposta usando o formato do documento. Inclua as regras afetadas, um exemplo no duelo, o objetivo de inglês, as decisões em aberto e como a mudança será validada. Depois de testar, atualize o registro com o que entrou no jogo e o que foi observado.

## Preservar versões jogáveis

Ao entregar uma versão aprovada, guarde no Git o projeto Godot completo, incluindo cenas, scripts e mídias de origem. Registre no briefing a referência do commit ou da tag e o caminho da cena inicial. Confira se um checkout limpo abre e roda, e informe se a versão está local ou também no remoto. Se a versão aprovada estiver indisponível, procure pelos arquivos de origem antes de alterar a arena. Identifique testes isolados como tal.

## Roteiro de revisão

1. Escolha uma mudança pequena e declare o comportamento ou leitura que ela deve melhorar.
2. Percorra a invocação inicial, a defesa do cristal e a montagem com a câmera lenta e em tempo real. Ao mexer no progresso, verifique também a vitória, a revanche e a carta após reabrir o jogo.
3. Observe se o jogador reconhece a próxima ação, entende o efeito da ordem e consegue reaplicar uma estrutura na revanche. Registre quais verificações exigem a build ou um teste em celular.
