-- Markdown leggibile e note di Obsidian
local vault = vim.fn.expand("~/Documenti/Obsidian Vault")

return {
  -- Titoli, tabelle, elenchi e caselle nei file .md si vedono formattati
  -- (mentre scrivi su una riga, quella riga torna testo normale)
  {
    "MeanderingProgrammer/render-markdown.nvim",
    ft = "markdown",
    dependencies = { "nvim-treesitter/nvim-treesitter", "nvim-mini/mini.icons" },
    opts = {},
  },

  -- Note del vault: cerca, apri, crea, segui i [[collegamenti]] (Spazio n)
  {
    "obsidian-nvim/obsidian.nvim",
    ft = "markdown",
    cmd = "Obsidian",
    opts = {
      legacy_commands = false,
      workspaces = { { name = "vault", path = vault } },
      -- Le note nuove vanno in Inbox, con il titolo come nome del file
      notes_subdir = "Inbox",
      new_notes_location = "notes_subdir",
      note_id_func = function(titolo)
        if titolo and titolo ~= "" then return titolo end
        return os.date("%Y-%m-%d %H.%M")
      end,
      frontmatter = { enabled = false }, -- non modifica mai le proprietà in cima alle note
      daily_notes = { enabled = false },
      ui = { enabled = false }, -- l'aspetto lo cura render-markdown
    },
  },
}
