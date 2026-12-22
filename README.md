# Jogo-I.A
Jogo I.A

## Véu de Cinzas

RPG solo de fantasia sombria em português. A campanha de Astolfo inclui exploração, diálogos com testes de perícia, companheiros, fichas, inventário e combate por turnos.

[Jogar no navegador](https://veu-de-cinzas-rpg.finalburr4096.chatgpt.site)

### Executar localmente

Com Python 3 instalado, execute na raiz do projeto

    python -m http.server 8000 --bind 127.0.0.1 --directory dist

Abra [História](http://127.0.0.1:8000/) ou [Aventura](http://127.0.0.1:8000/adventure.html). O progresso fica no navegador e é separado por endereço.

### Testes de regressão

Com Node.js 22 ou superior, execute

    node story-test.mjs
    node interface-test.mjs
    node test.mjs
