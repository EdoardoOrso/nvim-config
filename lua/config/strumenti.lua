-- Funzioni usate dalle scorciatoie e dal menu comandi:
-- Git, GitHub, assistente AI (Claude Code), menu e guida
local M = { git = {}, github = {}, ai = {} }

local INFO, AVVISO, ERRORE = vim.log.levels.INFO, vim.log.levels.WARN, vim.log.levels.ERROR

local function avviso(testo, livello, titolo)
  vim.notify(testo, livello or INFO, { title = titolo })
end

-- Esegue un comando e restituisce quello che stampa (nil se fallisce)
local function leggi(cmd)
  local r = vim.system(cmd, { text = true, cwd = vim.fn.getcwd() }):wait()
  if r.code ~= 0 then return nil end
  return vim.trim(r.stdout or "")
end

local function in_repo()
  return leggi({ "git", "rev-parse", "--is-inside-work-tree" }) == "true"
end

local function richiedi_repo()
  if in_repo() then return true end
  avviso("Questa cartella non usa ancora Git.\nUsa «Git: inizializza» (Spazio g i) oppure «GitHub: crea repository» (Spazio G r).", AVVISO, "Git")
  return false
end

-- Esegue un comando in background e mostra il risultato in una notifica
local function esegui(cmd, titolo, dopo, suggerimento)
  avviso("In corso…", INFO, titolo)
  vim.system(cmd, { text = true, cwd = vim.fn.getcwd() }, function(r)
    vim.schedule(function()
      local testo = vim.trim((r.stdout or "") .. "\n" .. (r.stderr or ""))
      if r.code == 0 then
        avviso(testo ~= "" and testo or "Fatto.", INFO, titolo .. " ✓")
        vim.cmd("silent! checktime")
        if dopo then dopo() end
      else
        if suggerimento then testo = testo .. "\n\n" .. suggerimento end
        avviso(testo ~= "" and testo or "Qualcosa è andato storto.", ERRORE, titolo .. ": errore")
      end
    end)
  end)
end

-- Esegue uno script in una finestra di terminale, così vedi tutto quello che succede.
-- Gli argomenti arrivano allo script come $1, $2, ...
local function nel_terminale(titolo, script, argomenti)
  local cmd = { "bash", "-c", "(\n" .. script .. "\n)\necho\nread -n1 -s -r -p 'Premi un tasto per chiudere…'", "bash" }
  vim.list_extend(cmd, argomenti or {})
  Snacks.terminal.open(cmd, {
    cwd = vim.fn.getcwd(),
    win = { position = "float", border = "rounded", title = " " .. titolo .. " ", width = 0.7, height = 0.6 },
  })
end

---------------------------------------------------------------------------
-- Git
---------------------------------------------------------------------------
function M.git.inizializza()
  if in_repo() then return avviso("Questa cartella usa già Git.", INFO, "Git") end
  esegui({ "git", "init", "-b", "main" }, "Git: inizializza")
end

function M.git.commit()
  if not richiedi_repo() then return end
  vim.cmd("silent! wall")
  if leggi({ "git", "status", "--porcelain" }) == "" then
    return avviso("Non ci sono modifiche da salvare.", INFO, "Commit")
  end
  Snacks.input({ prompt = "Messaggio del commit (cosa hai cambiato?)" }, function(msg)
    if msg and vim.trim(msg) ~= "" then
      esegui({ "sh", "-c", 'git add -A && git commit -q -m "$1" && git log -1 --pretty="%h %s"', "sh", msg }, "Commit")
    end
  end)
end

function M.git.push()
  if not richiedi_repo() then return end
  if (leggi({ "git", "remote" }) or "") == "" then
    return avviso("Questa cartella non è collegata a GitHub.\nUsa «GitHub: crea repository» (Spazio G r) o «GitHub: collega» (Spazio G l).", AVVISO, "Push")
  end
  esegui({ "sh", "-c", "if git rev-parse --abbrev-ref '@{u}' >/dev/null 2>&1; then git push; else git push -u origin HEAD; fi" }, "Push")
end

function M.git.pull()
  if not richiedi_repo() then return end
  esegui({ "git", "pull", "--ff-only" }, "Pull", nil,
    "Se le tue modifiche e quelle su GitHub si sovrappongono, apri Lazygit (Spazio g g) per sistemarle.")
end

function M.git.nuovo_branch()
  if not richiedi_repo() then return end
  Snacks.input({ prompt = "Nome del nuovo branch (es. nuova-funzione)" }, function(nome)
    if not nome or vim.trim(nome) == "" then return end
    nome = vim.trim(nome):gsub("%s+", "-")
    esegui({ "git", "switch", "-c", nome }, "Nuovo branch")
  end)
end

---------------------------------------------------------------------------
-- GitHub (usa il comando gh, con cui hai già fatto l'accesso)
---------------------------------------------------------------------------
function M.github.crea_repo()
  local nome_cartella = vim.fn.fnamemodify(vim.fn.getcwd(), ":t")
  Snacks.input({ prompt = "Nome del nuovo repository su GitHub", default = nome_cartella }, function(nome)
    if not nome or vim.trim(nome) == "" then return end
    vim.ui.select({ "Privato (lo vedi solo tu)", "Pubblico (lo vedono tutti)" }, { prompt = "Chi può vederlo?" }, function(scelta, i)
      if not scelta then return end
      nel_terminale("Crea repository GitHub", [[
set -e
if [ ! -d .git ]; then echo "→ Preparo la cartella per Git"; git init -q -b main; fi
if git remote get-url origin >/dev/null 2>&1; then
  echo "Questa cartella è già collegata a: $(git remote get-url origin)"; exit 1
fi
if ! git rev-parse -q --verify HEAD >/dev/null; then
  git add -A
  n=$(git status --short | wc -l)
  [ "$n" -eq 0 ] && { echo "La cartella è vuota: aggiungi almeno un file."; exit 1; }
  echo "File che verranno caricati su GitHub:"; git status --short | head -40
  [ "$n" -gt 40 ] && echo "… e altri $((n - 40))"
  echo; read -r -p "Va bene? Creo il primo commit con questi file (s/n) " r
  if [ "$r" != "s" ]; then
    git reset -q; echo "Annullato. Per escludere dei file puoi elencarli in un file .gitignore."; exit 1
  fi
  git commit -q -m "Primo commit"
fi
echo "→ Creo il repository «$1» su GitHub e carico i file…"
gh repo create "$1" "$2" --source=. --remote=origin --push
echo; echo "✓ Fatto! Indirizzo: $(gh repo view --json url -q .url)"]],
        { vim.trim(nome), i == 1 and "--private" or "--public" })
    end)
  end)
end

function M.github.collega()
  Snacks.input({ prompt = "Repository da collegare (es. EdoardoOrso/progetto, oppure l'indirizzo)" }, function(s)
    if not s or vim.trim(s) == "" then return end
    s = vim.trim(s)
    local url = s
    if not (s:find("://", 1, true) or s:find("^git@")) then
      url = "https://github.com/" .. (s:gsub("%.git$", "")) .. ".git"
    end
    nel_terminale("Collega a GitHub", [[
set -e
if [ ! -d .git ]; then echo "→ Preparo la cartella per Git"; git init -q -b main; fi
if git remote get-url origin >/dev/null 2>&1; then git remote set-url origin "$1"; else git remote add origin "$1"; fi
echo "→ Controllo il repository…"; git fetch -q origin
ramo=$(git remote show origin | sed -n 's/.*HEAD branch: //p')
if ! git rev-parse -q --verify HEAD >/dev/null && [ -n "$ramo" ] && [ "$ramo" != "(unknown)" ]; then
  echo "→ Scarico i file del repository (branch $ramo)"; git checkout -q -b "$ramo" --track "origin/$ramo"
fi
echo; echo "✓ Collegato a $1"]], { url })
  end)
end

function M.github.clona()
  avviso("Carico l'elenco dei tuoi repository…", INFO, "GitHub")
  vim.system({ "gh", "repo", "list", "--limit", "200", "--json", "nameWithOwner,description,isPrivate,primaryLanguage" }, { text = true }, function(r)
    vim.schedule(function()
      if r.code ~= 0 then return avviso(r.stderr or "Errore", ERRORE, "GitHub") end
      local voci = {}
      for _, repo in ipairs(vim.json.decode(r.stdout, { luanil = { object = true } })) do
        voci[#voci + 1] = {
          text = repo.nameWithOwner .. " " .. (repo.description or ""),
          nome = repo.nameWithOwner, descr = repo.description or "", privato = repo.isPrivate,
          lingua = type(repo.primaryLanguage) == "table" and repo.primaryLanguage.name or nil,
        }
      end
      Snacks.picker.pick({
        title = "Quale repository vuoi scaricare in Progetti informatici?",
        items = voci,
        layout = "select",
        format = function(v)
          return { { v.nome, "Special" }, { v.privato and "  privato" or "  pubblico", "Comment" }, { "  " .. v.descr, "Comment" } }
        end,
        confirm = function(picker, v)
          picker:close()
          if not v then return end
          -- va in ~/Progetti informatici/<Linguaggio>/<nome>: il linguaggio indicato da GitHub è il primo della lista
          local P = require("config.progetti")
          local rilevato = P.linguaggio_da_github(v.lingua)
          local scelte = {}
          for _, L in ipairs(P.LINGUAGGI) do
            if L.nome == rilevato then table.insert(scelte, 1, L.nome) else scelte[#scelte + 1] = L.nome end
          end
          vim.ui.select(scelte, {
            prompt = "In quale cartella di linguaggio lo metto?",
            format_item = function(n) return n == rilevato and (n .. "   (indicato da GitHub)") or n end,
          }, function(lingua)
            if not lingua then return end
            local dest = P.RADICE .. "/" .. lingua .. "/" .. v.nome:match("[^/]+$")
            if vim.uv.fs_stat(dest) then
              avviso("Il progetto c'è già: lo apro senza cambiare niente.", INFO, "GitHub")
              return P.apri(dest)
            end
            vim.fn.mkdir(vim.fs.dirname(dest), "p")
            esegui({ "gh", "repo", "clone", v.nome, dest }, "Scarico " .. v.nome, function() P.apri(dest) end)
          end)
        end,
      })
    end)
  end)
end

function M.github.crea_pr()
  if not richiedi_repo() then return end
  local ramo = leggi({ "git", "branch", "--show-current" }) or ""
  local principale = leggi({ "gh", "repo", "view", "--json", "defaultBranchRef", "-q", ".defaultBranchRef.name" })
  if not principale then
    return avviso("Questa cartella non è collegata a un repository GitHub.", AVVISO, "Pull request")
  end
  if ramo == principale then
    return avviso(("Sei sul branch principale (%s).\nPrima crea un nuovo branch (Spazio g n), fai le modifiche e il commit, poi crea la pull request."):format(principale), AVVISO, "Pull request")
  end
  if (leggi({ "git", "status", "--porcelain" }) or "") ~= "" then
    avviso("Ci sono modifiche senza commit: non saranno nella pull request.", AVVISO, "Pull request")
  end
  Snacks.input({ prompt = "Titolo della pull request", default = leggi({ "git", "log", "-1", "--pretty=%s" }) or "" }, function(titolo)
    if not titolo or vim.trim(titolo) == "" then return end
    Snacks.input({ prompt = "Descrizione (facoltativa, Invio per saltare)" }, function(descr)
      if descr == nil then return end
      nel_terminale("Crea pull request", [[
set -e
echo "→ Invio il branch su GitHub…"; git push -q -u origin HEAD
echo "→ Creo la pull request…"; gh pr create --base "$3" --title "$1" --body "$2"
echo; echo "✓ Fatto!"]], { titolo, descr, principale })
    end)
  end)
end

---------------------------------------------------------------------------
-- Assistente AI (Claude Code nel pannello a destra)
---------------------------------------------------------------------------
local SEMPLICE = " Rispondi in italiano, in modo semplice."

-- Il file corrente (e la selezione, se c'è) diventa un riferimento per Claude: @file#L10-20
local function contesto()
  local file = vim.fn.expand("%:.")
  if file == "" or vim.bo.buftype ~= "" then return nil end
  if vim.bo.modified then vim.cmd("silent! write") end
  local modo = vim.fn.mode()
  if modo == "v" or modo == "V" or modo == "\22" then
    local da, a = vim.fn.line("v"), vim.fn.line(".")
    if da > a then da, a = a, da end
    vim.cmd("normal! \27") -- esce dalla selezione
    return { rif = ("@%s#L%d-%d"):format(file, da, a), da = da, a = a, sel = true }
  end
  return { rif = "@" .. file, da = 1, a = vim.api.nvim_buf_line_count(0), riga = vim.fn.line("."), sel = false }
end

-- Scrive la richiesta nella chat di Claude (e la apre se è chiusa)
local function chiedi(testo)
  require("claudecode")
  local terminale = require("claudecode.terminal")
  local buf = terminale.get_active_terminal_bufnr()
  if buf and vim.api.nvim_buf_is_valid(buf) then
    terminale.send_to_terminal(testo, { submit = true, focus = true })
  else
    terminale.open({}, vim.fn.shellescape(testo))
  end
end

local function serve_file()
  avviso("Apri prima un file (o seleziona del codice).", AVVISO, "AI")
end

function M.ai.apri() vim.cmd("ClaudeCode") end

function M.ai.spiega()
  local c = contesto()
  if not c then return serve_file() end
  chiedi("Spiegami cosa fa questo codice: " .. c.rif .. ". Rispondi in italiano, in modo semplice: sto imparando a programmare.")
end

function M.ai.migliora()
  local c = contesto()
  if not c then return serve_file() end
  chiedi("Suggeriscimi come migliorare questo codice (leggibilità, errori nascosti, prestazioni): " .. c.rif
    .. ". Prima elenca i suggerimenti, poi chiedimi quali applicare." .. SEMPLICE)
end

function M.ai.correggi()
  local c = contesto()
  if not c then return serve_file() end
  local errori = {}
  for _, d in ipairs(vim.diagnostic.get(0)) do
    local riga = d.lnum + 1
    if riga >= c.da and riga <= c.a and d.severity <= vim.diagnostic.severity.WARN then
      errori[#errori + 1] = ("- riga %d: %s"):format(riga, (d.message:gsub("\n", " ")))
    end
  end
  local testo = "Correggi gli errori in " .. c.rif .. "."
  if #errori > 0 then
    testo = testo .. " L'editor segnala:\n" .. table.concat(errori, "\n") .. "\n"
  else
    testo = testo .. " L'editor non segnala errori: cerca eventuali bug."
  end
  chiedi(testo .. " Spiegami cosa era sbagliato e cosa hai cambiato." .. SEMPLICE)
end

function M.ai.genera()
  local c = contesto()
  Snacks.input({ prompt = "Cosa vuoi che scriva Claude?" }, function(richiesta)
    if not richiesta or vim.trim(richiesta) == "" then return end
    local dove = ""
    if c then
      dove = c.sel and (" Modifica " .. c.rif .. " per farlo.")
        or (" Lavora nel file " .. c.rif .. ", vicino alla riga " .. c.riga .. ".")
    end
    chiedi(richiesta .. "." .. dove .. SEMPLICE)
  end)
end

function M.ai.domanda()
  Snacks.input({ prompt = "Domanda sul progetto" }, function(q)
    if q and vim.trim(q) ~= "" then chiedi(q .. SEMPLICE) end
  end)
end

-- Aggiunge alla chat il file corrente, la selezione o il file scelto nell'esplora file
function M.ai.aggiungi()
  local modo = vim.fn.mode()
  if vim.bo.filetype == "snacks_picker_list" then
    vim.cmd("ClaudeCodeTreeAdd")
  elseif modo == "v" or modo == "V" or modo == "\22" then
    vim.cmd("normal! \27")
    vim.cmd("'<,'>ClaudeCodeSend")
  else
    vim.cmd("ClaudeCodeAdd %")
  end
end

---------------------------------------------------------------------------
-- Esegui il file (F5): salva, compila se serve ed esegue in un terminale in basso.
-- Nei comandi, $1 è il nome del file, $2 il nome senza estensione e $3 la cartella
-- build/ del progetto, dove finiscono i file prodotti dalla compilazione (.o, eseguibili, .class).
---------------------------------------------------------------------------
local ESECUZIONE = {
  cpp = { 'g++ -std=c++20 -Wall -Wextra -c "$1" -o "$3/$2.o" && g++ "$3/$2.o" -o "$3/$2" && "$3/$2"', serve = "g++", pacchetto = "gcc" },
  c = { 'gcc -Wall -Wextra -c "$1" -o "$3/$2.o" && gcc "$3/$2.o" -o "$3/$2" && "$3/$2"', serve = "gcc", pacchetto = "gcc" },
  java = { 'javac -d "$3" -sourcepath . "$1" && java -cp "$3" "$2"', serve = "javac", pacchetto = "jdk-openjdk" },
  -- con Cargo.toml compila tutto il progetto con cargo, altrimenti solo il file
  rust = {
    'if [ -f "$(dirname "$3")/Cargo.toml" ]; then cd "$(dirname "$3")" && CARGO_TARGET_DIR="$3" cargo run -q; else rustc --edition 2021 "$1" -o "$3/$2" && "$3/$2"; fi',
    serve = "rustc", pacchetto = "rust",
  },
  go = {
    'if [ -f go.mod ]; then go build -o "$3/$2" .; else go build -o "$3/$2" "$1"; fi && "$3/$2"',
    serve = "go", pacchetto = "go",
  },
  python = { 'python3 "$1"', serve = "python3", pacchetto = "python" },
  javascript = { 'node "$1"', serve = "node", pacchetto = "nodejs" },
  typescript = { 'node "$1"', serve = "node", pacchetto = "nodejs" }, -- Node legge già TypeScript
  sh = { 'bash "$1"' },
  lua = { 'lua "$1"', serve = "lua", pacchetto = "lua" },
}

function M.esegui_file()
  local file = vim.fn.expand("%:p")
  if file == "" or vim.bo.buftype ~= "" then
    return avviso("Apri prima un file da eseguire.", AVVISO, "Esegui")
  end
  vim.cmd("silent! write")
  local tipo = vim.bo.filetype
  if tipo == "html" then
    vim.ui.open(file)
    return avviso("Apro la pagina nel browser.", INFO, "Esegui")
  end
  local voce = ESECUZIONE[tipo]
  if not voce then
    return avviso(("Non so ancora come eseguire i file di tipo «%s».\nPosso farlo con: C, C++, Java, Python, JavaScript, TypeScript, Rust, Go, Lua, Bash, HTML."):format(tipo), AVVISO, "Esegui")
  end
  if voce.serve and vim.fn.executable(voce.serve) == 0 then
    return avviso(("Per eseguire questo file serve «%s», che non è installato.\nPer installarlo, nel terminale scrivi:\n\n  sudo pacman -S %s"):format(voce.serve, voce.pacchetto or voce.serve), AVVISO, "Esegui")
  end
  local comando = voce[1]
  local build = require("config.progetti").cartella_build(file)
  local compila = comando:find("$3", 1, true) ~= nil
  if compila then vim.fn.mkdir(build, "p") end
  local script = table.concat({
    "echo " .. vim.fn.shellescape(compila
      and ("▶ Compilo ed eseguo %s   (i file prodotti vanno in %s)"):format(vim.fn.expand("%:t"), vim.fn.fnamemodify(build, ":~"))
      or ("▶ Eseguo %s"):format(vim.fn.expand("%:t"))),
    "echo",
    comando,
    "codice=$?", "echo",
    'if [ $codice -eq 0 ]; then echo "✓ Programma terminato"; else echo "✗ Terminato con errore (codice $codice)"; fi',
    "read -n1 -s -r -p 'Premi un tasto per chiudere…'",
  }, "\n")
  Snacks.terminal.open(
    { "bash", "-c", script, "bash", vim.fn.expand("%:t"), vim.fn.expand("%:t:r"), build },
    { cwd = vim.fn.expand("%:p:h"), win = { position = "bottom", height = 0.35 } }
  )
end

---------------------------------------------------------------------------
-- Menu comandi e guida
---------------------------------------------------------------------------

-- "<leader>gc" diventa "Spazio g c", "<F5>" diventa "F5"
local function leggibile(tasti)
  if tasti == "<leader><leader>" then return "Spazio Spazio" end
  if tasti:match("^<F%d+>$") then return tasti:sub(2, -2) end
  local con_spazio = tasti:find("^<leader>") ~= nil
  local resto = tasti:gsub("^<leader>", "")
  local lettere = {}
  for c in resto:gmatch(".") do lettere[#lettere + 1] = c end
  return (con_spazio and "Spazio " or "") .. table.concat(lettere, " ")
end

function M.menu()
  local voci = {}
  for _, v in ipairs(require("config.tasti").voci) do
    if v.menu ~= false then
      voci[#voci + 1] = { text = v.gruppo .. " " .. v[3], gruppo = v.gruppo, desc = v[3], tasti = leggibile(v[1]), azione = v[2] }
    end
  end
  voci[#voci + 1] = {
    text = "Editor tutti i comandi di Neovim", gruppo = "Editor", desc = "Tutti i comandi di Neovim (in inglese)",
    tasti = "", azione = function() Snacks.picker.commands() end,
  }
  Snacks.picker.pick({
    title = "Menu comandi: scrivi per cercare",
    items = voci,
    layout = "vscode",
    format = function(v)
      return { { ("%-10s"):format(v.gruppo), "Special" }, { v.desc }, { "   " .. v.tasti, "Comment" } }
    end,
    confirm = function(picker, v)
      picker:close()
      if v then vim.schedule(v.azione) end
    end,
  })
end

function M.guida()
  Snacks.win({
    file = vim.fn.stdpath("config") .. "/GUIDA.md",
    width = 0.8,
    height = 0.85,
    border = "rounded",
    title = " Guida (q per chiudere) ",
    bo = { modifiable = false },
    wo = { wrap = true, spell = false, conceallevel = 2 },
    keys = { q = "close" },
  })
end

return M
