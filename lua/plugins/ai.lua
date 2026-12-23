-- Claude Code in un pannello a destra. Usa il programma "claude" già installato
-- (e quindi il tuo abbonamento). Le scorciatoie sono in lua/config/tasti.lua (Spazio a)
return {
  {
    "coder/claudecode.nvim",
    dependencies = { "folke/snacks.nvim" },
    cmd = {
      "ClaudeCode", "ClaudeCodeFocus", "ClaudeCodeSelectModel", "ClaudeCodeAdd", "ClaudeCodeSend",
      "ClaudeCodeTreeAdd", "ClaudeCodeStatus", "ClaudeCodeDiffAccept", "ClaudeCodeDiffDeny",
    },
    opts = {
      terminal = { provider = "snacks", split_side = "right", split_width_percentage = 0.38 },
      diff_opts = { layout = "vertical", open_in_new_tab = false },
    },
  },
}
