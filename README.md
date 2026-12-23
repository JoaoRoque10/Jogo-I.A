# Véu de Cinzas

A branch principal (`main`) usa [veu/project.godot](veu/project.godot) no **Godot 4.8**. Importe esse arquivo e pressione **F5** para rodar. A pasta `assets` na raiz é uma biblioteca de fontes fora de `res://`.

[Controles e testes](veu/README.md) · [Diagnóstico gráfico e divisão de trabalho](docs/desempenho.md) · [Créditos](veu/mundo/assets/CREDITOS.md)

---

## Como trabalhar no projeto com o Codex (guia rápido)

Você só precisa ter **Git**, **Godot 4.8** e **Codex** instalados no computador.  
As regras de versionamento já estão em [AGENTS.md](AGENTS.md), que o Codex lê automaticamente.

**Regra de ouro:** toda alteração nova deve começar a partir da branch `main`, ir para uma **branch separada** e virar um **Pull Request (PR)** para revisão antes de entrar na `main`.

### Frases prontas para copiar e colar no Codex

**1. Começar uma tarefa nova:**
```text
Antes de editar qualquer coisa, verifique o git status, atualize a branch main e crie uma branch nova a partir dela para: [descreva aqui o que você quer fazer]. Depois faça a mudança, me explique o que foi alterado em linguagem simples e como testar no Godot.
```

**2. Sincronizar seu projeto com as novidades (antes de testar ou começar algo):**
```text
Quero atualizar meu projeto local com as últimas mudanças da branch main. Confira se há arquivos modificados localmente antes e me explique qualquer coisa antes de descartar ou alterar arquivos.
```

**3. Revisar e enviar suas mudanças (abrir PR):**
```text
Revise o git status e o git diff das minhas mudanças (evite incluir arquivos .import ou project.godot se não forem necessários). Faça commit com uma mensagem clara em português, envie esta branch para o GitHub e me ajude a abrir um Pull Request para a main com o resumo do que mudou e como testar.
```

**4. Se o Godot alterou arquivos sozinho e você quer conferir:**
```text
Mostre quais arquivos estão modificados agora e me explique de forma simples se eles foram alterados pela minha tarefa ou apenas reimportados pelo Godot.
```

### Dicas para evitar dor de cabeça
- **Combine qual cena/pasta cada um vai mexer:** editar o mesmo arquivo `.tscn`, `.tres` ou `project.godot` ao mesmo tempo gera conflitos difíceis de juntar.
- **Use a mesma versão do Godot (4.8):** abrir o projeto em outra versão altera vários arquivos automaticamente.
- **Nunca mande direto na `main`:** deixe sempre passar pelo Pull Request.
