# The Eight Doors

**Game Design Document · Projeto final da disciplina de Fundamentos de Desenvolvimento de Jogos**

| | |
| --- | --- |
| **Curso** | Bacharelado em Sistemas de Informação |
| **Professor** | Fábio Corsini |
| **Equipe Starplay** | Luís Ferreira e Maria Cecília Santos |
| **Plataforma** | Computador, com teclado e mouse |
| **Tecnologia** | Godot 4.7, GDScript e renderizador Compatibility |

*The Eight Doors* é uma aventura 2D de fantasia medieval, com visão de cima e arte em pixel art. O jogador escolhe Aelin ou Dorian, explora livremente uma caverna de salas octogonais e tenta **encontrar uma saída antes que suas vidas acabem**. Algumas salas oferecem pistas que ajudam na orientação. Enigmas abrem passagens e dão pontos.

![Arte do menu de The Eight Doors](assets/ui/backgrounds/caverna_menu_1280x720.jpg)

[Como executar e jogar](#como-executar-e-jogar) · [Narrativa](#narrativa-e-personagens) · [Mundo e regras](#mundo-do-jogo) · [Estrutura do projeto](#estrutura-do-projeto) · [Avaliação](#avaliação-e-roteiro-de-demonstração) · [Referências](#referências-e-créditos)

## Visão do jogo

- **Gênero:** aventura de exploração e quebra-cabeças para um jogador, com perspectiva *top-down*.
- **Público-alvo:** jogadores que gostam de explorar labirintos, interpretar pistas e resolver enigmas de orientação em um cenário de fantasia.
- **Experiência proposta:** escolher uma rota, reconhecer referências do ambiente e decidir quando seguir explorando ou tentar abrir uma passagem bloqueada. A pressão vem da possibilidade de perder vidas, e a pontuação recompensa a precisão.

## Como executar e jogar

1. Clone o repositório ou baixe o código da revisão indicada para a entrega.

   ```sh
   git clone https://github.com/luisferreiira/the-eight-doors.git
   ```

2. No gerenciador de projetos da **Godot 4.7**, importe o arquivo [project.godot](project.godot) e aguarde a importação dos recursos. A versão local usada para a revisão é **4.7.1**.
3. Pressione **F5** para abrir o menu inicial. Escolha **Aelin** ou **Dorian**, avance pela abertura e comece a explorar.

| Controle | Ação |
| --- | --- |
| **W, A, S, D** | Movimentar-se. Combine duas teclas para andar na diagonal. |
| **E** | Examinar uma porta com enigma ou interagir junto ao marcador de uma saída quando aparecer a indicação. |
| **Mouse** | Selecionar respostas nos painéis e usar os botões de menu e de história. |
| **Esc** | Fechar o enigma aberto ou abrir e fechar a pausa durante a exploração. |

Atravesse uma porta aberta caminhando por ela. Consulte o pergaminho inferior quando ele aparecer e use a rosa dos ventos do HUD para relacionar as direções aos arcos da sala. Ao encontrar uma saída, aproxime-se do marcador e pressione **E** para iniciar a travessia.

## Narrativa e personagens

Antes da guerra, o rei mandou abrir oito portas sob a capital. Criaturas sem corpo atravessaram as passagens e passaram a tomar a mente dos vivos, usando suas vozes e sua magia. Na última noite da guerra, os ataques cessaram. Ao amanhecer, o castelo anunciou que as portas haviam sido fechadas e que as criaturas tinham sido devolvidas ao lugar de onde vieram.

| Personagem | Motivação |
| --- | --- |
| **Aelin** | Trabalha sob um nome falso para o castelo, fazendo desaparecer documentos que ligam o rei à guerra. Entre os papéis, encontra os nomes dos pais na lista de quem desceu aos túneis na noite em que eles morreram. |
| **Dorian** | Filho do rei, encontra na biblioteca do castelo uma ordem antiga assinada pelo pai, que mandava preparar a abertura das oito portas. Segue a indicação dos túneis para descobrir o que o rei procurava. |

Os dois caminhos levam à mesma caverna. O personagem registra no caderno a promessa *“Se eu descobrir o que aconteceu, vou contar”*, marca o caminho de volta e começa a copiar uma inscrição na rocha. Tudo fica escuro. A exploração começa quando ele abre os olhos numa sala desconhecida. A escolha muda trechos da abertura e da vitória. Movimento, vidas e desafios são compartilhados pelos dois personagens.

<details>
<summary>Desfechos narrativos · contém spoilers</summary>

**Vitória.** Depois da travessia da saída, a caverna se desfaz. O personagem desperta diante da inscrição, encontra o lápis gasto e vê no caderno uma página escrita com sua própria letra durante o apagão. A inscrição revela que o rei queria controlar a vontade das pessoas. Na última noite da guerra, os pais de Aelin fecharam as passagens com um feitiço que consumiu suas forças. Eles foram arrastados para o outro lado e a magia se dissipou aos poucos.

O personagem entende que o labirinto foi construído com suas lembranças enquanto perdia o controle do corpo. Dorian promete revelar o que o pai fez e tirá-lo do trono. Aelin promete derrubar o rei pelos pais. Perto da superfície, uma letra desconhecida surge no caderno: *“Nunca partimos. Nosso retorno está próximo.”* A última mensagem revela que as criaturas permanecem no mundo mortal.

**Derrota.** Ao perder a última vida, o personagem tenta dizer o próprio nome e ouve sua voz pronunciá-lo no escuro. O caderno reaparece com a promessa da abertura. O desfecho é comum a Aelin e Dorian.

</details>

## Mundo do jogo

A caverna fica abaixo da capital e é acessada pelos túneis do castelo. O labirinto reúne **30 salas octogonais** em um mapa fixo. Cada sala tem oito posições de porta, organizadas pelas direções N, NE, L, SE, S, SO, O e NO. Ao atravessar para norte, por exemplo, o personagem aparece pela entrada sul da sala conectada. Algumas posições são fechadas e outras têm uma grade que abre ao resolver um enigma.

A partida sorteia um entre **três pontos de início**. Como o mapa permanece fixo, o jogador pode usar o que aprendeu em uma tentativa para se orientar na próxima. Os versos aparecem no pergaminho em algumas salas e podem indicar um rumo, sugerir uma rota ou alertar sobre um perigo. Cabe ao jogador decidir quando usar essas pistas.

<details>
<summary>Localização dos inícios e das saídas · referência para avaliação</summary>

| Elemento | Localização |
| --- | --- |
| Inícios possíveis | S22, S23 e S29 |
| Saídas | Oeste da S14 e norte da S21 |
| Chão falso | S02 e S08 |
| Controles invertidos | S06 e S07 |
| Superzoom | S13 e S19 |
| Escuridão | S11 e S17 |

A topologia, as conexões e as portas com enigmas estão em [mapa.gd](scripts/world/mapa.gd). O [mapa no editor](scenes/world/labyrinth/mapa_editor.tscn) permite consultar o conjunto das salas durante o desenvolvimento.

</details>

## Mecânicas, desafios e combate

O fluxo de uma partida é **menu → seleção → abertura → exploração → fuga ou derrota → resultado**. Durante a exploração, o jogador escolhe uma passagem, observa o ambiente e consulta as pistas quando encontra alguma. Ao examinar uma grade que tem enigma, resolve o desafio no painel e libera aquela travessia. O jogo tem **oito desafios distintos**. Quatro são de sequência (E0 e D4 a D6) e quatro pedem uma direção digitada (D3 e D7 a D9). O progresso e os erros ficam associados ao desafio durante a partida, inclusive ao voltar à mesma passagem pelo outro lado.

O jogo é de exploração **sem combate**. Os riscos são o chão falso e os erros acumulados nos enigmas. Algumas salas invertem os controles, outras aproximam a câmera para reduzir o campo de visão (superzoom), e nas salas escuras a luz acompanha o personagem e ilumina apenas seus arredores.

### Vidas e pontuação

| Evento | Regra |
| --- | --- |
| Início da partida | 3 vidas e 0 pontos. |
| Primeira queda da partida em uma sala com chão falso | O personagem volta a uma posição segura na sala e recebe um aviso sem perder vida. |
| Quedas seguintes em salas com chão falso | Cada queda custa 1 vida e devolve o personagem à posição segura. A contagem vale para a partida inteira, mesmo ao mudar de sala. |
| Erros nos enigmas | A cada 3 erros no mesmo desafio, perde-se 1 vida. Com vidas restantes, é possível tentar novamente. |
| Desafio resolvido | 300 pontos com 0 erros, 200 com 1 erro e 100 com 2 ou mais. A recompensa é concedida uma vez por desafio. |
| Fuga | 500 pontos + 100 por vida restante. |
| Zero vidas | A partida termina em derrota. |

Os pontos acumulados e as vidas ficam visíveis no HUD. A tela de resultado exibe a pontuação final e permite **jogar de novo** ou **voltar ao menu inicial**. Reiniciar abre uma nova partida com o mesmo personagem e sorteia novamente a sala inicial.

### Transições e final de partida

A abertura leva da seleção de personagem ao labirinto. Na exploração, o *fade* separa as trocas de sala, enquanto o mesmo personagem e o progresso da tentativa são preservados. Na vitória, o jogador ativa a saída, atravessa a passagem e vê a sala se dissolver com tremor de câmera e som de desabamento antes do desfecho narrativo. Na derrota, perder a última vida abre o desfecho correspondente. As duas histórias finais conduzem ao placar.

## Arte, interface e áudio

A direção de arte combina fantasia medieval e pixel art. A luz quente das tochas destaca elementos da caverna escura. A câmera acompanha o jogador, e o labirinto usa resolução lógica de **640 × 360**. O menu e a seleção usam **1280 × 720**. As cenas narrativas usam placas de pedra, quadros de texto e controles para avançar, voltar ou pular.

O **HUD** mostra vidas, pontuação e rosa dos ventos. O **pergaminho** apresenta versos, indicações de interação e avisos da partida. A pausa permite retomar, reiniciar ou voltar ao menu inicial. As interfaces, as salas e os quadros de história são editáveis no editor 2D da Godot.

A trilha acompanha os menus e a abertura. Durante a exploração, o vento e o crepitar das tochas compõem a ambiência. Passos sobre pedra, abertura de grades, perda de vida, pontos e desabamento têm efeitos próprios. O controle de volume oferece três níveis, incluindo mudo. A mixagem separa os canais [Ambiente e Efeitos](default_bus_layout.tres).

## Estrutura do projeto

| Onde encontrar | O que editar ou consultar |
| --- | --- |
| [Menu e seleção](scenes/ui/menus) | Entrada do jogo e escolha do personagem. |
| [História](scenes/ui/historia) | Abertura, derrota e fuga, incluindo as variantes de texto de Aelin e Dorian. |
| [Labirinto](scenes/world/labyrinth/labirinto.tscn) e [controlador](scripts/world/labirinto.gd) | Coordenação das salas, transições, desafios, vidas, pontuação e resultado. |
| [Sala-base](scenes/world/labyrinth/sala_octogonal_base.tscn), [salas](scenes/world/rooms) e [mapa](scripts/world/mapa.gd) | Layout, conexões, portas, versos e perigos locais. |
| [Personagens](scenes/characters/players) e [movimento](scripts/characters/personagem_top_down.gd) | Cenas de Aelin e Dorian, animação, colisão e passos. |
| [UI de gameplay](scenes/ui/gameplay) | HUD, rosa dos ventos, pergaminho, enigmas, pausa e sequências de fim de partida. |
| [Estado do jogo](scripts/autoload/estado_jogo.gd) e [pausa](scripts/autoload/pause_overlay.gd) | Seleção persistida entre cenas, configuração de tela, volume e controle de pausa. |
| [Recursos](assets) e [testes](tests) | Artes, áudio, shaders e verificações automatizadas. |

## Avaliação e roteiro de demonstração

| Requisito da disciplina | Como observar no jogo |
| --- | --- |
| **Transições entre cenas** | Inicie pelo menu, selecione o personagem e avance pela abertura. Durante o jogo, atravesse uma porta aberta para ver o *fade* e a chegada na sala conectada. |
| **Sistema de vidas** | Confira as três vidas no HUD. Em uma sala com chão falso, a primeira queda exibe um aviso. A seguinte reduz uma vida. Outra forma de observar a perda é errar três vezes no mesmo enigma. |
| **Sistema de pontuação** | Resolva um enigma e veja a atualização do HUD. Ao escapar, compare o total de desafios com o bônus de fuga indicado no resultado. |
| **Coerência com o GDD** | Observe a exploração livre, as pistas de direção, os desafios e os desfechos de fuga ou derrota. |

O enunciado prevê **10% para os itens solicitados**, **10% para a apresentação**, **20% para o aceite dos avaliadores** e **60% para o jogo funcionando e coerente com o GDD e os requisitos mínimos**. Os itens de entrega são o link do repositório, o GDD, os slides para a turma e o vídeo de apresentação para os avaliadores externos.

## Referências e créditos

- **Fábio Corsini.** *Semana 02: Fundamentos de Desenvolvimento de Jogos Digitais*, slide 19. Referência da disciplina para os tópicos do GDD.
- **Sarah J. Maas.** *Trono de Vidro*. Referência narrativa e atmosférica.
- **That Level Again**, de IamTagir. Referência para variar as regras e os efeitos das salas mantendo uma estrutura visual familiar. [Página oficial no Google Play](https://play.google.com/store/apps/details?id=ru.iamtagir.game.android)
- **Arte de ambiente.** [RF Catacombs v1.0](assets/environments/RF_Catacombs_v1.0/public-license.txt), de Szadi art, e [RPGW Caves v2.1](assets/environments/RPGW_Caves_v2.1/_license.txt). Consulte as licenças que acompanham os recursos.
- **Áudio.** A trilha e parte dos efeitos sonoros foram geradas com auxílio de inteligência artificial. Outros efeitos foram encontrados em plataformas que oferecem recursos de uso livre, como a Pixabay.
