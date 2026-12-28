-- snacks.nvim: un solo plugin per menu di ricerca, esplora file, terminale,
-- lazygit, schermata iniziale, notifiche e altro
return {
  {
    "folke/snacks.nvim",
    lazy = false,
    priority = 1000,
    opts = {
      bigfile = { enabled = true }, -- apre veloce anche i file enormi
      quickfile = { enabled = true },
      explorer = { enabled = true, replace_netrw = true },
      picker = {
        enabled = true,
        ui_select = true, -- i menu di scelta usano questa finestra
        sources = {
          -- elenco dei progetti di Snacks (quello di Spazio f p è in lua/config/progetti.lua)
          projects = {
            dev = vim.list_extend({ "~/Progetti", "~/Documenti" }, vim.tbl_map(function(n)
              return "~/Progetti informatici/" .. n
            end, { "Python", "C", "C++", "Java", "JavaScript", "TypeScript", "Rust", "Go", "Lua", "Web" })),
          },
        },
      },
      input = { enabled = true },
      notifier = { enabled = true, timeout = 4000 },
      indent = { enabled = true }, -- linee guida dei rientri
      scope = { enabled = true },
      words = { enabled = true }, -- evidenzia le altre occorrenze della parola
      lazygit = { enabled = true },
      terminal = { enabled = true },
      zen = { enabled = true },
      gitbrowse = { enabled = true },
      dashboard = {
        enabled = true,
        preset = {
          keys = {
            { icon = "\u{f0e2} ", key = "u", desc = "Riprendi da dove eri rimasto", action = function() require("persistence").load() end },
            { icon = "\u{f016} ", key = "f", desc = "Trova file", action = function() Snacks.picker.files() end },
            { icon = "\u{f067} ", key = "n", desc = "Nuovo file", action = function() require("config.progetti").nuovo_file() end },
            { icon = "\u{f07b} ", key = "N", desc = "Nuovo progetto", action = function() require("config.progetti").nuovo_progetto() end },
            { icon = "\u{f07c} ", key = "p", desc = "Apri un progetto", action = function() require("config.progetti").scegli_progetto() end },
            { icon = "\u{f017} ", key = "r", desc = "File recenti", action = function() Snacks.picker.recent() end },
            { icon = "\u{f002} ", key = "c", desc = "Cerca testo nel progetto", action = function() Snacks.picker.grep() end },
            { icon = "\u{f1d3} ", key = "g", desc = "Git (Lazygit)", action = function() Snacks.lazygit() end },
            { icon = "󰚩 ", key = "a", desc = "Chiedi a Claude", action = ":ClaudeCode" },
            { icon = "󰋖 ", key = "h", desc = "Guida e scorciatoie", action = function() require("config.strumenti").guida() end },
            { icon = "\u{f013} ", key = "s", desc = "Impostazioni", action = function() Snacks.picker.files({ cwd = vim.fn.stdpath("config") }) end },
            { icon = "󰒲 ", key = "l", desc = "Plugin", action = ":Lazy" },
            { icon = "\u{f08b} ", key = "q", desc = "Esci", action = ":qa" },
          },
        },
        sections = {
          { section = "header" },
          { section = "keys", gap = 1, padding = 1 },
          { icon = "\u{f017} ", title = "File recenti", section = "recent_files", indent = 2, padding = 1, limit = 5 },
          { section = "startup" },
        },
      },
    },
  },
}
