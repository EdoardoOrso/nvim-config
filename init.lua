-- Configurazione di Neovim di Edoardo
-- Guida delle scorciatoie: GUIDA.md (dentro l'editor: Spazio ?)
--
--   lua/config/opzioni.lua   impostazioni dell'editor
--   lua/config/lazy.lua      gestore dei plugin
--   lua/config/strumenti.lua funzioni per Git, GitHub, AI e menu comandi
--   lua/config/progetti.lua  progetti e file nuovi organizzati per linguaggio
--                            (in ~/Progetti informatici/<Linguaggio>/<progetto>)
--   lua/config/tasti.lua     tutte le scorciatoie (anche quelle del menu)
--   lua/config/autocmd.lua   azioni automatiche
--   lua/plugins/*.lua        i plugin, divisi per argomento

-- Il tasto "leader" è la barra spaziatrice: quasi tutti i comandi partono da lì
vim.g.mapleader = " "
vim.g.maplocalleader = " "

require("config.opzioni")
require("config.lazy")
require("config.autocmd")
require("config.progetti")
require("config.tasti")
require("config.wasd").avvio() -- movimento con w a s d (stile Minecraft)
require("config.vscode") -- scorciatoie come in VS Code (Ctrl+C, Ctrl+V, Ctrl+Z...)
