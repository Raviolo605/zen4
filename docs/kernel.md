# Kernel e driver

## Criterio

La selezione parte dai dispositivi osservati e dai carichi reali, non dalla ricerca del numero minimo di moduli. Btrfs, NVMe e devtmpfs sono integrati perché servono all'avvio.

| Classe | Dove si trova | Uso |
|---|---|---|
| Built-in | Immagine del kernel | Avvio e funzioni essenziali |
| HOT, 193 moduli | Albero della release | Caricamento ordinario |
| COLD, 65 moduli | Module Vault | Promozione controllata |

## Promuovere un modulo COLD

1. Identificare il modalias della periferica.
2. Verificare release esatta, ABI e dipendenze.
3. Controllare hash e firma.
4. Installare il modulo e rigenerare gli indici.
5. Provare la periferica e aggiornare i manifesti.

## Firma

Il kernel impone la firma dei moduli:

```
CONFIG_MODULE_SIG=y
CONFIG_MODULE_SIG_FORCE=y
CONFIG_MODULE_SIG_ALL=y
CONFIG_MODULE_SIG_SHA512=y
```

La firma dice chi ha autorizzato un modulo. Non dice che il codice sia privo di errori, né che l'ABI sia compatibile.

## Frozen Build Kit

Sorgenti, patch, configurazione, header, `Module.symvers`, `System.map`, `vmlinux` e toolchain sono conservati insieme. È ciò che ha permesso di ricompilare mesi dopo il solo modulo Bluetooth. Il kit e le chiavi private non sono in questo repository.

## MediaTek MT7902

| Funzione | Bus | Driver |
|---|---|---|
| Wi-Fi | PCIe `14c3:7902` | `mt7902e`, fuori albero |
| Bluetooth | USB `0e8d:7902` | `btusb` e `btmtk` modificato |

In una prova a 2,4 GHz con audio A2DP attivo la perdita di pacchetti Wi-Fi è arrivata al 100%. Con il Wi-Fi a 5 GHz è stata nulla nei campioni effettuati. È una mitigazione osservata, non una correzione del firmware.

## Benchmark

Sysbench CPU, limite primi 40.000.

| Test | Distribuzione, maggio | FINAL, agosto (media) | Differenza |
|---|---|---|---|
| 1 thread, eventi/s | 838,23 | 804,01 | -4,08% |
| 16 thread, eventi/s | 7.003,17 | 6.581,69 | -6,02% |

Non è un confronto A/B controllato: profili e carichi erano diversi.
