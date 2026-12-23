-- Movimento stile Minecraft: w su, a sinistra, s giù, d destra
-- (in modalità normale, in selezione e dopo un comando come x o y).
--
-- Le funzioni che Vim dava a questi tasti si spostano:
--   cancella/taglia     x  (xx = riga intera, x + direzione, x sulla selezione)
--   parola avanti/dietro e / b
--   scrivere            i (prima del cursore) o A (a fine riga)
-- Le maiuscole W A S D restano quelle di Vim. Si spegne/accende con Spazio o k.
local M = {}

local MODI = { "n", "x", "o" }
local MOVIMENTI = {
  { "w", "k", "Su" },
  { "a", "h", "Sinistra" },
  { "s", "j", "Giù" },
  { "d", "l", "Destra" },
}
-- Se esiste questo file, i tasti WASD sono spenti (così la scelta resta dopo il riavvio)
local SPENTO = vim.fn.stdpath("state") .. "/wasd-spento"

local function accendi()
  for _, m in ipairs(MOVIMENTI) do
    vim.keymap.set(MODI, m[1], m[2], { desc = m[3] })
  end
  vim.keymap.set("n", "x", "d", { desc = "Cancella (+ direzione)" })
  vim.keymap.set("n", "xx", "dd", { desc = "Cancella la riga" })
end

local function spegni()
  for _, m in ipairs(MOVIMENTI) do
    pcall(vim.keymap.del, MODI, m[1])
  end
  pcall(vim.keymap.del, "n", "x")
  pcall(vim.keymap.del, "n", "xx")
end

function M.avvio()
  if not vim.uv.fs_stat(SPENTO) then accendi() end
end

function M.alterna()
  if vim.uv.fs_stat(SPENTO) then
    os.remove(SPENTO)
    accendi()
    vim.notify("Tasti WASD accesi: w a s d muovono, x cancella (xx = riga).")
  else
    vim.fn.writefile({}, SPENTO)
    spegni()
    vim.notify("Tasti WASD spenti: tornano i tasti normali di Vim (h j k l, d cancella).")
  end
end

return M
