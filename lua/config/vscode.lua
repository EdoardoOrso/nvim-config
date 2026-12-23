-- Scorciatoie come in VS Code (usano Ctrl, quindi convivono con i tasti di Vim e WASD)
local map = vim.keymap.set
local function menu() require("config.strumenti").menu() end

-- Shift + frecce seleziona; scrivendo, il testo selezionato viene sostituito
vim.opt.keymodel = { "startsel", "stopsel" }
vim.opt.selectmode = { "key" }

-- Copia, taglia, incolla, annulla, ripeti, seleziona tutto
map("v", "<C-c>", '"+y', { desc = "Copia" })
map("v", "<C-x>", '"+d', { desc = "Taglia" })
map("n", "<C-v>", '"+P', { desc = "Incolla" })
map("v", "<C-v>", '"+P', { desc = "Incolla al posto della selezione" })
map("i", "<C-v>", "<C-r><C-o>+", { desc = "Incolla" })
map("n", "<C-z>", "u", { desc = "Annulla" })
map("i", "<C-z>", "<C-o>u", { desc = "Annulla" })
map("v", "<C-z>", "<Esc>u", { desc = "Annulla" })
map("n", "<C-y>", "<C-r>", { desc = "Ripeti" })
map("i", "<C-y>", "<C-o><C-r>", { desc = "Ripeti" })
map("n", "<C-a>", "ggVG", { desc = "Seleziona tutto" })
map("i", "<C-a>", "<Esc>ggVG", { desc = "Seleziona tutto" })

-- Cancella una parola intera
map("i", "<C-BS>", "<C-w>", { desc = "Cancella la parola prima" })
map("i", "<C-Del>", "<C-o>dw", { desc = "Cancella la parola dopo" })

-- Commenta con Ctrl+/ (la riga, o le righe selezionate)
for _, tasto in ipairs({ "<C-/>", "<C-_>" }) do
  map("n", tasto, "gcc", { remap = true, desc = "Commenta" })
  map("v", tasto, "gc", { remap = true, desc = "Commenta" })
  map("i", tasto, "<C-o>gcc", { remap = true, desc = "Commenta" })
end

-- Sposta righe con Alt + frecce
map("n", "<A-Down>", "<cmd>m .+1<cr>==", { desc = "Sposta la riga giù" })
map("n", "<A-Up>", "<cmd>m .-2<cr>==", { desc = "Sposta la riga su" })
map("i", "<A-Down>", "<Esc><cmd>m .+1<cr>==gi", { desc = "Sposta la riga giù" })
map("i", "<A-Up>", "<Esc><cmd>m .-2<cr>==gi", { desc = "Sposta la riga su" })
map("x", "<A-Down>", ":m '>+1<cr>gv=gv", { desc = "Sposta giù", silent = true })
map("x", "<A-Up>", ":m '<-2<cr>gv=gv", { desc = "Sposta su", silent = true })

-- Tab / Shift+Tab per i rientri
map("x", "<Tab>", ">gv", { desc = "Aumenta rientro" })
map("x", "<S-Tab>", "<gv", { desc = "Diminuisci rientro" })
map("i", "<S-Tab>", "<C-d>", { desc = "Diminuisci rientro" })

-- Pannelli e ricerche
map({ "n", "i" }, "<C-b>", function() Snacks.explorer() end, { desc = "Esplora file" })
map({ "n", "i" }, "<C-f>", function() Snacks.picker.lines() end, { desc = "Cerca nel file" })
map("i", "<C-p>", function() Snacks.picker.files() end, { desc = "Trova file" })
map({ "n", "i" }, "<F1>", menu, { desc = "Menu comandi" })
map({ "n", "i", "t" }, "<C-`>", function() Snacks.terminal() end, { desc = "Terminale" })
