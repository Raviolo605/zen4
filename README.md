# ZEN4

Una workstation Gentoo personale, costruita su misura: kernel specializzato, desktop Hyprland con strumenti propri, telemetria nella barra e ripristini provati.

Il codice è stato prodotto con l'assistenza dell'AI. Obiettivi, scelte, compromessi e collaudi sulla macchina reale sono del proprietario.

| Livello | Scelta |
|---|---|
| Sistema | Gentoo Linux amd64, OpenRC |
| Kernel | `6.18.41-gentoo-zen4-final` |
| Desktop | Hyprland, Wayland, Waybar, Rofi |
| Storage | Btrfs con snapshot |
| Recovery | Snapshot, Git, export dei database, Restic |

## Che cosa ha di particolare

- **Bluetooth MT7902 riparato.** Il chip veniva rifiutato dal driver. Riconoscimento aggiunto in `btmtk.c`, ricompilato il solo modulo e firmato con la chiave del kernel.
- **Module Vault.** 193 moduli attivi e 65 tenuti fuori dall'albero, da promuovere solo dopo aver controllato ABI, hash e firma.
- **Un verde che scade.** Lo stato `SAFE` richiede un backup recente, spazio sufficiente e una misura fresca.
- **Minimizzazione con memoria.** `SUPER+O` accantona la finestra sotto il cursore. Il clic sulla taskbar la riporta su workspace, monitor e modalità di partenza.
- **Monitor RAM con PSS e PSI.** Le pagine condivise vengono ripartite tra i processi, non contate più volte.
- **ClipForge.** Svuota gli appunti, copia il testo selezionato e solo dopo apre il menu, così non elabora contenuti vecchi.

## Misure

| | Kernel V1 | Kernel FINAL |
|---|---|---|
| Moduli | 4.910 | 258 |
| Initramfs | 129 MiB | 12 MiB |
| Immagine | 22 MiB | 19 MiB |

La riduzione riguarda controllo e manutenzione, non la velocità: nei test CPU il kernel FINAL non mostra un guadagno rispetto a quello di distribuzione. I dettagli sono in [docs/kernel.md](docs/kernel.md).

## Struttura

```
docs/      come è fatto il sistema e perché
scripts/   raccolta dei file dalla macchina reale
```

## Documentazione

- [Kernel e driver](docs/kernel.md)
- [Desktop e strumenti](docs/desktop.md)
- [Recovery](docs/recovery.md)
- [Che cosa resta da provare](docs/da-provare.md)

## Avvertenza

È una configurazione cucita su una macchina precisa. Va bene come riferimento, non come installer. Password, chiavi private e token non fanno parte di questo repository.
