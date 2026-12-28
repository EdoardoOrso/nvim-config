# nvim-config

La mia configurazione di Neovim: un editor moderno nel terminale, con menu e comandi in italiano.

## Cosa contiene

- **Menu comandi** con ricerca (`Spazio Spazio` o `F1`) e suggerimenti dei tasti in italiano
- **Movimento WASD** stile Minecraft (si spegne con `Spazio o k`)
- **Scorciatoie come VS Code**: `Ctrl+C/X/V/Z/Y/A`, `Shift + frecce`, `Ctrl+/`, `Ctrl+P`, `Ctrl+B`
- **Programmazione**: errori in tempo reale, completamento automatico, formattazione al salvataggio
  (C/C++, Python, Java, Go, Rust, JavaScript/TypeScript, HTML/CSS, Bash, Markdown, Lua)
- **Progetti organizzati per linguaggio** in `~/Progetti informatici/<Linguaggio>/<progetto>/`:
  nuovo progetto (`Spazio f N`), nuovo file nella cartella giusta (`Spazio f n`), apri un progetto (`Spazio f p`);
  i file compilati vanno in `build/`
- **Git e GitHub**: Lazygit, commit, push, pull, branch, creare repository e pull request
- **Claude Code** in un pannello laterale: spiega, migliora, correggi, genera codice
- **Note di Obsidian**, Markdown formattato, sessioni, esplora file, terminale integrato

La guida completa delle scorciatoie è in [GUIDA.md](GUIDA.md) (dentro Neovim: `Spazio ?`).

## Struttura

| File | Contenuto |
|---|---|
| `init.lua` | punto di partenza |
| `lua/config/opzioni.lua` | impostazioni dell'editor |
| `lua/config/tasti.lua` | tutte le scorciatoie (anche quelle del menu) |
| `lua/config/strumenti.lua` | funzioni per Git, GitHub, Claude, esecuzione, menu e guida |
| `lua/config/progetti.lua` | progetti e file nuovi organizzati per linguaggio |
| `lua/config/wasd.lua` | movimento WASD |
| `lua/config/vscode.lua` | scorciatoie stile VS Code |
| `lua/plugins/` | i plugin, divisi per argomento |
| `lazy-lock.json` | versioni esatte dei plugin |

## Installazione su un altro computer

Servono: Neovim 0.12 o più recente, `git`, `ripgrep`, `fd`, `lazygit`, `tree-sitter`, un compilatore C,
Node.js, un font Nerd Font nel terminale. Per GitHub serve `gh` con accesso fatto, per l'AI il programma `claude`.

```bash
git clone https://github.com/EdoardoOrso/nvim-config ~/.config/nvim
nvim
```

Al primo avvio i plugin si installano da soli; gli strumenti dei linguaggi si scaricano con Mason (`Spazio o m`).
Per Java serve `jdtls` nel PATH (scaricabile da https://download.eclipse.org/jdtls/snapshots/): viene attivato solo se c'è.
