# Véu de Cinzas • Da cabana à metade da subida

## Delimitação e inventário anterior à montagem

Esta seção foi gravada antes da aplicação dos recursos do primeiro trecho. O [inventário completo da etapa anterior](#inventário-da-integração-de-astolfo) foi mantido abaixo. Revi os recursos da raiz, de `veu`, da pasta de mapas e dos kits KayKit. O projeto jogável continua em `veu/project.godot`, cena `res://mundo/teste/06_cidade.tscn`. A cópia `Veu-antes-da-trilha.zip` preserva os 403 arquivos de trabalho anteriores, inclusive os ainda sem commit, sem a base Git e os caches .godot. As entradas foram verificadas por SHA-256. Para recuperar, extraia a cópia em uma pasta separada.

### Distância pela trilha em três dimensões

A origem é a face externa das tábuas da porta da cabana em (−9,50, 0, −3,27). O percurso desce 3,27 m até o eixo do ramal de lajes, segue 9,50 m até o cruzamento (0, 0, 0), percorre 360,28 m de curvas e rampas de `percurso.gd` até (0, 28, −292) e mais 35 m de ponte até o marcador `Cidade/Chegada/Porta` em (0, 28, −327). O destino é o limiar de entrada da cidade. O portão real fica mais adiante. A soma de segmentos de 1 cm no eixo longitudinal considera a altura e o deslocamento lateral da curva, sem contar o relevo decorativo de cada pedra.

| Referência | Distância desde a porta | Coordenadas globais X / Y / Z em metros |
|---|---:|---|
| Meio do trecho editável, 25% da rota | 102,01 m | −10,306 / 3,384 / −82,657 |
| Entrada e saída da clareira | 156,95 a 188,95 m | 0 / 6 / −132 até 0 / 6 / −164 |
| Limite da intervenção, 50% da rota | 204,03 m | 7,504 / 8,209 / −176,251 |
| Entrada da cidade | 408,05 m | 0 / 28 / −327 |

A clareira está inteira dentro da primeira metade. Preservar os cinco pontos de anões e ladinos, marcar uma sexta posição para o protagonista e manter a estrada livre. A distribuição dos adereços e o acabamento das margens são **PROPOSTA**. Sem mudanças no relevo, câmera, comandos, Astolfo ou segunda metade.

### Recursos disponíveis, escolha e riscos

O inventário externo continua com 3.641 arquivos contando formatos alternativos e prévias. Não apareceu outro pacote. A versão local já tem o Astolfo 3D e nove GLB do Dungeon. A novidade para este segmento é a seleção de módulos externos de Kenney combinados com peças já importadas.

| Material revisto | Aplicação prevista e critério |
|---|---|
| Kenney Fantasy Town Kit 2.0, [CC0](https://creativecommons.org/publicdomain/zero/1.0/) no License.txt | Cinco GLB estáticos low poly de `Free Sample/Package/Models/GLB format`. Pinheiros tree-high e tree-high-crooked com 2,97 de altura na origem para grupos jovens, rock-wide e rock-large de cerca de 1,0 a 1,16 de altura para encostas e cobertura e fence-broken de 1 × 0,38 para remates de madeira. Sem colisões prontas. Preservar a pasta Textures e a colormap.png deste kit. A paleta de Mini Arena tem o mesmo nome e outras cores. Conferidos os arquivos de origem com o ZIP Fantasy Town. |
| Quaternius, monogon e malhas do projeto | A cerca de madeira glTF + BIN e mapas WoodTrim já está carregada e mede pouco mais de 2 m. Usar trechos descontínuos com comprimentos e recuos diferentes. Manter as caixas, lenha e carrinho existentes, os troncos, a vegetação e os blocos de cobertura. As peças monogon com CC BY-ND ficam intactas. Usar pedra cinza, musgo e detalhes de bronze da cidade como referência para os últimos metros. |
| KayKit Dungeon Pack 1.0, CC0 | Reutilizar só objetos de oficina adequados ao ar livre, como o martelo comum, o balde e o barril. Os GLB usam cores de materiais, sem textura externa, animação ou colisão. Corrigir os pivôs e apoiar ferramenta e recipiente no tampo ou no piso. Brasa, fumaça, letreiro e metal aquecido dão sinal de uso sem personagens. Excluir paredes, túneis, tesouros e armadilhas. |
| KayKit Adventurers, Skeletons e Board Game Bits, CC0 | Personagens com esqueleto, acessórios, clipes separados e peças de tabuleiro permanecem fora. Nenhuma necessidade de animação, personagem adicional, mecânica ou escala simbólica neste trabalho. |
| Demais pacotes e artes legadas | Não importar a arena, as salas VOX/OBJ, sprites antigos, texturas 2K adicionais, prédios completos ou mapas de origem incerta. Evita mistura de estilos, redistribuição sem comprovação e alteração de geografia. |

Prever colisões apenas para obstáculos reais. Evitar blocos altos sobre a linha de visão da cidade, placas dentro da pista e cercas sem contato com o solo inclinado. Agrupar malhas repetidas, limitar luzes e partículas, verificar o custo com e sem a intervenção em percurso equivalente. As licenças de um kit não se estendem aos arquivos vizinhos na pasta compartilhada.

## Resultado da primeira metade

A cena `06_cidade.tscn` instancia `PrimeiraMetade` como ramo independente. Os três marcadores estão em [primeira_metade.tscn](../veu/mundo/trecho/primeira_metade.tscn). A geografia, o personagem, os controles e a câmera são os mesmos. Os marcos de distância ficam visíveis no editor. Veja a [lista de arquivos](arquivos_trilha.md) e os [créditos](../veu/mundo/assets/CREDITOS.md).

- **Cabana.** A bigorna no letreiro identifica a oficina. Ferro incandescente, fumaça, martelo, balde e barril sugerem uso recente. Mantive a vista da cidade sobre o telhado.
- **Trilha.** As cercas seguem a inclinação do terreno em sete trechos de comprimentos variados. Grupos de pinheiros, tufos, pedras com musgo e seixos alternam os lados. Recuei duas placas no entroncamento. Perto de `MeioDoTrecho`, um lampião ilumina a curva e uma placa indica Cidade Anã na subida e Cabana na volta.
- **Clareira.** Oito rochas formam coberturas nas margens e junto ao desnível. Acrescentei `ProtagonistaClareira` aos cinco marcadores de posição já existentes. Não foram criados personagens ou eventos.
- **Subida.** A concentração de rochas aumenta após a clareira. A estátua de pedra e o braseiro usam o cinza e o dourado da cidade. O ponto exato de 50% fica logo acima deles, no eixo da pista em `PrimeiraMetade/MetadeDaTrilha`. A segunda metade permanece como estava.

### Como testar

1. Importe `veu/project.godot` no Godot 4.8 e pressione F5. Confira a oficina e o castelo ao fundo. Use WASD e siga a estrada de lajes em direção à montanha.
2. Passe entre o lampião e a placa Cidade Anã. Gire com o botão direito pressionado, ajuste a distância com a roda e use F para retomar a câmera guiada.
3. Atravesse a clareira e suba entre a estátua e o braseiro. Vire para ver o vale. Repita segurando Shift para correr. Para inspecionar posições exatas, no editor abra a cena `mundo/trecho/primeira_metade.tscn` ou, na cena principal, examine o ramo `PrimeiraMetade` na árvore remota durante a execução.

As cinco capturas da pasta `Capturas-Trilha` do pacote foram renderizadas no jogo com a câmera em ângulos de órbita. A última mostra a vista de volta para o vale, a partir do marco. A cidade aparece da cabana e da clareira. As curvas e os pinheiros a encobrem em parte do caminho.

### Verificações executadas

O teste [validar_trecho.gd](../veu/mundo/teste/validar_trecho.gd) mede a trilha, verifica os marcos com tolerância de 1 cm e usa as ações de entrada do controlador em tempo de execução. Para reproduzir a partir da raiz após a importação, use o executável do Godot 4.8 com estes argumentos.

```text
godot --path veu --fixed-fps 60 --resolution 1280x720 --disable-vsync --script res://mundo/teste/validar_trecho.gd
```

- Os dois percursos chegaram ao marco sem contatos de parede nem quadros no ar. Foram 44,23 s simulados andando e 27,65 s correndo. O corpo parte 35 cm à frente da porta e encerra o teste a menos de 14 cm do alvo. A trajetória suaviza as curvas, por isso as distâncias percorridas pelo corpo foram 203,47 e 203,51 m.
- As 706 amostras laterais da pista e as seis posições da clareira passaram no teste com a forma física do jogador. A verificação de 75 apoios encontrou desvio máximo de 2,4 cm na origem. Os postes compartilhados de cercas são intencionais. Foram testadas as bases de 541 instâncias e de quatro objetos da oficina.
- A verificação de limite usou os vértices das 640 instâncias agrupadas em MultiMesh e as caixas das demais peças. A menor folga nas malhas agrupadas foi 81 cm. O cenário usa uma semente fixa para manter os mesmos agrupamentos em cada execução.
- Os testes de regressão passaram sem falhas em 1.115 amostras da câmera, 62.255 amostras das bordas, 82 verificações da cidade e 27 dos controles.

### Custo de renderização e limites

Comparei a cena sem e com o ramo `PrimeiraMetade` no mesmo processo, em uma GeForce RTX 4060, OpenGL Compatibility, 1280 × 720, sem VSync. A simulação avançou em passos de 1/60 s. Os tempos abaixo são intervalos reais entre quadros da simulação e incluem CPU e renderização. O p95 é o tempo dentro do qual terminaram 95% dos quadros.

| Movimento | Média sem / com | p95 sem / com | Chamadas de desenho médias sem / com |
|---|---:|---:|---:|
| Caminhada | 2,47 / 2,62 ms | 3,61 / 3,49 ms | 545 / 643 |
| Corrida | 2,52 / 2,71 ms | 3,64 / 3,68 ms | 545 / 643 |

O custo médio adicional medido foi de 0,15 a 0,19 ms por quadro e 98 chamadas de desenho. Uma comparação local não prevê o desempenho em outras máquinas. A entrada foi automatizada. A revisão visual incluiu as capturas, as placas e a linha de visão da cidade. Não houve teste manual de teclado físico nem inspeção de cada folha sob todos os ângulos de órbita. A análise de apoio detecta folgas nas bases e a de colisão testa volumes físicos, sem excluir toda interseção visual entre ramos e pedras.

---

## Inventário da integração de Astolfo

**Histórico.** As seções a seguir registram o estado e os ensaios da etapa anterior. Para testar a trilha atual, use as instruções acima.

Este plano foi gravado antes de integrar o personagem e os adereços. Abrange o repositório em `jogo_godot`, a pasta local `Downloads/assets mapas medieval` e os respectivos pacotes. As contagens de formatos alternativos representam exportações de uma mesma peça. As medidas são amostras em unidades de origem. No mundo, uma unidade representa um metro.

## Estado de partida e preservação

- Godot 4.8 estável, renderizador Compatibility. O projeto da raiz é um protótipo distinto, sem cena inicial configurada. O projeto de trabalho está em `veu/project.godot`. A cena inicial anterior é `res://cenas/cabana.tscn`, com Sprite3D e órbita ortográfica em `scripts/explorador.gd` e `scripts/orbita.gd`.
- A última versão jogada foi `res://mundo/teste/06_cidade.tscn`. O corpo `Capsula` é um CharacterBody3D de raio 0,39 m e altura 1,82 m. O controlador usa WASD nos eixos do mundo a 4 m/s. A câmera é posicionada por `percorrer.gd` e `cidade.gd`, com cortes de fachada. O Input Map já traz WASD, roda, +/−, F e comandos do interior. Faltam Shift e botão direito.
- Antes das alterações foi criado `Veu-pre-Astolfo.zip`, fora da árvore do jogo. Contém os 376 arquivos de trabalho, incluindo a pasta ainda não rastreada `veu/mundo` e alterações locais, exceto histórico Git e caches .godot. Todas as entradas foram comparadas por SHA-256 com suas fontes. Para recuperar, extraia numa pasta nova e importe seu `veu/project.godot`. SHA-256 do ZIP `BF479D9205F0485A65C770EC410376E8EB3D67A25E62D2BD5AF5DE1907D2D6F1`.

## Material que já existia no repositório

| Conjunto | Inspeção, uso e decisão |
|---|---|
| Raiz • Knight | 32 folhas PNG em oito direções e quatro sequências de 17, 11, 8 e 15 quadros de 256 px. Player antigo anima o sprite por script. Sem licença local identificada. Manter isolado. |
| Raiz • medieval_village | 29 glTF com BIN e 21 PNG, dos quais 18 de 2048². Módulos estáticos, sem esqueleto ou colisão nomeada. Piso de 2 × 2, parede com 3,123 de altura, porta de 1,118 × 2,1. A arquitetura modular tem proporções diferentes da praça. Preservar a cerca já reutilizada. |
| Interior e ícone | Três PNG e quatro SVG em `veu/arte`, incluindo Astolfo, anão, fundo e tapete. Artes já presentes no projeto. Sem licença externa nova atribuída. Preservar a cena independente e seus controles. |
| Vale e cidade | Pisos, edifícios, fogueiras, vegetação e rochas gerados em GDScript, com colisões próprias e materiais por cores. Oito conjuntos estáticos OBJ/MTL/PNG de Max Parata com paletas 256 × 1 e cerca glTF da Quaternius com três mapas WoodTrim. A cerca mede 2,064 × 0,838 × 0,12, com caixa de 2,06 × 0,87 × 0,16. Caixas de 0,4 são ampliadas em 2,95 vezes. As rochas distantes, com até 12.396 faces OBJ, ficam fora da circulação. Reaproveitar como estão. |

[Créditos do projeto](../veu/mundo/assets/CREDITOS.md). [Voxel Medieval Town](https://maxparata.itch.io/medievaltown-monogon) e [Rocky Mountains](https://maxparata.itch.io/rocky-mountains) de Max Parata usam [CC BY-ND 4.0](https://creativecommons.org/licenses/by-nd/4.0/). Manter originais e atribuição. A cerca de [Medieval Village MegaKit](https://quaternius.com/packs/medievalvillagemegakit.html) usa CC0.

## Novos arquivos e alternativas disponíveis

A pasta de recursos contém 3.641 arquivos incluindo cópias, materiais e prévias. A análise agrupou variantes por kit e examinou os cabeçalhos e dependências glTF/GLB, clipes, nomes de colisão e amostras de dimensões. Não houve teste individual de cada exportação FBX, DAE ou OBJ.

| Origem | Formato, escala e animação | Destino |
|---|---|---|
| `personagens/Astolfo cavaleiro.glb` | GLB glTF 2.0 com PNG incorporado, cores de materiais, esqueleto, lança presa à mão e 7.348 triângulos no arquivo. Frente em +Z. Altura medida no Godot em repouso de 2,858 até os chifres. Pés a −0,0014. Idle_A e Walking_A duram 1,067 s cada, Running_A dura 0,8 s. Sem corpo de jogo pronto. | Escolhido. O arquivo foi fornecido pelo autor do projeto. A modificação personalizada não traz licença separada. Não estender automaticamente a ela a licença do cavaleiro base nem redistribuí-la como pacote de assets. |
| KayKit Adventurers 2.0 FREE | Seis personagens GLB/FBX, 23 articulações, PNG embutido e alturas brutas de 2,17 a 2,66. 31 acessórios em glTF + BIN + PNG, FBX ou OBJ/MTL. Bibliotecas separadas de 15 e 11 clipes, com T-Pose repetida. | O cavaleiro comum perderia a cabeça, o manto e a cauda personalizados. Nenhuma segunda biblioteca ou novo NPC. |
| KayKit Skeletons 1.1 FREE | Quatro personagens, 13 acessórios, formatos similares, 23 articulações, altura típica 2,17 e mesmas duas bibliotecas de animação verificadas por hash. | Somente inventário. Sem inimigos, esqueletos, spawns ou alteração do enredo. |
| [KayKit Dungeon 1.0](https://kaylousberg.itch.io/kaykit-dungeon) | Diretório `Models/gltf` na raiz da pasta externa. 185 GLB de cenário estáticos com cores PBR, sem imagens, clipes ou colisores de jogo. Há exportações DAE, FBX e OBJ/MTL e personagens antigos. Parede de 4 × 4 × 1,5 e porta de 6 × 4 × 1,5. | Só objetos de mesa e banca. Evitar troca de vãos, pilares e pisos. A parede com porta chega a 8.988 triângulos. |
| KayKit Board Game Bits 1.0 FREE | 162 miniaturas estáticas glTF + BIN + PNG, FBX e OBJ/MTL. Moeda de diâmetro aproximado 1,04. | Proporções de tabuleiro incompatíveis com o cenário. |
| Kenney • Fantasy Town Kit 2.0 e Mini Arena 1.1 | ZIPs com 167 e 22 peças, respectivamente. GLB, FBX e OBJ, com mapas `Textures/colormap.png` distintos. Parede de 1, piso de 1 × 1, soldado de 0,836 e 25 clipes na arena. CC0 conforme os dois License.txt. | Evitar mistura de paletas homônimas, mudança de escala e substituição de prédios. |
| Amostras, salas e escadas | Os ZIPs de origem separam as peças de Max Parata dos kits Kenney. O Astolfo antigo de Free Sample não tem os três clipes. Outros conjuntos VOX/OBJ/MTL/PNG de salas e escadas não vieram acompanhados de licença textual identificada. | Manter só as referências anteriores com crédito confirmado. Excluir salas e escadas novas também por alterarem o traçado. |

Os quatro arquivos `License.txt` KayKit identificam Kay Lousberg e [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/). Os modelos analisados não oferecem colisão configurada para este projeto. A ausência de nomes de colisão é apenas um indício nas variantes não importadas.

## Plano de aplicação

1. Preservar o corpo, os scripts e as colisões. Na cena 06 usar o GLB original, escala inicial 0,64, calcanhares no piso e rotação pelo deslocamento. As pontas da lança, chifres e cauda são ornamentais. As cenas de teste 01 a 05 conservam a cápsula de referência. Tornar a cena 06 a abertura de `veu` para teste direto, mantendo a cabana em sua cena própria.
2. Expor caminhada de 4,60 m/s e corrida de 7,36 m/s no Inspetor. Usar o eixo horizontal da câmera para WASD, órbita com botão direito e zoom limitado pela geometria. Conferir rotação, soltura do botão, vãos, rampas, paredes, rochas e transições antes de decorar.
3. Usar GLB estático do Dungeon em quatro espaços existentes. Casa da família de Dom recebe prato e caneca sobre a mesa. A biblioteca recebe livros fechados ao lado das páginas existentes. A bancada da forja recebe martelo comum e balde. As bancas recebem barris escuros e cerâmica. Cada apoio já é sólido. Assentar a base após rotação e escala, pois o barril de 1 m e o balde de 0,733 m têm origem 0,4 m acima da base.
4. Instanciar apenas os modelos citados e compartilhar os recursos. Conferir contraste das cores com pedra cinza, bronze e iluminação quente. Preservar contornos, marcos, áreas de passagem, luzes e alturas. Não adicionar colisores redundantes, outros personagens ou sistemas de jogo.

## Resultado da integração

O projeto abre na cidade pelo **F5**, com Astolfo na saída da cabana. A sala independente segue disponível em `res://cenas/cabana.tscn` com **F6**. A [lista de arquivos](arquivos_alterados.md) usa o backup como base para distinguir esta entrega das mudanças locais que já estavam em andamento.

- Mantive o GLB original, o CharacterBody3D e a forma física. A cena 06 oculta os dois desenhos da cápsula. A malha gira suavemente pelo deslocamento real. A iluminação de preenchimento acompanha a câmera e atua só na camada de renderização do personagem.
- Os três clipes são copiados em memória, com repetição e mistura de 0,14 s. A reprodução de caminhada usa fator 1,28 e a de corrida 1,50 para acompanhar o passo. Acrescentei uma curva de altura baseada nos pés, sem editar o GLB. Em 30 poses por clipe sobre piso plano, o ponto mais baixo na caminhada passou de −54 mm para −1 mm. Em repouso ficou entre 2 e 3 mm e a corrida preservou a fase aérea.
- O limite invisível da trilha foi separado da superfície física. O limite continua barrando o personagem, e a lente verifica terreno, paredes e rochas com uma esfera de 22 cm de raio. O zoom desejado volta gradualmente após um obstáculo. Áreas exclusivas para a câmera cobrem beirais, ornamentos, grades, escoras e toldos. O ângulo de órbita selecionado permanece ao soltar o botão. A lente pode se erguer junto a uma parede e retorna quando o caminho fica livre.
- A primeira varredura orbital encontrou 12 enquadramentos obstruídos. A verificação após decorar as lojas também encontrou um barril na frente da lente. Cobri a faixa entre o balcão e o toldo com um limite exclusivo da câmera e conferi novamente as mesmas vistas. A amostra antiga que colocava o jogador dentro de uma caixa na mina foi ajustada para fazer a volta pela passagem ao lado.
- Usei nove modelos Dungeon em 16 instâncias sobre superfícies já sólidas. Não houve expansão, alteração das alturas do terreno, inclusão de inimigos ou troca dos sistemas da campanha.

## Teste rápido

1. Abra `veu/project.godot` no Godot 4.8, aguarde a importação e pressione **F5**. Observe o repouso, caminhe com **WASD**, segure **Shift** e solte. Pare diante de uma rocha para conferir a transição para repouso.
2. Arraste com o **botão direito**, solte e caminhe com **W**. A direção acompanha a tela. Use a **roda** entre 3 e 22 m. A inclinação manual aceita de 9° a 73°. **F** restaura o norte e o enquadramento guiado.
3. Entre e saia da casa antes da ponte. Cruze o portão, visite a forja à esquerda, a biblioteca a noroeste e as bancas à direita. Gire a câmera perto dos toldos. Veja o [guia com pontos de partida e comandos dos testes](../veu/mundo/cidade/LEIA-ME.md).
4. No Inspetor da cena 06, o nó **Capsula** expõe velocidades e transição. O nó **Percorrer** expõe sensibilidade e zoom. Os testes de velocidade esperam os valores entregues.

## Verificações executadas

| Execução no Godot 4.8 | Resultado |
|---|---|
| Eventos de teclado e mouse simulados, velocidades, giro, zoom e três passagens correndo | 27 verificações aprovadas |
| Percurso, barreiras, retornos e espaço dos marcadores | 79 verificações aprovadas |
| Piso e bordas em grade de 25 cm | 62.255 amostras e 39 marcos da cidade acessíveis, sem falha |
| Renderização em 640 × 360 e teste do segmento até a câmera | 611 posições e 504 ângulos adicionais em 14 locais, sem falha no teste final |
| Regressão das versões anteriores | 35 verificações do exterior e 16 da cabana aprovadas |
| Capturas em 1280 × 720 | Inspeção de personagem, portas, praça, fachada, minas e acessórios das quatro áreas |

**Limites e pendências.** A importação limpa em Compatibility registrou oito avisos sobre a luz ambiente dos OBJ originais ignorada pelo material PBR. Os controles foram exercitados por eventos sintetizados e as imagens foram inspecionadas no Godot. A sensação de sensibilidade com o mouse físico, outras GPUs, todas as resoluções e cada combinação possível de posição e ângulo ficam para teste manual. O colisor representa o tronco. Ornamentos podem tocar uma superfície quando o personagem passa muito perto dela. O encaixe dos pés foi medido em piso plano, sem cinemática inversa para ajustar cada perna individualmente às encostas. O GLB personalizado segue com a autorização de uso fornecida para este projeto, sem licença pública adicional identificada.
