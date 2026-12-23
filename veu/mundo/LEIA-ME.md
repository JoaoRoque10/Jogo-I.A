# Véu de Cinzas • Terras ao pé da montanha

**Continuação até a cidade anã** — abra `res://mundo/teste/06_cidade.tscn` com **F6**. Consulte a [planta com níveis e distâncias](cidade/PLANTA.md) e o [guia de percurso e testes](cidade/LEIA-ME.md).

## Abrir o exterior

O projeto do repositório é `veu/project.godot`. Abra-o no Godot 4.8, espere a importação terminar e dê um duplo clique em `res://mundo/teste/05_exterior.tscn` no painel de arquivos. **F6** executa a cena aberta. **F5** abre o percurso da cidade com Astolfo.

A cena 05 permanece apenas para regressão. O guia abaixo descreve esse teste isolado.

Clique na janela do jogo para dar foco. Use **W** para avançar ao norte, **A** para a esquerda, **S** para voltar e **D** para a direita. Combine duas teclas nas curvas. **F8** encerra o teste. A cápsula anda a 4 m/s. Não há salto ou interação.

| Etapa e caminho no projeto | O que testar |
|---|---|
| 5 • `res://mundo/teste/05_exterior.tscn` | Percorra a área completa desde a cabana, com sol baixo, névoa e luzes locais. Confira a leitura do chão nas sombras e a abertura da câmera diante da serra. |

### Distâncias de referência

| Trecho | Comprimento aproximado | Cota de chegada |
|---|---:|---:|
| Pátio e entroncamento | 20 m | 0 m |
| Trilha árida | 124 m | 6 m |
| Clareira | 32 m | 6 m |
| Subida | 184 m | 28 m |

A rota medida até o ponto de parada junto à porta é de 359,3 m em 89,8 segundos. As curvas ocupam cerca de 292 m no eixo norte. A distância caminhando inclui os deslocamentos laterais e verticais.

## Editar o mundo

A cena de produção é `res://mundo/mundo_exterior.tscn`. Não contém a cápsula nem a câmera de teste. Instancie-a como uma única peça na origem com escala 1. A geometria usa metros e o norte corresponde a −Z. As saídas são bloqueios físicos. A ligação ao interior e à próxima área fica para outra etapa.

- Em **Marcos**, selecione um Marker3D e pressione **F** para enquadrar o ponto no editor. Os marcadores são **Inicio**, **VelhoAnao**, **EntradaClareira**, **Anao1**, **Anao2**, **Ladino1**, **Ladino2**, **Ladino3**, **SaidaCastelo**, **SaidaLago** e **SaidaMontanha**. Ladino1 ocupa a posição elevada. Não há NPCs instanciados.
- Para testar a partir de outro ponto, altere **Inicio** no Inspetor do nó raiz **Percorrer** da cena de teste para o nome exato de um marcador. O valor é um nome simples, sem barras.
- O nó **Patio** agrupa a forja e as placas. A cena **Portao** é independente. As malhas das peças estão em `pecas/forja.tscn`, `pecas/portao.tscn` e `pecas/baliza.tscn`. Substitua as instâncias ou os scripts de construção mantendo o chão em Y = 0, a frente em +Z e os colisores correspondentes.
- `percurso.gd` controla a curva, a altitude, as margens e o platô. `terreno.gd` gera a superfície e as colisões em setores. A proteção nas laterais permanece mesmo onde há desníveis.
- `paisagem.gd` distribui pedras, capim seco e árvores com semente fixa. `pecas/formas.gd` gera as malhas reutilizadas. As pedras de cobertura e as rochas alcançáveis têm colisão. O cascalho, o capim e os cumes de fundo são decorativos.
- `arredores.gd` instancia as cercas, os objetos da oficina, a barreira do castelo e as balizas. `pecas/placa.gd` desenha as placas físicas. Os modelos e [créditos das licenças](assets/CREDITOS.md) ficam em `assets/`.
- `mundo.gd` combina as etapas. Os scripts com `@tool` geram a geometria no editor e em execução. Depois de alterar um gerador, feche e reabra a cena para reconstruí-la. Mantenha os arquivos .uid e .import, gerados pelo Godot.
- `teste/capsula.tscn`, `teste/capsula.gd` e `teste/percorrer.gd` ficam separados do mundo. A câmera inclinada de teste usa perspectiva para mostrar a montanha, mantém o norte para cima e oculta a cabana quando a cápsula passa por trás dela.

## Validação automática

Execute na pasta que contém o project.godot, usando o caminho do executável do Godot caso ele não esteja no PATH.

```sh
godot --headless --import
godot --headless --fixed-fps 60 --script res://mundo/teste/validar.gd
```

O teste usa os comandos de movimento da cápsula para seguir o percurso. Também verifica os 11 pontos, o piso, a duração, as três saídas, a parede da cabana, a rampa, a cobertura e as bordas. O resultado esperado é **35 verificações e zero falhas**.

O importador OBJ do Godot 4.8 pode avisar que ignora a luz ambiente do material palette em PBR. Os modelos usam as texturas originais e a iluminação da cena.
