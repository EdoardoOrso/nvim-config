-- Programmazione: colori del codice, errori in tempo reale, completamento, formattazione

-- Linguaggi per i colori del codice (treesitter)
local linguaggi = {
  "c", "cpp", "python", "javascript", "typescript", "tsx", "html", "css", "scss", "json",
  "bash", "markdown", "markdown_inline", "lua", "vim", "vimdoc", "query", "regex",
  "yaml", "toml", "gitcommit", "git_rebase", "diff", "make", "cmake",
  "java", "go", "gomod", "rust",
}

-- Server che controllano gli errori (nomi di nvim-lspconfig)
local server = {
  "clangd", -- C / C++
  "basedpyright", -- Python
  "ts_ls", -- JavaScript / TypeScript
  "html", "cssls", "jsonls",
  "bashls", -- script della shell
  "marksman", -- Markdown
  "lua_ls", -- Lua (la configurazione di Neovim)
  "gopls", -- Go
  "rust_analyzer", -- Rust
}

-- Programmi che formattano il codice (installati da Mason)
local formattatori = { "clang-format", "ruff", "prettier", "shfmt", "stylua" }

return {
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    lazy = false,
    build = ":TSUpdate",
    config = function()
      require("nvim-treesitter").install(linguaggi)
      vim.api.nvim_create_autocmd("FileType", {
        callback = function(ev)
          if pcall(vim.treesitter.start, ev.buf) then
            vim.wo[0][0].foldmethod = "expr"
            vim.wo[0][0].foldexpr = "v:lua.vim.treesitter.foldexpr()"
          end
        end,
      })
    end,
  },

  -- Mason scarica i server e i formattatori nella tua home (finestra: Spazio o m)
  { "mason-org/mason.nvim", lazy = false, build = ":MasonUpdate", opts = {} },

  {
    "mason-org/mason-lspconfig.nvim",
    event = { "BufReadPre", "BufNewFile" },
    dependencies = { "mason-org/mason.nvim", "neovim/nvim-lspconfig", "saghen/blink.cmp" },
    config = function()
      vim.lsp.config("*", { capabilities = require("blink.cmp").get_lsp_capabilities() })
      -- Python: controlli normali (il livello predefinito segnala troppe cose per chi impara)
      vim.lsp.config("basedpyright", {
        settings = { basedpyright = { analysis = { typeCheckingMode = "standard" } } },
      })
      vim.lsp.config("lua_ls", {
        settings = { Lua = { diagnostics = { globals = { "vim", "Snacks" } }, workspace = { checkThirdParty = false } } },
      })
      require("mason-lspconfig").setup({ ensure_installed = server, automatic_enable = true })
      -- Java (jdtls) è installato a parte in ~/.local/opt/jdtls, perché Mason non riesce a scaricarlo
      if vim.fn.executable("jdtls") == 1 then vim.lsp.enable("jdtls") end

      local registro = require("mason-registry")
      registro.refresh(function()
        for _, nome in ipairs(formattatori) do
          local ok, pacchetto = pcall(registro.get_package, nome)
          if ok and not pacchetto:is_installed() then
            pacchetto:install()
          end
        end
      end)
    end,
  },

  {
    "saghen/blink.cmp",
    version = "1.*",
    event = { "InsertEnter", "CmdlineEnter" },
    opts = {
      -- Come VS Code: il primo suggerimento è già scelto, Tab o Invio lo accettano,
      -- le frecce cambiano scelta, Esc chiude, Ctrl+Spazio mostra i suggerimenti
      keymap = {
        preset = "enter",
        ["<Tab>"] = { "accept", "snippet_forward", "fallback" },
        ["<S-Tab>"] = { "snippet_backward", "fallback" },
        ["<Esc>"] = { "hide", "fallback" },
      },
      appearance = { nerd_font_variant = "mono" },
      completion = {
        list = { selection = { preselect = true, auto_insert = false } },
        documentation = { auto_show = true, auto_show_delay_ms = 300 },
        ghost_text = { enabled = true }, -- anteprima in grigio del suggerimento scelto
      },
      signature = { enabled = true }, -- mostra i parametri delle funzioni mentre scrivi
      sources = { default = { "lsp", "path", "snippets", "buffer" } },
      fuzzy = { implementation = "prefer_rust_with_warning" },
    },
  },

  {
    "stevearc/conform.nvim",
    event = "BufWritePre",
    cmd = "ConformInfo",
    opts = {
      formatters_by_ft = {
        c = { "clang-format" },
        cpp = { "clang-format" },
        python = { "ruff_organize_imports", "ruff_format" },
        javascript = { "prettier" }, typescript = { "prettier" },
        javascriptreact = { "prettier" }, typescriptreact = { "prettier" },
        html = { "prettier" }, css = { "prettier" }, scss = { "prettier" },
        json = { "prettier" }, jsonc = { "prettier" }, yaml = { "prettier" },
        markdown = { "prettier" },
        sh = { "shfmt" }, bash = { "shfmt" },
        lua = { "stylua" },
        go = { "gofmt" }, -- arriva insieme a Go
        rust = { "rustfmt" }, -- arriva insieme a Rust
        -- Java: lo formatta il suo controllore di errori (jdtls)
      },
      -- Formatta al salvataggio, tranne le note Markdown (quelle solo con Spazio c f)
      format_on_save = function(buf)
        if vim.g.formatta_al_salvataggio == false or vim.bo[buf].filetype == "markdown" then
          return
        end
        return { timeout_ms = 2000, lsp_format = "fallback" }
      end,
    },
  },
}
