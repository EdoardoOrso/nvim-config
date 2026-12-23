-- Azioni automatiche
local gruppo = vim.api.nvim_create_augroup("edoardo", { clear = true })
local au = function(evento, opts)
  opts.group = gruppo
  vim.api.nvim_create_autocmd(evento, opts)
end

-- Evidenzia per un attimo il testo copiato
au("TextYankPost", { callback = function() vim.hl.on_yank() end })

-- Riapre i file nel punto in cui li avevi lasciati
au("BufReadPost", {
  callback = function(ev)
    local segno = vim.api.nvim_buf_get_mark(ev.buf, '"')
    if segno[1] > 0 and segno[1] <= vim.api.nvim_buf_line_count(ev.buf) then
      pcall(vim.api.nvim_win_set_cursor, 0, segno)
    end
  end,
})

-- Ricarica i file cambiati da fuori (per esempio da Claude o da un git pull)
au({ "FocusGained", "TermClose", "TermLeave" }, { command = "silent! checktime" })

-- Testi e note: a capo automatico e controllo ortografico
au("FileType", {
  pattern = { "markdown", "text", "gitcommit" },
  callback = function(ev)
    vim.opt_local.wrap = true
    vim.opt_local.spell = not vim.api.nvim_buf_get_name(ev.buf):match("nvim/GUIDA%.md$")
  end,
})

-- Le finestre di aiuto si chiudono con q
au("FileType", {
  pattern = { "help", "qf", "checkhealth", "man", "lspinfo" },
  callback = function(ev)
    vim.bo[ev.buf].buflisted = false
    vim.keymap.set("n", "q", "<cmd>close<cr>", { buffer = ev.buf, desc = "Chiudi" })
  end,
})

-- I terminali (anche la chat di Claude) non compaiono tra le schede dei file
au("TermOpen", { callback = function(ev) vim.bo[ev.buf].buflisted = false end })

-- Ridistribuisce le finestre quando ridimensioni il terminale
au("VimResized", { command = "tabdo wincmd =" })

-- Comandi in italiano
vim.api.nvim_create_user_command("Aiuto", function() require("config.strumenti").guida() end, { desc = "Guida" })
vim.api.nvim_create_user_command("Menu", function() require("config.strumenti").menu() end, { desc = "Menu comandi" })
