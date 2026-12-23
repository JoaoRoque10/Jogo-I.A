# Véu de Cinzas • Etapa 1

Este é o projeto novo. O projeto anterior permanece na pasta imediatamente acima, com seus próprios arquivos. O ZIP da etapa 1 contém somente o projeto novo.

## Abrir e testar

1. Se estiver usando o ZIP, extraia tudo primeiro. No gerenciador de projetos do Godot 4.8 estável, clique em **Importar**.
2. No repositório, selecione `veu/project.godot`. Se extraiu o ZIP, selecione o `project.godot` dentro da pasta extraída.
3. Abra o projeto e aguarde a importação dos recursos. A cena principal já está configurada. Não é necessário criar nós, importar plugins ou conectar sinais.
4. Pressione **F5** para iniciar. Para editar a sala, abra `res://cenas/cabana.tscn`. Use **F8** para parar.
5. Se a janela estiver embutida no editor, clique dentro do jogo para dar foco ao teclado.

| Controle | Efeito |
|---|---|
| W A S D | Caminha na direção da tela. A diagonal mantém a velocidade. |
| Q / R | Gira a câmera para cada lado enquanto a tecla estiver pressionada. |
| Roda do mouse ou = / - | Aproxima e afasta a câmera. |
| F | Restaura o ângulo e o zoom iniciais. |
| E ou clique no aviso inferior | Abre ou fecha a interação próxima. |
| Esc ou clique na caixa aberta | Fecha o texto. Afastar-se também fecha a caixa. |

No ângulo inicial, o velho anão fica acima e à esquerda de Astolfo, perto do fogo. As provisões ficam sobre a mesa à direita. Chegue perto de cada losango até aparecer o aviso. Fale com o anão, examine a comida e tente atravessar a mesa e as paredes. Gire a câmera até o lado oposto e confirme que **W** continua levando para o alto da tela. Algumas paredes ficam ocultas durante o giro e continuam bloqueando a passagem.

Para remapear, abra **Projeto → Configurações do Projeto → Mapa de Entrada**. As ações de Tab, I, C, J e menu estão reservadas para as próximas etapas. Nesta versão Esc fecha a interação. O protótipo inicia direto na sala, sem alterar inventário, XP ou progresso da história.

## Arquivos completos

Todos os caminhos abaixo começam em `veu/`, equivalente a `res://` no editor.

| Caminho | Função |
|---|---|
| `project.godot` | Cena inicial, Input Map, resolução e renderizador Compatibility. |
| `cenas/cabana.tscn` | Posicionamento, luz, câmera, colisões, NPC, mesa e interface. |
| `cenas/astolfo.tscn` | Corpo físico, sprite, anel e sombra do jogador. |
| `scripts/sala.gd` | Procura o alvo próximo e controla a interação. |
| `scripts/explorador.gd` | Movimento relativo à câmera e animação simples de passos. |
| `scripts/orbita.gd` | Seguimento, giro, zoom e retorno à posição inicial. |
| `scripts/oficina.gd` | Funções de construção das formas, materiais, luzes e colisões. |
| `scripts/cabana.gd` | Piso, paredes, lareira animada e objetos do ambiente. |
| `scripts/mesa.gd` | Mesa, refeição e velas. |
| `scripts/interface.gd` | Retrato, PV e XP iniciais, bússola, controles, marcadores e caixa de texto. |
| `dados/historia.json` | Dados iniciais de Astolfo, lança e textos das duas interações. |
| `arte/astolfo.png` | Retrato recuperado do protótipo. |
| `arte/mountain.png` | Vista pelas janelas. |
| `arte/scene.png` | Fundo da cena. |
| `arte/astolfo_corpo.svg` | Sprite provisório de Astolfo. |
| `arte/anao.svg` | Sprite provisório do velho anão. |
| `arte/tapete.svg` | Desenho do tapete. |
| `arte/selo.svg` | Ícone do projeto. |
| `testes/etapa1.gd` | Testes automatizados de exploração. |

Os arquivos `.import` e `.uid` que acompanham as artes e os scripts são metadados do Godot. Mantenha-os no projeto. A pasta `.godot/` é gerada localmente.

## Como alterar o cenário

Os personagens são Sprite3D orientados para a câmera. Para trocar o desenho, selecione **Sprite** na cena de Astolfo ou em **Anao** na cabana e substitua **Texture** no Inspetor. Ajuste **Pixel Size** e a altura para manter os pés no piso. Para reposicionar os alvos, mova os nós **Anao** e **Provisoes** na cena da cabana. As colisões acompanham cada nó.

O cenário e a mesa usam scripts `@tool` para gerar as formas também no editor. Altere a disposição das peças em `cabana.gd` e `mesa.gd` e reabra a cena. A rotação da câmera e o corte das paredes são aplicados ao executar.

## Referências e limites

- As imagens PNG vieram da pasta `dist/` do protótipo no commit `c10adfa`. O retrato permanente e a paleta de verde escuro, dourado envelhecido e texto claro retomam a interface anterior.
- O livro da campanha 0.2 forneceu a ficha, a fala do velho anão e a descrição das provisões. A sala permite repetir essas interações livremente.
- Decisões confirmadas pelo autor. Cauda do Abismo é a lança de Astolfo. Ele inicia com Presença ameaçadora, resultando em Intimidação +6 (CAR +2, treinamento +2, talento +2). As rolagens entram na etapa 2.
- **PROPOSTA** — a planta da cabana, os objetos de cena, o desenho dos sprites e os atalhos de câmera são provisórios. A comida serve como alvo de inspeção. Nenhuma aquisição é registrada.
- **A DEFINIR** — o acabamento da arte e os detalhes ainda em aberto da campanha. O teste não escolhe rotas nem confirma a origem dos poderes de Astolfo.

## Teste automático opcional

Na pasta que contém este arquivo, se o executável do Godot estiver no PATH, execute

```sh
godot --headless --import
godot --headless --fixed-fps 60 --script res://testes/etapa1.gd
```

O resultado esperado é `Etapa 1 | Falhas: 0`. A importação e os testes usam apenas Godot e GDScript. A exportação para Windows e navegador será validada na etapa 6.
