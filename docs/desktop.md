# Desktop e strumenti

Hyprland gestisce finestre, workspace e monitor. Waybar è insieme telemetria e punto di accesso. I moduli della barra producono JSON e tengono separati acquisizione, presentazione e azioni.

| Strumento | Che cosa fa | Dettaglio |
|---|---|---|
| Minimizzazione | `SUPER+O` accantona la finestra sotto il cursore | Salva workspace, monitor e modalità, un demone li ripristina |
| `zen4-ram` | Monitor RAM GTK | PSS, RSS, swap, ZRAM e PSI. Nessuna scansione a finestra chiusa |
| `zen4-disco` | Analisi dello spazio in Rofi | Esclude cloud, snapshot e mount esterni |
| Misuratore di rete | Velocità RX/TX | Boot ID, tempo monotono, lock e scrittura atomica |
| Manager Bluetooth | Menu, stato e abbinamento | Un dispositivo senza nome resta non identificato |
| ClipForge | Traduzione e analisi del testo selezionato | `SUPER+B`, modelli locali con Ollama |
| Stato Ollama | off, idle, working | Tick CPU e connessioni API, non solo presenza del processo |
| Notification Hub | Notifiche web e di sistema | Estensione Chrome, host nativo in C, SQLite |
| Gentoo Calendar | Mese, note e promemoria | SQLite, dal clic sull'orologio |
| START | Blocco, standby, uscita, riavvio, arresto | Interfaccia e azioni separate |

## Perché `df` dice 63 e Waybar 62

Hanno ragione entrambi. Waybar divide lo spazio usato per la capacità totale e tronca. `df` divide per usato più disponibile e arrotonda per eccesso.
