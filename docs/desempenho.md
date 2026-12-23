# Véu de Cinzas • Diagnóstico gráfico e divisão de trabalho

## Responsabilidades em jogo_godot

Antigravity mantém GDD, história, direção dos assets, arquitetura de cenas, sinais, Resources, pastas, conteúdo, diálogos, missões, interface e organização de mapas e personagens. Revisa o código e faz os testes de integração.

Codex implementa módulos delimitados, como inventário, física, combate e navegação, com testes locais e medições de desempenho. Para tarefas simples, usar verificações locais reproduzíveis. A seleção de modelo e a cobrança ficam no cliente.

Proposta para trabalhar em paralelo na mesma branch: cada tarefa registra os arquivos sob sua responsabilidade, entradas, saídas, erros esperados e critério de aceitação. Evitar editar a mesma cena ou configuração ao mesmo tempo. Para mudar um contrato, combinar a alteração antes de integrar. Exemplo de inventário: Antigravity define os dados do item e a interface, Codex trata quantidades, capacidade, remoção e testes. Este documento não cria sinais nem Resources.

## Limpeza

O projeto ativo é `veu/project.godot`. O arquivo da raiz abria outro protótipo. Foram arquivados fora do repositório 46 arquivos (7.410.664 bytes), incluindo o protótipo da raiz, o interior antigo com sprites, seus scripts, artes e teste e as cenas 01–04. O backup anterior contém os 432 arquivos de trabalho, sem caches ou histórico Git. Para recuperar, extrair antes.zip em outra pasta e copiar apenas os caminhos desejados da lista arquivados.txt.

A cena 05 é uma dependência de `validar.gd`. Foram preservados os dados narrativos, o ícone e a biblioteca de fontes na raiz. A remoção dos arquivos antigos reduz o volume de fontes e a importação. Essas cenas já estavam fora da cena principal e a limpeza por si só não aumenta o FPS.

## Medição gráfica

Godot 4.8, Compatibility, RTX 4060, janela de 1280 × 720, sem VSync. No diretório veu, com a cena no perfil padrão, executar após importar.

```sh
godot --resolution 1280x720 --disable-vsync --fixed-fps 60 --script res://mundo/teste/medir_graficos.gd
godot --resolution 1280x720 --disable-vsync --fixed-fps 60 --script res://mundo/teste/validar_trecho.gd
godot --resolution 1280x720 --disable-vsync --fixed-fps 60 --script res://mundo/teste/validar_trecho.gd -- --leve
```

O diagnóstico percorre quatro posições e quatro combinações. O modo 0 é o padrão, 1 desativa MSAA 2×, 2 desativa sombras solares, 3 desativa ambos. Após 35 quadros de estabilização, mede o tempo médio de 160 quadros e lê os contadores do último quadro. Os tempos incluem trabalho de CPU e variam com outros processos.

| Vista | Desenhos padrão → leve | Primitivas padrão → leve | Média em ms padrão → leve |
|---|---:|---:|---:|
| Pátio da cabana | 976 → 608 | 1.713.268 → 992.523 | 3,37 → 3,45 |
| Clareira | 671 → 410 | 1.742.516 → 665.888 | 3,01 → 2,43 |
| Ponte | 436 → 188 | 632.704 → 197.330 | 2,02 → 1,85 |
| Praça | 442 → 102 | 601.594 → 94.102 | 1,98 → 1,37 |

As sombras solares explicam praticamente toda a redução das chamadas de desenho. Desligar apenas MSAA não melhorou os tempos de maneira consistente. O perfil leve perde sombras projetadas e suavização nas bordas. O pátio continuou caro e ficou 0,08 ms mais lento nesta amostra. Manter a qualidade original como padrão.

Na primeira metade da trilha, a média passou de 643 para 288 chamadas por quadro tanto andando quanto correndo. Os dois perfis terminaram sem colisões de parede ou quadros no ar. Os tempos dos percursos não foram comparados porque havia outras tarefas simultâneas. A câmera no perfil leve passou em 1.115 amostras. Cidade, bordas e controles passaram com 82, 62.255 e 27 verificações no padrão.

## Próximas medições propostas

1. Separar o custo dos lotes de vegetação e pedras por setor no pátio. Testar distância de visibilidade só para detalhes pequenos e manter a silhueta do castelo. Medir fotos equivalentes antes e depois.
2. Verificar quantas das 70 luzes da árvore realmente afetam cada vista e testar o alcance das luzes locais. A contagem de nós por si só não indica custo por quadro.
3. Repetir em vídeo integrado a 720p, com e sem MSAA, medindo tempo de GPU, memória e percentil 95. Meta proposta de 33,3 ms por quadro para 30 FPS. Ainda não verificada em hardware de entrada.
