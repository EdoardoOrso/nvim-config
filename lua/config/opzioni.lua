-- Impostazioni dell'editor
local o = vim.opt

-- Aspetto
o.number = true -- numeri di riga
o.cursorline = true -- evidenzia la riga del cursore
o.signcolumn = "yes" -- colonna fissa per errori e segni di Git
o.termguicolors = true
o.showmode = false -- la modalità la mostra già la barra di stato
o.laststatus = 3 -- una sola barra di stato in basso
o.winborder = "rounded" -- bordi arrotondati per le finestre fluttuanti
o.fillchars = { eob = " " }
o.list = true
o.listchars = { tab = "→ ", trail = "·", nbsp = "␣" }
o.pumheight = 12
o.wrap = false
o.linebreak = true -- se attivi "a capo", non spezza le parole
o.scrolloff = 8 -- lascia sempre qualche riga sopra e sotto il cursore
o.sidescrolloff = 8

-- Comportamento
o.mouse = "a" -- il mouse funziona ovunque
o.clipboard = "unnamedplus" -- copia e incolla condivisi con le altre app
o.undofile = true -- "annulla" funziona anche dopo aver riaperto il file
o.confirm = true -- chiede se salvare invece di dare errore
o.ignorecase = true -- la ricerca ignora maiuscole...
o.smartcase = true -- ...a meno che tu non ne scriva una
o.inccommand = "split" -- anteprima dal vivo di "cerca e sostituisci"
o.splitright = true
o.splitbelow = true
o.virtualedit = "block"
o.updatetime = 250
o.timeoutlen = 400 -- dopo quanto compaiono i suggerimenti dei tasti
o.spelllang = { "it", "en" }

-- Rientri: 4 spazi (i file con .editorconfig usano le loro regole)
o.expandtab = true
o.shiftwidth = 4
o.tabstop = 4
o.smartindent = true

-- Pieghe del codice (za apre/chiude): all'apertura è tutto aperto
o.foldlevel = 99
o.foldlevelstart = 99

-- Come vengono mostrati errori e avvisi
local S = vim.diagnostic.severity
vim.diagnostic.config({
  severity_sort = true,
  virtual_text = { spacing = 2, prefix = "●" },
  float = { source = true },
  signs = { text = { [S.ERROR] = "E", [S.WARN] = "A", [S.INFO] = "i", [S.HINT] = "?" } },
})
