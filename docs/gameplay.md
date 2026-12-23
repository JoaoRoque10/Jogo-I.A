# Véu de Cinzas • Área de teste

Abra `veu/project.godot` no Godot 4.8 e pressione F5. A cena herdada `jogo/campo.tscn` aproveita o mundo da cena 06 sem alterar a geografia. O projeto aceita o argumento de usuário `--leve` após o separador `--`. O protótipo de interface e os diálogos desta entrega são exclusivos da área de teste.

## Percurso recomendado

1. Fale com o ferreiro usando E. Descanse para restaurar PV e Foco. A missão é única. Para testar a divisão do grupo, deixe para aceitá-la após a emboscada.
2. Caminhe com WASD e corra com Shift. Segure o botão direito para orbitar, use a roda para zoom e F para voltar à vista guiada. O círculo verde fica fora da estrada principal, na saída do lago. F3 permite desligar a zona na exploração. No editor, desmarque Zona ativa em Gameplay para iniciar sem ela.
3. Dentro do combate, o círculo dourado mostra o orçamento restante de 6 m, sem descontar visualmente obstáculos. A física continua bloqueando a passagem. Mova com WASD antes da ação. Use T para mudar o alvo. As teclas 1 a 5 fazem ataque, habilidade, defesa, poção e fim de turno. Uma ação válida encerra o turno. L abre o registro, I mostra mochila e relações. A câmera guiada sobe na luta para evitar o pinheiro do lago.
4. Após a vitória, volte à cabana. Venda o osso por 1 moeda ou o fragmento por 3. Para reforçar armadura, entregue um fragmento por visita como crédito de forja. Ele é consumido e libera o próximo guerreiro. Três unidades entre crédito e mochila compram +1 Defesa uma vez por pessoa. Saia a mais de 6,6 m e retorne ao raio de 4,6 m para testar o reaparecimento. Se ainda tiver o saque daquele inimigo, ele permanece ausente.
5. Siga as lajes ao norte até a clareira ou use F3 e Ir à entrada da clareira. Avance alguns metros. Ajudar os irmãos dá +20 e recruta Dom no fim. O irmão participa apenas da luta. O último sobrevivente assume a identidade do dissidente e pode ser recrutado por +15. Apoiar os ladinos dá −40. Depois de derrubar os irmãos, defenda o dissidente até a vitória para recrutá-lo ou abandone-o. Seguir adiante deixa Astolfo sozinho. Confira a reação do ferreiro.
6. Troque por Tab ou clique num retrato. No combate a troca entra em vigor no próximo turno, sem alterar a iniciativa. Com G marque o personagem atual para esperar e troque para outro. Selecioná-lo de novo cancela a espera. P alterna a postura do personagem atual para quando a IA assumir. A postura agressiva usa Foco, a defensiva guarda posição diante de alvos distantes e o apoio prioriza ameaças próximas ao líder. A IA não usa poções. Os aliados temporários são controlados pela IA.
7. Volte ao ferreiro com os recrutados. Na missão, clique em cada nome para alternar entre acompanhar, aguardar, buscar ervas ou separar carvão. Astolfo precisa vencer uma patrulha. Se não houver inimigos, entregue ou venda o saque na cabana e retorne. Vitória dá 5 moedas. Cada tarefa tem uma única rolagem de d20 contra 10 e rende uma poção ou 2 moedas se bem-sucedida. Os ausentes esperam na cabana e voltam a ser selecionáveis. A derrota não os mata.
8. F5 salva durante a exploração e F9 carrega, com a janela do jogo em foco. Também há botões no F3. O slot local é `user://veu_campo_1.save`. Não há gravação automática, nem salvamento no meio de uma luta. F3 permite repetir o farm em andamento, restaurar a emboscada ou limpar o slot com confirmação. Restaurar a emboscada desfaz também o progresso posterior na sessão. A derrota da emboscada oferece repetir ou recuar.

## Decisões de implementação

- Estado em `Gameplay.s` com fichas em execução, marcas, relações, grupo, expedição, inventário e tarefas. Definições em `jogo/dados/*.tres`. Os irmãos usam o Barbarian em escala mais baixa e larga, com tons diferentes. O anão da cabana também é provisório.
- Os modelos e clipes em `jogo/modelos` são KayKit Adventurers 2.0 e Skeletons 1.1, de Kay Lousberg, CC0. As duas licenças acompanham o projeto. Os retratos foram renderizados no Godot. Astolfo continua com o modelo fornecido para o projeto. O golpe usa avanço visual e clarão, sem clipe dedicado de ataque. Os KayKit usam Hit_A e Death_A.
- A lança alcança 2 m, as demais armas 1,5 m. Os esqueletos têm DES 10 e FOR 10 ou 12 para os danos solicitados. Foco é consumido na tentativa. Há três poções iniciais. XP e nível são compartilhados. O teto é nível 2 e não acrescentei bônus de atributos por nível.
- Em derrota no farm, a expedição perde apenas o saque novo. XP já ganho permanece e consumíveis usados continuam gastos. O grupo recupera PV e Foco na cabana. Caídos do grupo após vitória voltam com 1 PV. Perder o dissidente ao defendê-lo também oferece repetição.
- A navegação é uma grade A* local de 0,8 m consultada por agente, com correção de distância e colisões. A área validada é a da cabana à clareira. O comportamento em passagens da cidade, multidões e separações muito longas continua fora do teste.

## Regressão

Dentro de `veu`, com o Godot no PATH, rode os comandos abaixo. O teste usa um slot temporário próprio e não toca no salvamento de jogo.

```sh
godot --headless --import
godot --headless --fixed-fps 60 --script res://jogo/validar_campo.gd --quit-after 180
```

Confira as mensagens HISTORIA OK, MISSAO E SAVE OK e FARM, ESCOLHAS, TROCA E DADOS OK e a ausência de erros. O teste fixa algumas rolagens, baixas e posições para isolar as regras. Os ensaios separados de combate completo usaram movimento simulado e dados com semente fixa. As versões de cada etapa são cópias incrementais de `jogo` e `project.godot` aplicáveis sobre a pasta `veu` do backup inicial.
