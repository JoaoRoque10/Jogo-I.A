# Véu de Cinzas • Da cabana à cidade anã

[Planta com distâncias e cotas](PLANTA.md) · [Créditos e licenças](../assets/CREDITOS.md)

## Abrir no Godot 4.8

1. Importe `veu/project.godot`. **F5** abre a área de gameplay. Para testar só o cenário, abra `res://mundo/teste/06_cidade.tscn` e use **F6**.
2. Dê foco à janela. **WASD** acompanha a direção horizontal da câmera. Segure **Shift** para correr. Arraste com o botão direito para girar a vista e solte para mantê-la. **Roda** ou **= / −** ajusta o zoom. **F** retorna à câmera guiada com o norte no alto. Use essa vista para seguir as direções da tabela. **F8** encerra o teste no editor.
3. Siga a estrada calçada. A casa fica à esquerda antes da ponte. A 4,60 m/s, espere cerca de 78 s até a ponte e mais 17 s até a praça. As placas de castelo e lago junto à cabana continuam indicando saídas bloqueadas.
4. Para testar um único local, selecione a raiz `Percorrer` da cena 06, atribua um dos marcadores da tabela em **Ponto de teste** pelo Inspetor e use **F6**. Expanda as instâncias na árvore para localizar os marcadores. Limpe esse campo após o teste para voltar ao início e rodar a validação automática.

Na cena 06, selecione **Capsula** para editar as velocidades de caminhada (4,60 m/s) e corrida (7,36 m/s), a transição entre clipes e a rapidez do giro do personagem. Selecione **Percorrer** para editar a sensibilidade, a distância inicial e o passo da roda.

## Percurso e capturas

As cenas dos oito locais ficam em `res://mundo/cidade/`. As posições abaixo são caminhos a partir de `Percorrer`. Na praça, o losango de bronze marca o cruzamento. Volte a ele entre as visitas.

| Local e cena | Ponto de teste | O que testar e fotografar |
|---|---|---|
| Vale · `../mundo_exterior.tscn` | `Exterior/Marcos/Inicio` e `Exterior/Marcos/EntradaClareira` | Enquadre o horizonte na saída e na clareira. Verifique o contraste da cidade com o céu. |
| 1 · `chegada.tscn` | `Cidade/Chegada/Ponte` | Aproxime-se do parapeito para ver o rio. Volte ao meio e passe pelo arco. |
| 2 · `centro.tscn` | `Cidade/Centro/Praca` | Fotografe o losango, as galerias e a subida. Confira se Astolfo permanece visível sob os arcos. |
| 3 · `forja.tscn` | `Cidade/Forja/Entrada` | Siga para oeste com **A**, passe pelas bigornas e enquadre as três fornalhas e a mesa de moldes. |
| 4 · `casa.tscn` | `Cidade/CasaDom/Porta` | Entre com **W** e recue com **S**. Compare a lareira com a fachada e confira a volta do telhado. |
| 5 · `comercio.tscn` | `Cidade/Comercio/Entrada` | Avance com **D** até as bancas, equipamentos de oficina e depósito. Confira o acesso à descida. |
| 6 · `biblioteca.tscn` | `Cidade/Biblioteca/Porta` | Entre com **W**, enquadre as mesas e as estantes. Saia pelo mesmo vão. |
| 7 · `castelo.tscn` | `Cidade/Castelo/Saida` | Caminhe entre os guardiões. Verifique a barreira na porta e volte à praça pela rampa. |
| 8 · `minas.tscn` | `Cidade/Minas/Entrada` | Vá à direita, siga o trilho do meio e teste o bloqueio. Compare as três bocas e volte pela rampa. |

Envie as capturas com o nome do local e a resolução da janela. Se aparecer um obstáculo na frente da câmera, inclua a posição e a direção do movimento.

## Comparação com as referências

O livro da campanha, versão 0.2, orienta a visita à família antes da entrada na montanha, a função dos postos da forja e o caráter comum da biblioteca. A ilustração orienta a pedra cinza, as ameias, as faixas metálicas, os arcos, os guardiões e a luz quente.

**PROPOSTA** — todos os detalhes espaciais e ornamentais sem medida ou desenho específico nas referências, incluindo a distribuição dos bairros, a casa à esquerda da ponte, o losango de orientação, as cores dos toldos, o número de fornalhas e a sinalização da mina central com dois braseiros. As galerias de fundo e as pontes laterais compõem a vista do abismo. A ponte central é a travessia jogável.

| Conferência das capturas do Godot | Ajuste realizado |
|---|---|
| O vale seco da cena 05 deixava o horizonte quase vazio. | Na cena 06, a estrada ganhou pedra, pinheiros e musgo. A câmera inicial mostra a cidade entre os picos. |
| Janelas repetidas e largas davam aspecto contemporâneo às torres. | Aberturas estreitas, arcos, contrafortes, ameias e telhados de alturas variadas. |
| A bancada da forja ficava escura e a frente da biblioteca cruzava a visão do interior. | Iluminação local nas bancadas e recorte das peças dianteiras e da cobertura. |
| Um vagonete cobria a cápsula na aproximação da mina principal. | Vagonetes nos trilhos laterais e eixo central desimpedido. |

**Diferenças que permanecem.** A arte apresenta a fortaleza inteira em vista oblíqua. A câmera de jogo mostra a chegada e o castelo em patamares separados. A entrada da ponte é aberta e a do rei está fechada. Rampas contínuas permitem a circulação da cápsula. Pedra, entalhes e estátuas têm formas simplificadas. Os guardiões são esculturas. Os guardas e demais personagens têm posições reservadas por `Marker3D`. A entrega cobre apenas o ambiente.

## Ajustar e validar

- `montanha.tscn` reúne as oito cenas e a escarpa. Abra cada cena separada para editar os marcadores. Nos scripts de cada local, `volume()` monta os pisos e fechamentos e `detalhar()` acrescenta mobiliário e ornamentos. As peças comuns ficam em `pecas/construcao.gd` e `pecas/guardiao.gd`.
- A cena 06 ativa `ligar_cidade` no exterior. A cena 05 conserva a passagem anterior bloqueada. A câmera em `../teste/cidade.gd` oculta conjuntos visuais do grupo `ocultar_frente` sem desligar colisores.
- Para verificar as formas, ative **Depurar → Formas de colisão visíveis** antes de executar. Na primeira importação, avisos sobre a luz ambiente dos materiais OBJ vêm dos arquivos MTL originais.

No diretório que contém `project.godot`, com o Godot no PATH e os recursos já importados, execute

```sh
godot --headless --fixed-fps 60 --script res://mundo/teste/validar_cidade.gd
godot --headless --fixed-fps 60 --script res://mundo/teste/validar_controles.gd
godot --headless --fixed-fps 60 --script res://mundo/teste/validar_bordas.gd
godot --resolution 640x360 --fixed-fps 60 --script res://mundo/teste/validar_camera.gd
godot --headless --fixed-fps 60 --script res://mundo/teste/validar.gd
```

| Teste | O que verifica |
|---|---|
| Cidade | Percorre a estrada e os ramais com Astolfo, pressiona os parapeitos e as barreiras principais e confere o espaço livre nos marcadores. |
| Controles | Simula teclas, botão direito, movimento do mouse e roda. Confere velocidades, mudanças de clipe, direção relativa e passagens correndo. |
| Bordas | Parte da praça e verifica o piso a cada 25 cm até a cabeceira sul, bem como o acesso aos marcadores da cidade. |
| Câmera | Abre uma janela com a malha de Astolfo temporariamente verde. Confere o centro do personagem e o segmento até a lente no percurso e nas vistas orbitais. Para incluir mais 10.080 vistas da Zona 1, execute na pasta `veu` o comando `godot --resolution 800x450 --disable-vsync --fixed-fps 60 --script res://mundo/teste/validar_camera.gd -- --zona1`. Deixe a janela aberta até o teste encerrar sozinho. |
| Exterior | Verifica as etapas anteriores da estrada até a passagem bloqueada. |

As verificações usam os eixos e dimensões desta planta. Se mover uma construção, confira os destinos em `validar_cidade.gd` e os pontos em `validar_camera.gd`. Ainda vale testar desvios entre móveis, cantos e retornos diagonais.
