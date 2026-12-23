# Véu de Cinzas

**Versão jogável atual.** F5 inicia `res://jogo/campo.tscn`, que herda a cena 06. Pressione E junto ao anão, F3 para os testes e I para a mochila. Consulte o [roteiro de gameplay](../docs/gameplay.md). A cena 06 isolada continua disponível para regressão do mapa sem combate.

No Godot 4.8, importe este `project.godot` e pressione **F5** para jogar com Astolfo na estrada da cidade. Use **WASD**, **Shift** para correr, **botão direito segurado** para girar a câmera, **roda** para zoom e **F** para restaurar a vista guiada. Veja o [guia da cidade](mundo/cidade/LEIA-ME.md) e o [relatório de assets](../docs/relatorio_assets.md).

## Perfil leve

Na cena `mundo/teste/06_cidade.tscn`, selecione a raiz Percorrer, marque Perfil Leve e execute com F6. Desmarque para restaurar a qualidade padrão na próxima partida. Para testar sem salvar a cena, execute no diretório deste arquivo com Godot no PATH.

```sh
godot --path . -- --leve
```

O modo leve desliga as sombras do sol e o MSAA 2×. [Medições e testes](../docs/desempenho.md).

A cena 05 é usada pelo teste de regressão do exterior. Os protótipos anteriores foram arquivados. A campanha em `dados/historia.json` permanece disponível para a equipe de conteúdo.
