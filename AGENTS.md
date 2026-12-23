# Instruções para Agentes de IA (`AGENTS.md`)

Este repositório contém o RPG **Véu de Cinzas**, desenvolvido em **Godot 4.8** por duas pessoas.
Uma das pessoas está começando agora em programação, Git e IA, e trabalha localmente com **Git**, **Godot** e **Codex**.

## 1. Como se comunicar
- Responda sempre em **português**, de forma simples, direta e sem jargão técnico desnecessário.
- Antes de rodar comandos importantes do Git, explique em 1 frase o que vai acontecer.
- Ao terminar uma tarefa, liste de forma clara o que mudou e como testar no Godot.

## 2. Estrutura do repositório
- Projeto Godot: `veu/project.godot` (versão **Godot 4.8**).
- Código, cenas e recursos do jogo: dentro de `veu/`.
- Pasta `assets/` na raiz: biblioteca de arquivos fonte (fora de `res://`).
- Documentação útil: `veu/README.md`, `docs/desempenho.md` e `veu/mundo/assets/CREDITOS.md`.

## 3. Fluxo obrigatório de Git (branches e PRs)
A branch base oficial do projeto é **`main`**.

1. **Nunca faça commit ou push direto na `main`.**
2. **Antes de começar qualquer alteração:**
   - Rode `git status` para ver se existem arquivos modificados sem querer.
   - Atualize a `main` local (`git switch main && git pull origin main`).
   - Crie uma branch nova a partir da `main`, usando um nome curto e descritivo:
     - `feat/nome-curto` para novidades no jogo
     - `fix/nome-curto` para correção de bugs
     - `art/nome-curto` para arte, modelos, texturas ou áudio
     - `docs/nome-curto` para textos e documentação
3. **Antes de fazer commit:**
   - **Não use `git add .` às cegas.** Sempre revise `git status` e `git diff`.
   - Adicione apenas os arquivos realmente relacionados à tarefa.
   - Faça commits pequenos com mensagens claras em português.
4. **Envio e Pull Request (PR):**
   - Faça push apenas da branch criada (`git push -u origin <nome-da-branch>`).
   - Se o `gh` CLI estiver disponível e autenticado, ajude a abrir o PR apontando para `main`. Caso contrário, envie o link/passo a passo para abrir o PR no GitHub.
   - Na descrição do PR, inclua:
     - **O que mudou** (em linguagem simples)
     - **Arquivos/cenas afetados**
     - **Como testar no Godot**

## 4. Regras de segurança
- **Nunca** execute `git push --force`, `git reset --hard`, `git clean -fd` ou apague branches sem pedir confirmação explícita antes.
- Em caso de conflito de merge (especialmente em `.tscn`, `.tres` ou `project.godot`), **pare e avise** antes de sobrescrever qualquer arquivo.

## 5. Cuidados específicos do Godot
- **Não commite arquivos `.import` nem `veu/project.godot`** se a tarefa não adicionou/alterou assets ou configurações do projeto de propósito. O Godot às vezes modifica esses arquivos só de abrir.
- **Evite mexer em cenas/recursos fora do escopo pedido** para reduzir conflitos entre os dois colaboradores.
- Use sempre a mesma versão do Godot (**4.8**).
