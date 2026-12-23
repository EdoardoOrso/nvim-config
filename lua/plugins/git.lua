-- gitsigns: segni a lato delle righe aggiunte (verde), modificate (giallo), cancellate (rosso)
-- Lazygit e i comandi GitHub sono in lua/config/strumenti.lua
return {
  {
    "lewis6991/gitsigns.nvim",
    event = { "BufReadPre", "BufNewFile" },
    opts = {},
  },
}
