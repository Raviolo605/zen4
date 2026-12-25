# Recovery

| Livello | Strumento | Protegge da | Limite |
|---|---|---|---|
| Locale | Snapshot Btrfs | Errori e aggiornamenti sbagliati | Sta sullo stesso disco |
| Configurazioni | Git | Modifiche da confrontare o annullare | Copre solo i file scelti |
| Database | Export dedicati | Copie incoerenti | Ogni motore ha il suo istante |
| Remoto | Restic con rclone | Guasto della macchina | Backup selettivo |

## Database come transazione

Due export PostgreSQL, due Redis e uno SQLite vengono scritti in una cartella `.partial`. La cartella diventa un kit valido solo dopo i controlli su hash e integrità.

## Stati nella barra

| Stato | Condizione |
|---|---|
| `SAFE` | Successo entro 48 ore, misura recente, almeno 2 GiB liberi |
| `WARN` | Meno di 2 GiB, misura vecchia o incoerenza |
| `FULL` | Meno di 1 GiB |
| `SYNC` | Operazione in corso |
| `FAIL`, `OLD` | Tentativo fallito o ultimo successo troppo vecchio |

## Prove fatte

- 42.564 file ripristinati in un'area separata.
- Prova selettiva superata per sei file su sei.
- Bundle Git clonato e file di controllo confrontati byte per byte.

`SAFE` indica che il backup è fresco e c'è spazio. Non dimostra che la macchina si ricostruisca da un disco vuoto.
