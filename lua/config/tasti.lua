-- Tutte le scorciatoie.
-- Ogni voce: { tasti, azione, descrizione, gruppo = "...", modi = ... }
-- Le stesse voci compaiono nel menu comandi (Spazio Spazio) e nei suggerimenti in basso.
local s = require("config.strumenti")
local P = require("config.progetti")
local function cmd(c) return function() vim.cmd(c) end end
local function gs(f, ...)
  local args = { ... }
  return function() require("gitsigns")[f](unpack(args)) end
end
local function alterna(opzione, nome)
  return function()
    vim.wo[opzione] = not vim.wo[opzione]
    vim.notify(nome .. ": " .. (vim.wo[opzione] and "attivo" or "disattivato"))
  end
end
local function alterna_formattazione()
  vim.g.formatta_al_salvataggio = (vim.g.formatta_al_salvataggio == false)
  vim.notify("Formattazione al salvataggio: " .. (vim.g.formatta_al_salvataggio and "attiva" or "disattivata"))
end
local NX = { "n", "x" } -- funziona sia normalmente sia con del testo selezionato

local M = {}

M.voci = {
  -- Aiuto
  { "<leader><leader>", s.menu, "Menu comandi", gruppo = "Aiuto", menu = false },
  { "<leader>?", s.guida, "Guida e scorciatoie", gruppo = "Aiuto" },
  { "<leader>k", function() Snacks.picker.keymaps() end, "Cerca tra tutte le scorciatoie", gruppo = "Aiuto" },
  { "<leader>h", cmd("Tutor"), "Corso interattivo di Vim (Tutor)", gruppo = "Aiuto" },

  -- File
  { "<leader>e", function() Snacks.explorer() end, "Esplora file (pannello laterale)", gruppo = "File" },
  { "<leader>ff", function() Snacks.picker.files() end, "Trova file per nome", gruppo = "File" },
  { "<leader>fr", function() Snacks.picker.recent() end, "File aperti di recente", gruppo = "File" },
  { "<leader>fp", function() P.scegli_progetto() end, "Apri un progetto", gruppo = "File" },
  { "<leader>fN", function() P.nuovo_progetto() end, "Nuovo progetto (scegli linguaggio e nome)", gruppo = "File" },
  { "<leader>fP", function() Snacks.explorer({ cwd = P.RADICE }) end, "Cartella Progetti informatici", gruppo = "File" },
  { "<leader>fl", function() require("persistence").load() end, "Riprendi da dove eri rimasto", gruppo = "File" },
  { "<leader>fL", function() require("persistence").select() end, "Scegli una sessione salvata", gruppo = "File" },
  { "<leader>fn", function() P.nuovo_file() end, "Nuovo file (nella cartella giusta)", gruppo = "File" },
  { "<leader>fs", function() vim.api.nvim_feedkeys(vim.keycode(P.tasti_salva()), "n", false) end, "Salva", gruppo = "File" },
  { "<leader>fR", function() Snacks.rename.rename_file() end, "Rinomina il file corrente", gruppo = "File" },
  { "<leader>fx", function() Snacks.bufdelete() end, "Chiudi il file corrente", gruppo = "File" },
  { "<leader>,", function() Snacks.picker.buffers() end, "Passa a un altro file aperto", gruppo = "File" },
  { "<leader>fc", function() Snacks.picker.files({ cwd = vim.fn.stdpath("config") }) end, "Impostazioni di Neovim", gruppo = "File" },
  { "<leader>q", cmd("confirm qall"), "Esci da Neovim", gruppo = "File" },

  -- Cerca
  { "<leader>/", function() Snacks.picker.grep() end, "Cerca testo in tutto il progetto", gruppo = "Cerca" },
  { "<leader>sw", function() Snacks.picker.grep_word() end, "Cerca la parola sotto il cursore", gruppo = "Cerca", modi = NX },
  { "<leader>sb", function() Snacks.picker.lines() end, "Cerca nel file corrente", gruppo = "Cerca" },
  { "<leader>sr", function() Snacks.picker.resume() end, "Riapri l'ultima ricerca", gruppo = "Cerca" },
  { "<leader>su", function() Snacks.picker.undo() end, "Storia delle modifiche (annulla)", gruppo = "Cerca" },
  { "<leader>sh", function() Snacks.picker.help() end, "Cerca nel manuale di Neovim", gruppo = "Cerca" },

  -- Codice
  { "<leader>r", s.esegui_file, "Esegui il file (salva e compila se serve)", gruppo = "Codice" },
  { "<C-CR>", s.esegui_file, "Esegui il file", gruppo = "Codice", modi = { "n", "i" }, menu = false },
  { "<F5>", s.esegui_file, "Esegui il file", gruppo = "Codice", modi = { "n", "i" }, menu = false },
  { "gd", function() Snacks.picker.lsp_definitions() end, "Vai alla definizione", gruppo = "Codice" },
  { "<leader>cu", function() Snacks.picker.lsp_references() end, "Dove viene usato", gruppo = "Codice" },
  { "<leader>cs", function() Snacks.picker.lsp_symbols() end, "Funzioni e simboli del file", gruppo = "Codice" },
  { "<leader>cd", function() vim.diagnostic.open_float() end, "Mostra l'errore della riga", gruppo = "Codice" },
  { "<leader>cD", function() Snacks.picker.diagnostics() end, "Elenco di tutti gli errori", gruppo = "Codice" },
  { "<leader>ca", vim.lsp.buf.code_action, "Correzioni rapide", gruppo = "Codice", modi = NX },
  { "<leader>cr", vim.lsp.buf.rename, "Rinomina (in tutto il progetto)", gruppo = "Codice" },
  { "<leader>cf", function() require("conform").format({ async = true, lsp_format = "fallback" }) end, "Formatta il file", gruppo = "Codice", modi = NX },
  { "<leader>cF", alterna_formattazione, "Formattazione al salvataggio sì/no", gruppo = "Codice" },

  -- Git
  { "<leader>gg", function() Snacks.lazygit() end, "Lazygit (tutto Git in una finestra)", gruppo = "Git" },
  { "<leader>gs", function() Snacks.picker.git_status() end, "File modificati", gruppo = "Git" },
  { "<leader>gc", s.git.commit, "Commit (salva una versione)", gruppo = "Git" },
  { "<leader>gp", s.git.push, "Push (invia su GitHub)", gruppo = "Git" },
  { "<leader>gl", s.git.pull, "Pull (scarica da GitHub)", gruppo = "Git" },
  { "<leader>gb", function() Snacks.picker.git_branches() end, "Cambia branch", gruppo = "Git" },
  { "<leader>gn", s.git.nuovo_branch, "Nuovo branch", gruppo = "Git" },
  { "<leader>gd", gs("diffthis"), "Differenze del file corrente", gruppo = "Git" },
  { "<leader>gv", gs("preview_hunk"), "Anteprima della modifica qui", gruppo = "Git" },
  { "<leader>gu", gs("reset_hunk"), "Annulla la modifica qui", gruppo = "Git" },
  { "<leader>gB", gs("blame_line", { full = true }), "Chi ha scritto questa riga", gruppo = "Git" },
  { "<leader>gL", function() Snacks.picker.git_log() end, "Storia dei commit", gruppo = "Git" },
  { "<leader>gi", s.git.inizializza, "Inizializza Git in questa cartella", gruppo = "Git" },
  { "]h", gs("nav_hunk", "next"), "Modifica successiva", gruppo = "Git" },
  { "[h", gs("nav_hunk", "prev"), "Modifica precedente", gruppo = "Git" },

  -- GitHub
  { "<leader>Gr", s.github.crea_repo, "Crea repository da questa cartella", gruppo = "GitHub" },
  { "<leader>Gl", s.github.collega, "Collega la cartella a un repository", gruppo = "GitHub" },
  { "<leader>Gc", s.github.clona, "Scarica (clona) un tuo repository", gruppo = "GitHub" },
  { "<leader>Gp", s.github.crea_pr, "Crea pull request", gruppo = "GitHub" },
  { "<leader>GP", function() Snacks.picker.gh_pr() end, "Vedi le pull request", gruppo = "GitHub" },
  { "<leader>Gi", function() Snacks.picker.gh_issue() end, "Vedi le issue", gruppo = "GitHub" },
  { "<leader>Go", function() Snacks.gitbrowse() end, "Apri su GitHub nel browser", gruppo = "GitHub", modi = NX },

  -- AI (Claude Code)
  { "<leader>aa", s.ai.apri, "Apri/chiudi la chat con Claude", gruppo = "AI" },
  { "<leader>ae", s.ai.spiega, "Spiega il codice", gruppo = "AI", modi = NX },
  { "<leader>am", s.ai.migliora, "Suggerisci miglioramenti", gruppo = "AI", modi = NX },
  { "<leader>ac", s.ai.correggi, "Correggi gli errori", gruppo = "AI", modi = NX },
  { "<leader>ag", s.ai.genera, "Genera codice da una richiesta", gruppo = "AI", modi = NX },
  { "<leader>ad", s.ai.domanda, "Fai una domanda sul progetto", gruppo = "AI" },
  { "<leader>as", s.ai.aggiungi, "Aggiungi file o selezione alla chat", gruppo = "AI", modi = NX },
  { "<leader>ay", cmd("ClaudeCodeDiffAccept"), "Accetta la modifica proposta", gruppo = "AI" },
  { "<leader>an", cmd("ClaudeCodeDiffDeny"), "Rifiuta la modifica proposta", gruppo = "AI" },
  { "<leader>ar", cmd("ClaudeCode --resume"), "Riprendi una conversazione", gruppo = "AI" },
  { "<leader>aM", cmd("ClaudeCodeSelectModel"), "Scegli il modello", gruppo = "AI" },

  -- Note di Obsidian (vault ~/Documenti/Obsidian Vault)
  { "<leader>nf", cmd("Obsidian quick_switch"), "Trova una nota", gruppo = "Note" },
  { "<leader>ns", cmd("Obsidian search"), "Cerca un testo nelle note", gruppo = "Note" },
  { "<leader>nn", cmd("Obsidian new"), "Nuova nota (in Inbox)", gruppo = "Note" },
  { "<leader>nb", cmd("Obsidian backlinks"), "Note che collegano a questa", gruppo = "Note" },
  { "<leader>no", cmd("Obsidian open"), "Apri la nota nell'app Obsidian", gruppo = "Note" },

  -- Terminale
  { "<leader>tt", function() Snacks.terminal() end, "Terminale in basso", gruppo = "Terminale" },
  { "<leader>tf", function() Snacks.terminal(nil, { win = { position = "float" } }) end, "Terminale fluttuante", gruppo = "Terminale" },

  -- Opzioni
  { "<leader>ot", function() Snacks.picker.colorschemes() end, "Cambia tema", gruppo = "Opzioni" },
  { "<leader>ow", alterna("wrap", "A capo automatico"), "A capo automatico sì/no", gruppo = "Opzioni" },
  { "<leader>os", alterna("spell", "Controllo ortografico"), "Controllo ortografico sì/no", gruppo = "Opzioni" },
  { "<leader>on", alterna("relativenumber", "Numeri relativi"), "Numeri di riga relativi sì/no", gruppo = "Opzioni" },
  { "<leader>ok", function() require("config.wasd").alterna() end, "Tasti WASD (stile Minecraft) sì/no", gruppo = "Opzioni" },
  { "<leader>oz", function() Snacks.zen() end, "Modalità concentrazione", gruppo = "Opzioni" },
  { "<leader>op", cmd("Lazy"), "Plugin (aggiorna)", gruppo = "Opzioni" },
  { "<leader>om", cmd("Mason"), "Strumenti dei linguaggi (Mason)", gruppo = "Opzioni" },
  { "<leader>oh", cmd("checkhealth"), "Controllo di salute", gruppo = "Opzioni" },
}

for _, v in ipairs(M.voci) do
  vim.keymap.set(v.modi or "n", v[1], v[2], { desc = v[3], silent = true })
end

-- Scorciatoie comode (non compaiono nel menu, sono nella guida)
local map = vim.keymap.set
-- Ctrl+S salva; se il file non ha ancora un nome, lo chiede e lo mette nel progetto giusto
map({ "n", "i", "x" }, "<C-s>", P.tasti_salva, { expr = true, desc = "Salva" })
map("n", "<C-p>", function() Snacks.picker.files() end, { desc = "Trova file" })
map("n", "<Esc>", "<cmd>nohlsearch<cr>", { desc = "Togli l'evidenziazione della ricerca" })
-- Dentro il terminale Ctrl+/ lo chiude (nel codice Ctrl+/ commenta, vedi vscode.lua)
map("t", "<C-/>", function() Snacks.terminal() end, { desc = "Chiudi il terminale" })
map("t", "<C-_>", function() Snacks.terminal() end, { desc = "Chiudi il terminale" })

-- Spostarsi tra le finestre con Ctrl + h/j/k/l (sinistra, giù, su, destra)
map("n", "<C-h>", "<C-w>h", { desc = "Finestra a sinistra" })
map("n", "<C-j>", "<C-w>j", { desc = "Finestra sotto" })
map("n", "<C-k>", "<C-w>k", { desc = "Finestra sopra" })
map("n", "<C-l>", "<C-w>l", { desc = "Finestra a destra" })
map("t", "<C-h>", "<C-\\><C-n><C-w>h", { desc = "Dalla chat torna al codice" })

-- File aperti: Shift+h precedente, Shift+l successivo
map("n", "<S-h>", "<cmd>bprevious<cr>", { desc = "File precedente" })
map("n", "<S-l>", "<cmd>bnext<cr>", { desc = "File successivo" })

-- Sposta righe con Alt+j / Alt+k; i rientri mantengono la selezione
map("n", "<A-j>", "<cmd>m .+1<cr>==", { desc = "Sposta la riga giù" })
map("n", "<A-k>", "<cmd>m .-2<cr>==", { desc = "Sposta la riga su" })
map("x", "<A-j>", ":m '>+1<cr>gv=gv", { desc = "Sposta giù", silent = true })
map("x", "<A-k>", ":m '<-2<cr>gv=gv", { desc = "Sposta su", silent = true })
map("x", "<", "<gv")
map("x", ">", ">gv")

return M
