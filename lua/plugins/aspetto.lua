-- Aspetto: tema, icone, barra di stato, suggerimenti dei tasti

-- Nomi delle modalità in italiano per la barra di stato
local modalita = {
  NORMAL = "NORMALE", INSERT = "SCRITTURA", VISUAL = "SELEZIONE", ["V-LINE"] = "SEL. RIGHE",
  ["V-BLOCK"] = "SEL. BLOCCO", COMMAND = "COMANDO", REPLACE = "SOSTITUISCI", TERMINAL = "TERMINALE",
  SELECT = "SELEZIONE", ["O-PENDING"] = "IN ATTESA",
}

-- Mostra "Claude" nella barra quando la chat AI è collegata
local function stato_claude()
  local cc = package.loaded["claudecode"]
  return (cc and cc.is_claude_connected and cc.is_claude_connected()) and "● Claude" or ""
end

-- Vero se c'è almeno un file con un nome tra quelli aperti
local function file_aperti()
  for _, b in ipairs(vim.fn.getbufinfo({ buflisted = 1 })) do
    if b.name ~= "" then return true end
  end
  return false
end

return {
  {
    "catppuccin/nvim",
    name = "catppuccin",
    lazy = false,
    priority = 1000,
    opts = {
      flavour = "mocha",
      integrations = { blink_cmp = true, gitsigns = true, mason = true, snacks = { enabled = true }, which_key = true },
    },
    config = function(_, opts)
      require("catppuccin").setup(opts)
      vim.cmd.colorscheme("catppuccin")
    end,
  },

  {
    "nvim-mini/mini.icons",
    lazy = true,
    opts = {},
    init = function()
      -- Fa usare queste icone anche ai plugin che si aspettano "nvim-web-devicons"
      package.preload["nvim-web-devicons"] = function()
        require("mini.icons").mock_nvim_web_devicons()
        return package.loaded["nvim-web-devicons"]
      end
    end,
  },

  {
    "nvim-lualine/lualine.nvim",
    event = "VeryLazy",
    opts = {
      options = {
        theme = "auto",
        globalstatus = true,
        component_separators = "",
        section_separators = { left = "\u{e0b4}", right = "\u{e0b6}" },
        disabled_filetypes = { statusline = { "snacks_dashboard" }, tabline = { "snacks_dashboard" } },
      },
      sections = {
        lualine_a = { { "mode", fmt = function(m) return modalita[m] or m end } },
        lualine_b = { "branch", "diff" },
        lualine_c = {
          { "filename", path = 1, symbols = { modified = " ●", readonly = " [sola lettura]", unnamed = "[senza nome]", newfile = "[nuovo]" } },
          "diagnostics",
        },
        lualine_x = { { stato_claude, color = { fg = "#fab387" } }, "filetype" },
        lualine_y = { "progress" },
        lualine_z = { "location" },
      },
      -- In alto: le schede dei file aperti (nascoste finché non apri un file)
      tabline = {
        lualine_a = { { "buffers", cond = file_aperti, symbols = { modified = " ●", alternate_file = "" } } },
      },
    },
  },

  {
    "folke/which-key.nvim",
    event = "VeryLazy",
    opts = {
      preset = "modern",
      delay = 300,
      spec = {
        { "<leader>f", group = "File" },
        { "<leader>s", group = "Cerca" },
        { "<leader>c", group = "Codice" },
        { "<leader>g", group = "Git" },
        { "<leader>G", group = "GitHub" },
        { "<leader>a", group = "AI (Claude)" },
        { "<leader>t", group = "Terminale" },
        { "<leader>n", group = "Note (Obsidian)" },
        { "<leader>o", group = "Opzioni" },
      },
    },
  },
}
