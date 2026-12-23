-- lazy.nvim: installa, carica e aggiorna i plugin (finestra: Spazio o p)
local percorso = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(percorso) then
  local out = vim.fn.system({
    "git", "clone", "--filter=blob:none", "--branch=stable",
    "https://github.com/folke/lazy.nvim.git", percorso,
  })
  if vim.v.shell_error ~= 0 then
    error("Impossibile scaricare lazy.nvim:\n" .. out)
  end
end
vim.opt.rtp:prepend(percorso)

require("lazy").setup({
  spec = { { import = "plugins" } },
  install = { colorscheme = { "catppuccin" } },
  checker = { enabled = true, notify = false }, -- controlla gli aggiornamenti in silenzio
  change_detection = { notify = false },
  rocks = { enabled = false },
  ui = { title = " Plugin " },
  performance = {
    rtp = { disabled_plugins = { "gzip", "tarPlugin", "tohtml", "zipPlugin" } },
  },
})
