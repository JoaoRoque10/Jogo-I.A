# Planta da cidade anã • Entrega 1

Para percorrer o conjunto pronto, abra `res://mundo/teste/06_cidade.tscn` e pressione **F6**. Veja o [guia dos oito locais](LEIA-ME.md).

**PROPOSTA** para todas as cotas, dimensões, formas de conexão e posições a seguir. As funções dos espaços vêm da campanha 0.2 e do pedido. Norte aponta para −Z. A cabana do ferreiro está no nível 0. O desenho é esquemático.

```text
                                  NORTE ↑
                      [7] CASTELO • +40 m
                           portão fechado
                                 │ 44 m
                [6] BIBLIOTECA   │                     [8] MINAS • +24 m
                       │ 18 m    │                      túneis bloqueados
                       │         │                               │
 [3] GRANDE FORJA ─── [2] CENTRO +32 m ─── [5] COMÉRCIO ── descida
       +32 m     20 m      praça axial     20 m    +32 m   28 m de rampa
                                 │ 40 m
                      [1] PORTÃO DA CIDADE +28 m
                                 │
                     ponte de 36 m sobre o rio
                                 │
    [4] CASA DE DOM ──── cabeceira sul +28 m
                    12 m         │
                          subida de 184 m
                                 │
                      clareira +6 m • 32 m
                                 │
                          trilha de 124 m
                                 │
                    saída da cabana • 20 m
```

## Ligações e níveis

- A ponte prolonga o marco final do exterior (0, 28, −292). A entrada da cidade fica em (0, 28, −328). O caminho atravessa o arco, sobe 4 m e desemboca no centro em (0, 32, −368).
- O piso da praça tem um losango de bronze alinhado com o castelo. É uma referência de orientação. A oeste fica a grande forja. A biblioteca ocupa uma lateral discreta a noroeste, fora do eixo real.
- A rua das oficinas sai para leste. A rampa de serviço desce 8 m para os trilhos. A entrada da missão recebe o par de braseiros mais visível. As demais têm luz mais baixa.
- O acesso superior sobe 8 m por uma passarela protegida. A entrada do castelo é fechada, com postos de guarda. É distinta do arco transitável na ponte e da rota para o castelo já sinalizada perto da cabana.
- A casa da família fica na cabeceira sul, antes da entrada na montanha, respeitando a ordem da visita no livro. A ponte permite voltar à praça. O irmão tem uma posição reservada na casa.
- A forja concentra as fornalhas, bigornas, entrega dos moldes e posto do chefe. A biblioteca tem poucas estantes de uso comum. O terreno termina nas bocas das minas.

## Conferência visual inicial

No mapa anterior, a saída da cabana mostra terra ocre e árvores secas. Na clareira há cumes, mas a cidade ainda não domina o horizonte. O antigo remate da trilha é uma porta de madeira isolada. A ilustração pede blocos de pedra, torres ameadas, arcos, patamares, guardiões, bandeiras e frisos de metal envelhecido. A nova planta reserva a silhueta alta para o castelo e uma entrada atravessável no nível da ponte.

## Como rever a base anterior

Abra `veu/project.godot` e execute `res://mundo/teste/05_exterior.tscn` com F6. Use WASD. Compare a saída da cabana, a clareira e o final da subida com a planta e envie uma captura de cada ponto caso o enquadramento no seu editor seja diferente.
