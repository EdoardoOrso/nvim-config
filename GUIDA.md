# Guida a Neovim

Premi `q` per chiudere questa guida. La riapri quando vuoi con `Spazio ?` (oppure scrivendo `:Aiuto`).

> **Le tre cose da ricordare**
> 1. `Spazio Spazio` apre il **menu comandi**: scrivi cosa vuoi fare (es. "commit", "spiega", "cerca").
> 2. Premi `Spazio` e **aspetta un attimo**: in basso compaiono tutti i tasti possibili.
> 3. `Esc` ti riporta sempre alla modalità normale.

## Le modalità

Neovim ha diverse **modalità**: quella attiva è scritta in basso a sinistra.

| Modalità | A cosa serve | Come entri | Come esci |
|---|---|---|---|
| NORMALE | muoverti e dare comandi | `Esc` | — |
| SCRITTURA | scrivere testo | `i` (prima del cursore), `A` (fine riga), `o` (nuova riga) | `Esc` |
| SELEZIONE | selezionare testo | `v` (caratteri), `V` (righe intere) | `Esc` |
| COMANDO | comandi che iniziano con `:` | `:` | `Esc` o `Invio` |

Funziona anche il **mouse**: clic per spostare il cursore, trascina per selezionare, rotella per scorrere.

## Le basi (modalità NORMALE)

| Tasti | Cosa fa |
|---|---|
| `Ctrl+S` | salva |
| `Spazio q` | esci (chiede se salvare) |
| `u` / `Ctrl+R` | annulla / ripeti |
| `w a s d` (come Minecraft) o le frecce | su, sinistra, giù, destra |
| `e` / `b` | parola successiva / precedente |
| `gg` / `G` | inizio / fine del file |
| `0` / `$` | inizio / fine della riga |
| `Canc` | cancella il carattere sotto il cursore |
| `Backspace` | cancella il carattere prima del cursore |
| `X` (Shift+x) oppure `xx` | cancella (taglia) la riga intera |
| `xd` | cancella un carattere (come `Canc`) |
| `x` + direzione | cancella in quella direzione (es. `xs` = questa riga e quella sotto) |
| `x` (con testo selezionato) | cancella la selezione |
| `yy` | copia la riga |
| `p` | incolla |
| `.` | ripete l'ultima modifica |
| `/parola` poi `Invio` | cerca nel file (`n` = risultato successivo, `Esc` = toglie l'evidenziazione) |
| `gc` (con testo selezionato) o `gcc` | commenta o scommenta |
| `>` / `<` (con testo selezionato) | sposta il rientro a destra / sinistra |
| `Alt+j` / `Alt+k` | sposta la riga giù / su |
| `za` | chiude o apre un blocco di codice |
| `K` | mostra informazioni sulla parola sotto il cursore |

Copia e incolla funzionano anche con le altre app.

### Scorciatoie come in VS Code

Funzionano in ogni modalità, anche mentre scrivi:

| Tasti | Cosa fa |
|---|---|
| `Ctrl+C` / `Ctrl+X` / `Ctrl+V` | copia / taglia / incolla |
| `Ctrl+Z` / `Ctrl+Y` | annulla / ripeti |
| `Ctrl+A` | seleziona tutto |
| `Shift + frecce` | seleziona; se poi scrivi, sostituisci il testo selezionato |
| `Ctrl+/` | commenta o scommenta la riga (o le righe selezionate) |
| `Alt + ↑ / ↓` | sposta la riga su / giù |
| `Tab` / `Shift+Tab` (con testo selezionato) | aumenta / diminuisci il rientro |
| `Ctrl+Backspace` | cancella la parola prima del cursore |
| `Ctrl+F` | cerca nel file |
| `Ctrl+P` | trova un file |
| `Ctrl+B` | esplora file |
| `` Ctrl+` `` | terminale |
| `F1` | menu comandi |

Le parentesi e le virgolette si chiudono da sole. Mentre scrivi compaiono i suggerimenti:
il primo è già scelto (lo vedi in grigio nel testo), `Tab` o `Invio` lo accettano, le frecce ne scelgono un altro, `Esc` li chiude.

### Tasti WASD (stile Minecraft)

`w a s d` muovono il cursore come in Minecraft. Per questo alcuni tasti di Vim sono cambiati:
**cancellare** si fa con `x` (non `d`), le **parole** si saltano con `e` e `b`, per **scrivere** usi `i` o `A`.
Le maiuscole `W A S D` e i tasti `h j k l` funzionano come sempre.
Puoi spegnere o riaccendere i tasti WASD con `Spazio o k`: da spenti torna tutto come in Vim normale
(e i tutorial che trovi online valgono di nuovo così come sono).

## Il menu: tutto parte da Spazio

| Tasti | Gruppo |
|---|---|
| `Spazio Spazio` | **Menu comandi** con ricerca |
| `Spazio e` | Esplora file (pannello a sinistra) |
| `Spazio f …` | File |
| `Spazio / ` | Cerca un testo in tutto il progetto |
| `Spazio s …` | Altre ricerche |
| `Spazio c …` | Codice |
| `Spazio g …` | Git |
| `Spazio G …` | GitHub (G maiuscola) |
| `Spazio a …` | Assistente AI (Claude) |
| `Spazio n …` | Note di Obsidian |
| `Spazio t …` | Terminale |
| `Spazio o …` | Opzioni |
| `Spazio ?` | Questa guida |

## File e ricerca

| Tasti | Cosa fa |
|---|---|
| `Ctrl+P` o `Spazio f f` | trova un file scrivendo una parte del nome |
| `Spazio f r` | file recenti |
| `Spazio f N` | **nuovo progetto**: scegli il linguaggio e scrivi il nome (nella schermata iniziale: `N`) |
| `Spazio f n` | **nuovo file**, salvato subito nella cartella giusta (nella schermata iniziale: `n`) |
| `Spazio f p` | **apri un progetto**: tutti i tuoi progetti, i più recenti in alto (nella schermata iniziale: `p`) |
| `Spazio f P` | apri la cartella Progetti informatici nel pannello dei file |
| `Spazio f l` | **riprendi da dove eri rimasto**: riapre i file dell'ultima volta in questa cartella (nella schermata iniziale: `u`) |
| `Spazio e` | esplora file: `Invio` apre, `a` crea, `r` rinomina, `d` cancella, `?` mostra gli altri tasti |
| `Spazio /` | cerca un testo in tutti i file del progetto |
| `Shift+H` / `Shift+L` | file aperto precedente / successivo (le schede in alto) |
| `Spazio ,` | elenco dei file aperti |
| `Spazio f x` | chiudi il file corrente |
| `Ctrl+h` / `Ctrl+l` | vai alla finestra a sinistra / destra (anche `Ctrl+j`, `Ctrl+k`) |

Nei menu di ricerca: scrivi per filtrare, usa le frecce per scegliere, `Invio` per aprire, `Esc` per chiudere.

## Progetti informatici (organizzati per linguaggio)

Ogni progetto ha la sua cartella, dentro la cartella del suo linguaggio:

```
~/Progetti informatici/
├── Python/calcolatrice/   main.py, README.md
├── C/programma/           main.c, build/ (main.o e il programma)
├── C++/gioco/             main.cpp, build/
└── Java/ JavaScript/ TypeScript/ Rust/ Go/ Lua/ Web/
```

- **Nuovo progetto** (`Spazio f N`): scegli il linguaggio, scrivi il nome e premi `Invio`. Neovim crea la cartella (e quella del linguaggio, se manca), un file di partenza che stampa "Ciao", il README e Git, poi entra nella cartella. Se il progetto esiste già lo apre **senza cambiare niente**.
- **Riaprire un progetto** (`Spazio f p`): scrivi una parte del nome, poi `Invio`. Riapre l'ultimo file su cui stavi lavorando. A destra vedi l'anteprima del README. Ci sono anche i vecchi progetti di `~/Progetti`, che restano dove sono.
- **Nuovo file** (`Spazio f n`): scrivi il nome, ad esempio `nemico.cpp`.
  - Se sei in un progetto, il file va nella cartella del file che hai aperto (oppure nella cartella principale del progetto). Senza estensione usa quella del progetto (`nemico` diventa `nemico.cpp`); con una `/` crei anche le sottocartelle (`src/mappa.cpp`).
  - Se il file è di un altro linguaggio (un `.py` in un progetto C++), ti chiede se metterlo lì o in un progetto Python.
  - Se non sei in un progetto, riconosce il linguaggio dall'estensione (o te lo chiede) e ti fa scegliere il progetto. La prima scelta, già selezionata, è un **progetto nuovo con lo stesso nome del file**: basta premere `Invio`.
- **Ctrl+S su un file senza nome** (ad esempio dopo `:enew`): chiede il nome e lo salva al posto giusto, come sopra.
- Se apri un file di codice nuovo fuori dai progetti (ad esempio `vim prova.py` in Scaricati), Neovim ti chiede se metterlo in Progetti informatici o lasciarlo lì.
- Quando esegui un programma con `Spazio r`, i file prodotti dalla compilazione (`.o`, il programma, i `.class` di Java) finiscono in `build/`, nella cartella principale del progetto. Git li ignora.
- Neovim non sposta, non rinomina e non cancella mai i progetti: crea solo cartelle e file nuovi.

## Programmare

- **Colori del codice** ed **errori in tempo reale**: gli errori sono sottolineati e hanno una lettera a sinistra (`E` = errore, `A` = avviso). Funziona con C, C++, Python, Java, Go, Rust, JavaScript, TypeScript, HTML, CSS, Bash, Markdown e Lua. Con Java, la prima volta che apri un progetto servono alcuni secondi.
- I progetti **Rust** usano la struttura standard: `Cargo.toml` e il codice in `src/main.rs`.
- **Completamento automatico**: mentre scrivi compare un elenco di suggerimenti. Scegli con `Tab` o con le frecce, conferma con `Invio`.
- **Formattazione automatica** ogni volta che salvi (tranne le note Markdown).

| Tasti | Cosa fa |
|---|---|
| `Spazio r`, `Ctrl+Invio` o `F5` | **esegui il file**: salva, compila se serve (C, C++, Java, Go, Rust: i file prodotti vanno in `build/`) ed esegue in un terminale in basso. Funziona anche con Python, JavaScript, TypeScript, Lua e Bash; i file HTML si aprono nel browser |
| `gd` | vai alla definizione (dove è scritta la funzione o la variabile) |
| `K` | documentazione della parola sotto il cursore |
| `Spazio c d` | mostra l'errore della riga |
| `Spazio c D` | elenco di tutti gli errori |
| `Spazio c a` | correzioni rapide proposte dall'editor |
| `Spazio c r` | rinomina una variabile o funzione in tutto il progetto |
| `Spazio c u` | dove viene usata una funzione |
| `Spazio c f` | formatta il file adesso |
| `Spazio c F` | attiva o disattiva la formattazione al salvataggio |

## Assistente AI (Claude)

La chat si apre **a destra** ed è Claude Code, che usa il tuo abbonamento. Claude vede il file aperto e il testo che selezioni.

| Tasti | Cosa fa |
|---|---|
| `Spazio a a` | apri o chiudi la chat |
| `Spazio a e` | **spiega** il codice (seleziona prima con `V`, altrimenti spiega tutto il file) |
| `Spazio a m` | suggerisci **miglioramenti** |
| `Spazio a c` | **correggi** gli errori (gli passa anche gli errori segnalati dall'editor) |
| `Spazio a g` | **genera** codice: scrivi cosa ti serve |
| `Spazio a d` | fai una **domanda** sul progetto |
| `Spazio a s` | aggiungi alla chat il file o la selezione |
| `Spazio a y` / `Spazio a n` | accetta / rifiuta la modifica proposta da Claude |
| `Spazio a r` | riprendi una conversazione precedente |
| `Ctrl+h` | dalla chat torna al codice (oppure fai clic sul codice) |

Quando Claude vuole modificare un file, ti mostra **prima e dopo** affiancati: decidi tu se accettare.
La prima volta che usi Claude in una cartella, ti chiede se ti fidi di quella cartella.

## Git (salvare le versioni del progetto)

| Tasti | Cosa fa |
|---|---|
| `Spazio g g` | **Lazygit**: tutto Git in una finestra (`?` mostra i tasti, `q` esce) |
| `Spazio g s` | file modificati |
| `Spazio g c` | **commit**: salva una versione con un messaggio |
| `Spazio g p` | **push**: invia i commit su GitHub |
| `Spazio g l` | **pull**: scarica le novità da GitHub |
| `Spazio g n` | nuovo branch |
| `Spazio g b` | cambia branch |
| `Spazio g d` | differenze del file rispetto all'ultimo commit |
| `]h` / `[h` | vai alla modifica successiva / precedente |
| `Spazio g v` | anteprima della modifica sotto il cursore |
| `Spazio g u` | annulla la modifica sotto il cursore |
| `Spazio g L` | storia dei commit |
| `Spazio g i` | inizializza Git in una cartella nuova |

A sinistra dei numeri di riga vedi i segni di Git: verde = riga aggiunta, giallo = modificata, rosso = cancellata.

## GitHub

| Tasti | Cosa fa |
|---|---|
| `Spazio G r` | **crea un repository** su GitHub dalla cartella attuale (ti mostra i file prima di caricarli) |
| `Spazio G l` | **collega** la cartella a un repository che esiste già |
| `Spazio G c` | **scarica** uno dei tuoi repository in Progetti informatici, nella cartella del suo linguaggio (quello indicato da GitHub è il primo della lista) |
| `Spazio G p` | **crea una pull request** |
| `Spazio G P` | vedi le pull request |
| `Spazio G i` | vedi le issue |
| `Spazio G o` | apri il file su GitHub nel browser |

### Esempio: un progetto nuovo su GitHub
1. Apri il progetto: `Spazio f p` e scegli il progetto (oppure crealo con `Spazio f N`).
2. `Spazio G r` → conferma il nome → scegli Privato o Pubblico → controlla l'elenco dei file e premi `s`.
3. Lavora sui file. Quando hai finito: `Spazio g c` (scrivi cosa hai fatto) e poi `Spazio g p`.

### Esempio: una pull request
1. `Spazio g n` → nome del branch (es. `nuovo-menu`).
2. Modifica i file, poi `Spazio g c` per il commit.
3. `Spazio G p` → titolo → descrizione. Il branch viene inviato e la pull request creata.

## Note di Obsidian

Neovim conosce il tuo vault (`~/Documenti/Obsidian Vault`), da qualunque cartella lo apri.
I file Markdown si vedono formattati (titoli, tabelle, elenchi); la riga su cui stai scrivendo torna testo normale.

| Tasti | Cosa fa |
|---|---|
| `Spazio n f` | trova una nota per nome |
| `Spazio n s` | cerca un testo dentro tutte le note |
| `Spazio n n` | nuova nota (va in `Inbox`, il titolo diventa il nome del file) |
| `Spazio n b` | quali note collegano a questa |
| `Spazio n o` | apri la nota nell'app Obsidian |
| `Invio` su un `[[collegamento]]` | apre la nota collegata |

Scrivendo `[[` compaiono i suggerimenti con i nomi delle note. Le proprietà in cima alle note non vengono mai modificate.

## Terminale

| Tasti | Cosa fa |
|---|---|
| `` Ctrl+` `` o `Spazio t t` | apri o chiudi il terminale in basso |
| `Spazio t f` | terminale fluttuante |

## Opzioni

| Tasti | Cosa fa |
|---|---|
| `Spazio o t` | cambia tema |
| `Spazio o w` | a capo automatico |
| `Spazio o s` | controllo ortografico (italiano e inglese) |
| `Spazio o k` | tasti WASD (stile Minecraft) sì/no |
| `Spazio o z` | modalità concentrazione (solo il codice) |
| `Spazio o p` | plugin: aggiornali con `U` |
| `Spazio o m` | strumenti dei linguaggi (Mason) |
| `Spazio o h` | controllo di salute: verifica che tutto funzioni |

## Funzioni utili che forse non conosci

- **Annulla infinito**: puoi annullare anche dopo aver chiuso e riaperto un file. Con `Spazio s u` vedi tutta la storia delle modifiche.
- **Cerca e sostituisci con anteprima**: `:%s/vecchio/nuovo/g` mostra il risultato mentre scrivi.
- **Il file si riapre dove l'avevi lasciato.**
- **Ricarica automatica**: se Claude o Git cambiano un file, l'editor lo aggiorna da solo.
- **Le altre occorrenze** della parola sotto il cursore vengono evidenziate.
- **Corso interattivo**: `Spazio h` apre il Tutor di Vim (30 minuti, in inglese). È il modo migliore per imparare i movimenti.
- `Spazio k` cerca tra **tutte** le scorciatoie, anche quelle di Neovim.

## Dove sono le impostazioni

Sono tutte nella cartella `~/.config/nvim` (le apri con `Spazio f c`):

- `lua/config/tasti.lua`: le scorciatoie e il menu;
- `lua/config/opzioni.lua`: le impostazioni;
- `lua/config/progetti.lua`: i progetti e i file organizzati per linguaggio;
- `lua/plugins/`: i plugin, divisi per argomento.

Dal terminale puoi scrivere `vim`, `vi` o `nvim`: si apre sempre Neovim.
