-- Scrittura comoda: parentesi automatiche e sessioni
return {
  -- Quando scrivi ( [ { " ' chiude da solo la coppia, come VS Code
  { "nvim-mini/mini.pairs", event = "InsertEnter", opts = {} },

  -- Ricorda i file aperti in ogni progetto: "Riprendi da dove eri rimasto"
  -- (schermata iniziale: u, oppure Spazio f l)
  { "folke/persistence.nvim", event = "BufReadPre", opts = {} },
}
