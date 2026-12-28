-- Progetti organizzati per linguaggio in ~/Progetti informatici/<Linguaggio>/<progetto>/
--   nuovo_progetto()  scegli il linguaggio, scrivi il nome, crea (o riapre) e ci entra
--   scegli_progetto() elenco di tutti i progetti (anche quelli vecchi in ~/Progetti)
--   nuovo_file()      crea il file nella cartella giusta del progetto in cui sei
--   tasti_salva()     Ctrl+S: se il file non ha ancora un nome, lo chiede e lo mette al posto giusto
-- Non sposta, non rinomina e non cancella mai niente: crea solo cartelle e file nuovi.
local M = {}

local INFO, AVVISO = vim.log.levels.INFO, vim.log.levels.WARN
local function avviso(testo, livello) vim.notify(testo, livello or INFO, { title = "Progetti" }) end

local CASA = vim.fs.normalize(vim.fn.expand("~"))
M.RADICE = CASA .. "/Progetti informatici"
M.VECCHI = CASA .. "/Progetti" -- progetti di prima: restano dove sono

local function breve(percorso) return (percorso:gsub("^" .. vim.pesc(CASA), "~")) end

-- Linguaggi: nome della cartella, estensioni riconosciute, file principale e modello.
-- modello(P, C): P è il nome del progetto, C il nome del file senza estensione.
M.LINGUAGGI = {
  {
    nome = "Python", ext = { "py" }, principale = "main.py", ignora = { "__pycache__/", ".venv/" },
    modello = function(P)
      return { "def main():", ('    print("Ciao da %s!")'):format(P), "", "", 'if __name__ == "__main__":', "    main()" }
    end,
  },
  {
    nome = "C", ext = { "c", "h" }, principale = "main.c",
    modello = function(P)
      return { "#include <stdio.h>", "", "int main(void) {", ('    printf("Ciao da %s!\\n");'):format(P), "    return 0;", "}" }
    end,
  },
  {
    nome = "C++", ext = { "cpp", "cc", "cxx", "hpp", "hh", "hxx" }, principale = "main.cpp",
    modello = function(P)
      return { "#include <iostream>", "", "int main() {", ('    std::cout << "Ciao da %s!" << std::endl;'):format(P), "    return 0;", "}" }
    end,
  },
  {
    nome = "Java", ext = { "java" }, principale = "Main.java",
    modello = function(P, C)
      return {
        "public class " .. C .. " {", "    public static void main(String[] args) {",
        ('        System.out.println("Ciao da %s!");'):format(P), "    }", "}",
      }
    end,
    -- in Java ogni file contiene una classe con lo stesso nome del file
    vuoto = function(C) return { "public class " .. C .. " {", "    ", "}" } end,
  },
  {
    nome = "JavaScript", ext = { "js", "mjs", "cjs" }, principale = "main.js",
    modello = function(P) return { ('console.log("Ciao da %s!");'):format(P) } end,
  },
  {
    nome = "TypeScript", ext = { "ts", "mts", "cts" }, principale = "main.ts",
    modello = function(P) return { ('const saluto: string = "Ciao da %s!";'):format(P), "console.log(saluto);" } end,
  },
  {
    -- struttura standard di Rust (Cargo): Cargo.toml e src/main.rs
    nome = "Rust", ext = { "rs" }, principale = "src/main.rs", ignora = { "target/" },
    modello = function(P) return { "fn main() {", ('    println!("Ciao da %s!");'):format(P), "}" } end,
    extra = function(P)
      local nome = P:lower():gsub("[^%w_%-]", "_"):gsub("^(%d)", "_%1")
      return {
        ["Cargo.toml"] = { "[package]", ('name = "%s"'):format(nome), 'version = "0.1.0"', 'edition = "2021"', "", "[dependencies]" },
        -- i file compilati (anche quelli del controllo errori) vanno in build/ invece che in target/
        [".cargo/config.toml"] = { "[build]", 'target-dir = "build"' },
      }
    end,
  },
  {
    nome = "Go", ext = { "go" }, principale = "main.go",
    modello = function(P)
      return { "package main", "", 'import "fmt"', "", "func main() {", ('\tfmt.Println("Ciao da %s!")'):format(P), "}" }
    end,
    -- go.mod serve a Go per compilare insieme tutti i file del progetto
    extra = function(P)
      local versione = vim.fn.executable("go") == 1 and vim.fn.system({ "go", "env", "GOVERSION" }):match("go(%d+%.%d+)") or nil
      return { ["go.mod"] = { "module " .. (P:gsub("[^%w%-%._~]", "-")), "", "go " .. (versione or "1.22") } }
    end,
  },
  {
    nome = "Lua", ext = { "lua" }, principale = "main.lua",
    modello = function(P) return { ('print("Ciao da %s!")'):format(P) } end,
  },
  {
    nome = "Web", ext = { "html", "htm", "css", "scss" }, principale = "index.html",
    modello = function(P)
      return {
        "<!doctype html>", '<html lang="it">', "<head>", '  <meta charset="utf-8">',
        '  <meta name="viewport" content="width=device-width, initial-scale=1">', "  <title>" .. P .. "</title>",
        '  <link rel="stylesheet" href="style.css">', "</head>", "<body>", "  <h1>Ciao da " .. P .. "!</h1>",
        '  <script src="script.js"></script>', "</body>", "</html>",
      }
    end,
    extra = function(P)
      return {
        ["style.css"] = { "body {", "  font-family: system-ui, sans-serif;", "  margin: 2rem;", "}" },
        ["script.js"] = { ('console.log("Ciao da %s!");'):format(P) },
      }
    end,
  },
}

-- Linguaggi che stanno bene insieme nello stesso progetto (in questi casi non chiede niente)
local COMPATIBILI = {
  ["C++"] = { C = true },
  Web = { JavaScript = true, TypeScript = true },
  JavaScript = { TypeScript = true, Web = true },
  TypeScript = { JavaScript = true, Web = true },
}

local PER_NOME, PER_EXT = {}, {}
for _, L in ipairs(M.LINGUAGGI) do
  PER_NOME[L.nome] = L
  for _, e in ipairs(L.ext) do PER_EXT[e] = PER_EXT[e] or L end
end

function M.linguaggio_da_file(nome)
  local ext = nome:match("%.([^./]+)$")
  return ext and PER_EXT[ext:lower()] or nil
end

---------------------------------------------------------------------------
-- In che progetto sono?
---------------------------------------------------------------------------
local function dentro(percorso, cartella)
  return percorso == cartella or percorso:sub(1, #cartella + 1) == cartella .. "/"
end

local function assoluto(p)
  return (vim.fs.normalize(vim.fn.fnamemodify(p, ":p")):gsub("/$", ""))
end

-- Restituisce { nome, cartella, linguaggio } oppure nil se il percorso non è in un progetto.
-- Conta come progetto: ~/Progetti informatici/<Linguaggio>/<nome>, ~/Progetti/<nome>
-- e qualsiasi cartella con Git (tranne la home).
function M.progetto_di(percorso)
  if not percorso or percorso == "" then return nil end
  local p = assoluto(percorso)
  if dentro(p, M.RADICE) then
    local lingua, nome = p:sub(#M.RADICE + 2):match("^([^/]+)/([^/]+)")
    if nome and vim.fn.isdirectory(M.RADICE .. "/" .. lingua .. "/" .. nome) == 1 then
      return { nome = nome, linguaggio = lingua, cartella = M.RADICE .. "/" .. lingua .. "/" .. nome }
    end
    return nil
  end
  if dentro(p, M.VECCHI) then
    local nome = p:sub(#M.VECCHI + 2):match("^([^/]+)")
    if nome and vim.fn.isdirectory(M.VECCHI .. "/" .. nome) == 1 then
      return { nome = nome, cartella = M.VECCHI .. "/" .. nome }
    end
  end
  local cerca = vim.fn.isdirectory(p) == 1 and p or vim.fs.dirname(p)
  local radice = vim.fs.root(cerca, ".git")
  if radice and radice ~= CASA and radice ~= "/" then
    return { nome = vim.fs.basename(radice), cartella = radice }
  end
  return nil
end

local function file_corrente()
  if vim.bo.buftype ~= "" then return nil end
  local f = vim.api.nvim_buf_get_name(0)
  return f ~= "" and f or nil
end

-- Il progetto del file aperto, altrimenti quello della cartella in cui sei
function M.progetto_corrente()
  return M.progetto_di(file_corrente()) or M.progetto_di(vim.fn.getcwd())
end

---------------------------------------------------------------------------
-- Elenco dei progetti
---------------------------------------------------------------------------
local function sottocartelle(dir)
  if vim.fn.isdirectory(dir) == 0 then return {} end
  local ok, nomi = pcall(vim.fn.readdir, dir)
  if not ok then return {} end
  local out = {}
  for _, n in ipairs(nomi) do
    if n:sub(1, 1) ~= "." and vim.fn.isdirectory(dir .. "/" .. n) == 1 then out[#out + 1] = n end
  end
  return out
end

-- Data dell'ultima modifica: la più recente tra la cartella e i file al suo interno
local function ultima_modifica(dir)
  local piu_recente = 0
  local function guarda(p)
    local st = vim.uv.fs_stat(p)
    if st and st.mtime.sec > piu_recente then piu_recente = st.mtime.sec end
  end
  guarda(dir)
  local ok, nomi = pcall(vim.fn.readdir, dir)
  if ok then
    for _, n in ipairs(nomi) do
      if n ~= "build" and n ~= ".git" then guarda(dir .. "/" .. n) end
    end
  end
  return piu_recente
end

-- linguaggio = nil: tutti i progetti; altrimenti solo quelli di quel linguaggio
function M.elenco(linguaggio)
  local progetti = {}
  for _, lingua in ipairs(sottocartelle(M.RADICE)) do
    if not linguaggio or linguaggio == lingua then
      for _, nome in ipairs(sottocartelle(M.RADICE .. "/" .. lingua)) do
        local dir = M.RADICE .. "/" .. lingua .. "/" .. nome
        progetti[#progetti + 1] = { nome = nome, linguaggio = lingua, cartella = dir, quando = ultima_modifica(dir) }
      end
    end
  end
  if not linguaggio then
    for _, nome in ipairs(sottocartelle(M.VECCHI)) do
      local dir = M.VECCHI .. "/" .. nome
      progetti[#progetti + 1] = { nome = nome, cartella = dir, quando = ultima_modifica(dir) }
    end
  end
  table.sort(progetti, function(a, b) return a.quando > b.quando end)
  return progetti
end

local function quanto_tempo_fa(sec)
  local giorni = math.floor((os.time() - sec) / 86400)
  if giorni <= 0 then return "oggi" end
  if giorni == 1 then return "ieri" end
  if giorni < 30 then return giorni .. " giorni fa" end
  return os.date("%d/%m/%Y", sec)
end

local function etichetta(p)
  return p.linguaggio and (p.linguaggio .. " › " .. p.nome) or (breve(vim.fs.dirname(p.cartella)) .. " › " .. p.nome)
end

---------------------------------------------------------------------------
-- Aprire e creare progetti
---------------------------------------------------------------------------

-- Entra nella cartella del progetto e apre un file: quello richiesto, oppure l'ultimo
-- che avevi aperto lì, oppure il file principale, oppure il README.
function M.apri(dir, file)
  vim.fn.chdir(dir)
  if not file then
    for _, f in ipairs(vim.v.oldfiles) do
      local p = assoluto(f)
      if dentro(p, dir) and not dentro(p, dir .. "/build") and not dentro(p, dir .. "/.git") and vim.fn.filereadable(p) == 1 then
        file = p
        break
      end
    end
  end
  if not file then
    local info = M.progetto_di(dir)
    local L = info and info.linguaggio and PER_NOME[info.linguaggio]
    for _, candidato in ipairs({ L and L.principale or "", "README.md" }) do
      if candidato ~= "" and vim.fn.filereadable(dir .. "/" .. candidato) == 1 then
        file = dir .. "/" .. candidato
        break
      end
    end
  end
  if file then
    vim.cmd("edit " .. vim.fn.fnameescape(file))
  else
    Snacks.explorer()
  end
end

-- Crea la struttura di un progetto nuovo (README, .gitignore, Git) senza toccare
-- niente di quello che esiste già. Con principale = false non crea il file principale.
local function crea_progetto(L, nome, principale)
  local dir = M.RADICE .. "/" .. L.nome .. "/" .. nome
  vim.fn.mkdir(dir, "p")
  local function scrivi(file, righe)
    local p = dir .. "/" .. file
    if vim.fn.filereadable(p) == 0 then
      vim.fn.mkdir(vim.fs.dirname(p), "p")
      vim.fn.writefile(righe, p)
    end
  end
  scrivi("README.md", {
    "# " .. nome, "", "Progetto " .. L.nome .. " creato con Neovim.", "",
    "Per eseguirlo apri `" .. L.principale .. "` e premi Spazio r (oppure Ctrl+Invio).",
    "I file prodotti dalla compilazione finiscono nella cartella `build/`.",
  })
  scrivi(".gitignore", vim.list_extend({ "build/" }, vim.deepcopy(L.ignora or {})))
  if L.extra then
    for f, righe in pairs(L.extra(nome)) do scrivi(f, righe) end
  end
  if principale ~= false then scrivi(L.principale, L.modello(nome, (L.principale:gsub("%.[^.]+$", "")))) end
  if vim.fn.isdirectory(dir .. "/.git") == 0 and vim.fn.executable("git") == 1 then
    vim.system({ "git", "init", "-q", "-b", "main" }, { cwd = dir }):wait()
  end
  return dir
end

-- Toglie dal nome i caratteri che darebbero problemi (/ e virgolette); gli spazi diventano -
local function pulisci(nome)
  local pulito = vim.trim(nome or ""):gsub("[/\\\"'`]", ""):gsub("%s+", "-")
  return pulito
end

local function scegli_linguaggio(titolo, fatto)
  vim.ui.select(M.LINGUAGGI, {
    prompt = titolo,
    format_item = function(L)
      local n = #sottocartelle(M.RADICE .. "/" .. L.nome)
      return L.nome .. (n > 0 and ("  (" .. n .. (n == 1 and " progetto)" or " progetti)")) or "")
    end,
  }, function(L) if L then fatto(L) end end)
end

-- Nuovo progetto: linguaggio → nome → cartella creata e aperta.
-- Se il progetto esiste già lo apre senza sovrascrivere niente.
function M.nuovo_progetto(linguaggio)
  local function con_linguaggio(L)
    Snacks.input({ prompt = "Nome del progetto " .. L.nome }, function(nome)
      nome = pulisci(nome)
      if nome == "" then return end
      local dir = M.RADICE .. "/" .. L.nome .. "/" .. nome
      if vim.fn.isdirectory(dir) == 1 then
        avviso(("Il progetto «%s › %s» esiste già: lo apro senza cambiare niente."):format(L.nome, nome))
        return M.apri(dir)
      end
      crea_progetto(L, nome)
      M.apri(dir, dir .. "/" .. L.principale)
      avviso(("Progetto creato in\n%s\n\nEsegui: Spazio r  ·  Nuovo file: Spazio f n  ·  GitHub: Spazio G r"):format(breve(dir)))
    end)
  end
  if linguaggio and PER_NOME[linguaggio] then return con_linguaggio(PER_NOME[linguaggio]) end
  scegli_linguaggio("Nuovo progetto: quale linguaggio?", con_linguaggio)
end

-- Elenco di tutti i progetti (i più recenti in alto); la prima voce crea un progetto nuovo
function M.voci_progetti()
  local voci = {
    {
      text = "nuovo progetto crea", nuovo = true,
      preview = {
        ft = "markdown",
        text = table.concat({
          "# Nuovo progetto", "", "1. scegli il linguaggio", "2. scrivi il nome", "",
          "Lo creo in `~/Progetti informatici/<Linguaggio>/<nome>/` e lo apro.",
          "Se esiste già, lo apro senza cambiare niente.",
        }, "\n"),
      },
    },
  }
  for _, p in ipairs(M.elenco()) do
    local readme = p.cartella .. "/README.md"
    voci[#voci + 1] = {
      text = etichetta(p), progetto = p, preview = "file",
      file = vim.fn.filereadable(readme) == 1 and readme or p.cartella,
    }
  end
  return voci
end

function M.scegli_progetto()
  Snacks.picker.pick({
    title = "Apri un progetto (scrivi per cercare)",
    items = M.voci_progetti(),
    preview = "preview",
    format = function(v)
      if v.nuovo then return { { "\u{f067}  Nuovo progetto…", "Special" } } end
      local p = v.progetto
      return {
        { ("%-12s"):format(p.linguaggio or "~/Progetti"), p.linguaggio and "Special" or "Comment" },
        { p.nome },
        { "   " .. quanto_tempo_fa(p.quando), "Comment" },
      }
    end,
    confirm = function(picker, v)
      picker:close()
      if not v then return end
      vim.schedule(function()
        if v.nuovo then return M.nuovo_progetto() end
        M.apri(v.progetto.cartella)
        avviso("Progetto: " .. etichetta(v.progetto))
      end)
    end,
  })
end

---------------------------------------------------------------------------
-- File nuovi al posto giusto
---------------------------------------------------------------------------

-- Cartella in cui mettere un file nuovo dentro il progetto: quella del file aperto
-- (se è nel progetto e non in build/), altrimenti la cartella principale del progetto.
-- Se il nome contiene una /, è sempre relativo alla cartella principale.
local function cartella_nel_progetto(prog, nome)
  if nome:find("/") then return prog.cartella end
  local f = file_corrente()
  if f then
    local qui = vim.fs.dirname(assoluto(f))
    if dentro(qui, prog.cartella) and not dentro(qui, prog.cartella .. "/build") and not dentro(qui, prog.cartella .. "/.git") then
      return qui
    end
  end
  return prog.cartella
end

-- Sceglie (o crea) un progetto del linguaggio L. fatto(cartella, progetto_appena_creato)
local function scegli_progetto_del_linguaggio(L, nome_proposto, fatto)
  local opzioni = { { nuovo = true, nome = pulisci(nome_proposto) } }
  vim.list_extend(opzioni, M.elenco(L.nome))
  local function crea_e_continua(nome)
    nome = pulisci(nome)
    if nome == "" then return end
    local dir = M.RADICE .. "/" .. L.nome .. "/" .. nome
    local esisteva = vim.fn.isdirectory(dir) == 1
    if not esisteva then crea_progetto(L, nome, false) end
    fatto(dir, not esisteva)
  end
  vim.ui.select(opzioni, {
    prompt = "In quale progetto " .. L.nome .. " lo metto?",
    format_item = function(o)
      if o.nuovo then
        return o.nome ~= "" and ("\u{f067} Nuovo progetto «" .. o.nome .. "»") or "\u{f067} Nuovo progetto…"
      end
      return o.nome .. "   (" .. quanto_tempo_fa(o.quando) .. ")"
    end,
  }, function(o)
    if not o then return end
    if not o.nuovo then return fatto(o.cartella, false) end
    if o.nome ~= "" then return crea_e_continua(o.nome) end
    Snacks.input({ prompt = "Nome del progetto " .. L.nome }, crea_e_continua)
  end)
end

-- Decide dove va un file nuovo. fatto(percorso_completo, progetto_appena_creato, linguaggio)
local function destinazione(nome, fatto)
  nome = vim.trim(nome or ""):gsub("^/+", "")
  if nome == "" then return end
  local prog = M.progetto_corrente()

  local function nel_progetto(p, n, L)
    fatto(vim.fs.normalize(cartella_nel_progetto(p, n) .. "/" .. n), false, L)
  end
  -- fuori da un progetto: va in Progetti informatici/<L>/<progetto>/
  local function fuori(L, n)
    if not n:find("%.[^./]+$") then n = n .. "." .. L.ext[1] end
    local base = vim.fs.basename(n):gsub("%.[^.]+$", "")
    scegli_progetto_del_linguaggio(L, base, function(dir, nuovo)
      vim.fn.chdir(dir)
      fatto(vim.fs.normalize(dir .. "/" .. n), nuovo, L)
    end)
  end

  if prog then
    local Lp = prog.linguaggio and PER_NOME[prog.linguaggio]
    if Lp and not nome:find("%.[^./]+$") then nome = nome .. "." .. Lp.ext[1] end
    local L = M.linguaggio_da_file(nome)
    local diverso = Lp and L and L ~= Lp and not (COMPATIBILI[Lp.nome] or {})[L.nome]
    if not diverso then return nel_progetto(prog, nome, L) end
    vim.ui.select({ "qui", "altro" }, {
      prompt = ("«%s» è un file %s, ma sei nel progetto %s"):format(vim.fs.basename(nome), L.nome, etichetta(prog)),
      format_item = function(o)
        return o == "qui" and ("Mettilo qui, nel progetto «" .. prog.nome .. "»") or ("Mettilo in un progetto " .. L.nome)
      end,
    }, function(o)
      if o == "qui" then
        nel_progetto(prog, nome, L)
      elseif o == "altro" then
        fuori(L, vim.fs.basename(nome))
      end
    end)
    return
  end

  local L = M.linguaggio_da_file(nome)
  if L then return fuori(L, nome) end
  scegli_linguaggio(("Di che linguaggio è «%s»?"):format(nome), function(scelto) fuori(scelto, nome) end)
end

-- Contenuto iniziale di un file nuovo: il «Ciao» se è il primo file di un progetto nuovo,
-- lo scheletro della classe per Java, altrimenti vuoto.
local function contenuto_iniziale(percorso, progetto_nuovo, L)
  if not L then return {} end
  local C = vim.fs.basename(percorso):gsub("%.[^.]+$", "")
  if progetto_nuovo then
    local prog = M.progetto_di(percorso)
    return L.modello(prog and prog.nome or C, C)
  end
  return L.vuoto and L.vuoto(C) or {}
end

-- Spazio f n: chiede il nome e crea il file nella cartella giusta
function M.nuovo_file()
  local prog = M.progetto_corrente()
  local dove = prog and ("in " .. etichetta(prog)) or "(lo metto io nella cartella giusta)"
  Snacks.input({ prompt = "Nome del nuovo file " .. dove .. "   es. utils.py" }, function(nome)
    destinazione(nome, function(percorso, progetto_nuovo, L)
      if vim.fn.filereadable(percorso) == 1 then
        avviso("Il file esiste già: lo apro senza cambiarlo.")
      else
        vim.fn.mkdir(vim.fs.dirname(percorso), "p")
        vim.fn.writefile(contenuto_iniziale(percorso, progetto_nuovo, L), percorso)
        avviso("Creato " .. breve(percorso))
      end
      vim.cmd("edit " .. vim.fn.fnameescape(percorso))
    end)
  end)
end

-- Il file aperto non ha ancora un nome: lo chiede e lo salva al posto giusto
function M.salva_con_nome()
  Snacks.input({ prompt = "Questo file non ha ancora un nome: come lo chiamo?   es. esercizio.cpp" }, function(nome)
    destinazione(nome, function(percorso)
      if vim.fn.filereadable(percorso) == 1 then
        return avviso("Esiste già un file con questo nome:\n" .. breve(percorso) .. "\nPremi di nuovo Ctrl+S e scegli un altro nome.", AVVISO)
      end
      vim.fn.mkdir(vim.fs.dirname(percorso), "p")
      vim.cmd("saveas " .. vim.fn.fnameescape(percorso))
      vim.cmd("filetype detect")
      avviso("Salvato in " .. breve(percorso))
    end)
  end)
end

-- Per Ctrl+S e Spazio f s: salva normalmente, oppure chiede il nome se manca
function M.tasti_salva()
  if vim.bo.buftype == "" and vim.api.nvim_buf_get_name(0) == "" then
    return "<Esc><Cmd>lua require('config.progetti').salva_con_nome()<CR>"
  end
  return "<Cmd>write<CR><Esc>"
end

---------------------------------------------------------------------------
-- File di codice nuovi aperti fuori dai progetti (es. «vim prova.py» in Scaricati):
-- chiede se metterli in Progetti informatici o lasciarli dove sono.
---------------------------------------------------------------------------
local ESCLUSE = { CASA .. "/.config", CASA .. "/.local", CASA .. "/dotfiles", CASA .. "/Documenti/Obsidian Vault", "/tmp", "/etc", "/usr" }

local function da_organizzare(percorso)
  if #vim.api.nvim_list_uis() == 0 then return false end -- non quando Neovim lavora senza finestra
  local p = assoluto(percorso)
  for _, dir in ipairs(ESCLUSE) do
    if dentro(p, dir) then return false end
  end
  return M.linguaggio_da_file(p) ~= nil and M.progetto_di(p) == nil
end

function M.organizza_file_nuovo(buf)
  local vecchio = vim.api.nvim_buf_get_name(buf)
  local L = M.linguaggio_da_file(vecchio)
  if not L then return end
  local nome = vim.fs.basename(vecchio)
  vim.ui.select({ "sposta", "resta" }, {
    prompt = ("«%s» è un file nuovo, fuori dai progetti. Dove lo salvo?"):format(nome),
    format_item = function(o)
      if o == "sposta" then return "In Progetti informatici › " .. L.nome end
      return "Lascialo qui (" .. breve(vim.fs.dirname(vecchio)) .. ")"
    end,
  }, function(o)
    if o ~= "sposta" or not vim.api.nvim_buf_is_valid(buf) then return end
    scegli_progetto_del_linguaggio(L, (nome:gsub("%.[^.]+$", "")), function(dir, nuovo)
      local percorso = dir .. "/" .. nome
      vim.fn.chdir(dir)
      if vim.fn.filereadable(percorso) == 0 then
        local righe = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
        local vuoto = #righe == 1 and righe[1] == ""
        vim.fn.writefile(vuoto and contenuto_iniziale(percorso, nuovo, L) or righe, percorso)
      end
      vim.cmd("edit " .. vim.fn.fnameescape(percorso))
      -- chiude il buffer vecchio (era solo in memoria: nessun file viene cancellato)
      if vim.api.nvim_buf_is_valid(buf) and buf ~= vim.api.nvim_get_current_buf() then
        pcall(vim.api.nvim_buf_delete, buf, { force = true })
      end
      avviso("Salvato in " .. breve(percorso))
    end)
  end)
end

vim.api.nvim_create_autocmd("BufNewFile", {
  group = vim.api.nvim_create_augroup("progetti_organizza", { clear = true }),
  callback = function(ev)
    if vim.bo[ev.buf].buftype == "" and da_organizzare(ev.match) then
      vim.schedule(function() M.organizza_file_nuovo(ev.buf) end)
    end
  end,
})

-- Le cartelle dei linguaggi esistono sempre (se ne manca una viene ricreata)
for _, L in ipairs(M.LINGUAGGI) do vim.fn.mkdir(M.RADICE .. "/" .. L.nome, "p") end

---------------------------------------------------------------------------
-- Usate da altre parti della configurazione
---------------------------------------------------------------------------

-- Cartella build/ per i file prodotti dalla compilazione: nella cartella principale
-- del progetto, oppure accanto al file se non è in un progetto
function M.cartella_build(file)
  local prog = M.progetto_di(file)
  return (prog and prog.cartella or vim.fs.dirname(assoluto(file))) .. "/build"
end

-- Linguaggio (cartella) per un repository di GitHub, dal suo linguaggio principale
local DA_GITHUB = { HTML = "Web", CSS = "Web", SCSS = "Web", Vue = "Web" }
function M.linguaggio_da_github(nome)
  if not nome then return nil end
  return PER_NOME[nome] and nome or DA_GITHUB[nome]
end

function M.per_nome(nome) return PER_NOME[nome] end

return M
