# ZEN4

**A hardware-tailored Gentoo workstation: a specialised kernel, a purpose-built Wayland desktop, first-class telemetry and backups that have actually been restored.**

![Gentoo](https://img.shields.io/badge/Gentoo-amd64-54487A?logo=gentoo&logoColor=white)
![Init](https://img.shields.io/badge/init-OpenRC-4A7A9C)
![Kernel](https://img.shields.io/badge/kernel-6.18.41--gentoo--zen4--final-2F4858)
![Desktop](https://img.shields.io/badge/desktop-Hyprland%20%2F%20Wayland-2A9D8F)

ZEN4 is a personal workstation engineered as a system rather than assembled as a collection of settings. Every layer, from the driver of a single radio chip to the icon that reports backup health, was chosen, documented and tested on one specific machine.

> **Project status.** This repository currently contains the design documentation and a collection script. The scripts and configuration files that run on the machine are not included yet. They will be checked for secrets and published in stages. See [Roadmap](#roadmap).

---

## Contents

- [Highlights](#highlights)
- [System at a glance](#system-at-a-glance)
- [Architecture](#architecture)
- [Kernel](#kernel)
- [MediaTek MT7902 support](#mediatek-mt7902-support)
- [Desktop](#desktop)
- [Observability](#observability)
- [Applications](#applications)
- [Networking](#networking)
- [Memory and storage](#memory-and-storage)
- [Backup and recovery](#backup-and-recovery)
- [Security model](#security-model)
- [Performance](#performance)
- [Validation status](#validation-status)
- [Design principles](#design-principles)
- [Repository layout](#repository-layout)
- [Using this repository](#using-this-repository)
- [How it was built](#how-it-was-built)
- [Roadmap](#roadmap)
- [FAQ](#faq)
- [License](#license)

---

## Highlights

| | What it does | Why it matters |
|---|---|---|
| **Repaired Bluetooth driver** | Adds MT7902 recognition to `btmtk.c`, then rebuilds and signs that single module | The controller was visible on the bus but rejected as an unsupported hardware variant |
| **Module Vault** | Keeps 193 modules active and 65 more outside the live tree | Hardware support stays available without being exposed by default |
| **Frozen Build Kit** | Preserves sources, headers, symbols, configuration and toolchain together | One module can be rebuilt months later against the exact running kernel |
| **Status that expires** | Reports `SAFE` only when the backup is recent, space is sufficient and the reading is fresh | A green icon cannot stay green after the backend has stopped working |
| **Context-aware minimise** | `SUPER+O` stores workspace, monitor and layout mode, and a daemon restores them | A tiling compositor gains a true minimise and restore |
| **Honest memory accounting** | Reports PSS and pressure stall information, not only RSS | Shared pages are divided between processes instead of being counted repeatedly |
| **Transactional database kits** | Promotes a backup set only after every export and integrity check succeeds | A partial backup can never be mistaken for a complete one |

---

## System at a glance

| Layer | Choice |
|---|---|
| Distribution | Gentoo Linux, amd64 |
| Init | OpenRC |
| Kernel | `6.18.41-gentoo-zen4-final`, enforced module signing |
| Boot | UEFI, GRUB, Dracut |
| Filesystem | Btrfs with zstd compression and snapshots |
| Swap | ZRAM, 8 GiB logical, zstd |
| Desktop | Hyprland, Waybar, Rofi, Mako, Thunar |
| Audio | PipeWire, WirePlumber |
| Services | PostgreSQL 18, Redis, Docker, libvirt/KVM, Ollama |
| Backup | Btrfs snapshots, Git, native database exports, Restic over rclone |
| Reference machine | Ryzen 7 8845HS, Radeon 780M, 32 GB DDR5, NVMe |

---

## Architecture

```mermaid
flowchart BT
    HW["Hardware: Zen 4, RDNA 3, NVMe, MediaTek"]
    BOOT["UEFI, GRUB, Dracut, ZEN4 kernel"]
    BASE["Gentoo, Portage, OpenRC, Btrfs, ZRAM"]
    SVC["D-Bus, NetworkManager, BlueZ, PipeWire, data services"]
    DESK["Hyprland, Waybar, Rofi, GTK, Thunar"]
    APP["Development, analysis, local AI, personal applications"]
    REC["Recovery: snapshots, Git, exports, Restic"]
    HW --> BOOT --> BASE --> SVC --> DESK --> APP
    REC -.-> BOOT
    REC -.-> BASE
    REC -.-> SVC
    REC -.-> DESK
```

The system is organised around three planes:

- **Data plane.** Does the actual work: computation, I/O, rendering, packets.
- **Control plane.** Configures and coordinates it: Portage, OpenRC, NetworkManager, Hyprland and the project scripts.
- **Observability and recovery plane.** Measures state, preserves copies and makes failures diagnosable.

System services do not depend on the graphical session. Databases, networking and backups keep running whether or not a desktop is logged in.

---

## Kernel

The kernel is specialised from observed hardware and real workloads, not from a target module count. Btrfs, NVMe and devtmpfs are built in because they are needed to boot.

| Artefact | First custom kernel | Current kernel | Change |
|---|---:|---:|---:|
| Module files | 4,910 | 258 | -94.7% |
| Initramfs | 129 MiB | 12 MiB | -90.7% |
| Kernel image | 22 MiB | 19 MiB | -13.6% |

These figures describe specialisation and maintenance surface. They are **not** a speed claim: see [Performance](#performance).

Modules are divided into three classes:

| Class | Location | Behaviour |
|---|---|---|
| Built-in | Kernel image | Always available |
| HOT (193) | Live module tree | Loaded normally on demand |
| COLD (65) | Module Vault | Promoted only after ABI, dependency, hash and signature checks |

Full details, including the promotion procedure and the build kit, are in [docs/kernel.md](docs/kernel.md).

---

## MediaTek MT7902 support

The MT7902 exposes two independent functions, each with its own driver path.

| Function | Bus | Driver |
|---|---|---|
| Wi-Fi | PCIe `14c3:7902` | `mt7902e`, out of tree |
| Bluetooth | USB `0e8d:7902` | `btusb` with a patched `btmtk` |

Bluetooth initially failed with `Unsupported hardware variant (00007902)`. The repair adds recognition of the device, declares the required firmware, rebuilds only `btmtk` from the preserved build context and signs it with the original kernel key.

The two radios also interfere with each other. In one controlled run on 2.4 GHz with A2DP audio playing, Wi-Fi packet loss reached 100%. On 5 GHz, the sampled loss was zero. This is recorded as an observed mitigation, not as a firmware fix.

---

## Desktop

Hyprland manages windows, workspaces and outputs. Waybar acts as both a telemetry surface and a control panel. Every custom module separates data collection, presentation and user actions, and communicates through JSON.

| Component | Purpose |
|---|---|
| Minimise and restore | `SUPER+O` stores the window under the cursor. A taskbar click returns it to its workspace, monitor and layout mode |
| START menu | Lock, standby, log out, restart and shut down, with interface and privileged actions kept separate |
| Bluetooth manager | Classic and BLE discovery, pairing agent and device status. An unnamed device stays unidentified rather than being guessed |
| ClipForge | `SUPER+B` translates or explains the current selection using local models |
| Dark file manager | `SUPER+T` opens Thunar with a consistent GTK environment |

Responsiveness was tuned end to end. Moving one display from 75 to 120 Hz and shortening window animations from 479 to 280 ms made the desktop feel faster without changing the kernel.

See [docs/desktop.md](docs/desktop.md).

---

## Observability

| Tool | Design detail |
|---|---|
| Memory monitor | GTK panel with a 60-second history, PSS and RSS ranking, swap, ZRAM and pressure stall information. No process scanning while closed |
| Disk monitor | Rofi browser with hard-link deduplication. Excludes cloud mounts, snapshots and foreign filesystems |
| Network meter | Uses boot ID, interface identity and monotonic time. File locking and atomic writes keep concurrent readers consistent |
| Ollama indicator | Distinguishes *stopped*, *idle* and *working* from CPU ticks and API connections |
| Recovery status | Classifies backup age, remote quota and reading freshness |

One rule applies throughout: **unknown is not zero.** When a value cannot be read, the interface says so.

---

## Applications

These projects run on the workstation but are not part of this repository.

| Application | Summary |
|---|---|
| Notification Hub | Chrome extension, native C host and daemon with SQLite storage and D-Bus integration |
| Gentoo Calendar | Month view, notes and reminders opened from the Waybar clock |
| Convexity Lab | Option repricing laboratory: React front end, Node/Express API and a C numerical engine |
| IdeaBot | Research pipeline that keeps evidence and inference apart and records why ideas are rejected |
| LARA | Slack-connected assistant with several model providers and a local fallback |

Convexity Lab and IdeaBot are research tools. They produce hypotheses and theoretical values, not investment advice.

---

## Networking

| Link | Autoconnect priority | Route metric |
|---|---:|---:|
| Ethernet | 100 | 10 |
| USB tethering | 80 | 50 |
| Wi-Fi | 40 | 200 |

Autoconnect priority selects which profiles start. The route metric decides which path carries traffic. Failover between USB and Wi-Fi has been tested in both directions; Ethernet transitions have not.

See [docs/networking.md](docs/networking.md).

---

## Memory and storage

- **Compressed swap.** An 8 GiB ZRAM device with zstd absorbs pressure before storage is involved. It is not additional physical memory.
- **Btrfs options.** `noatime`, `compress=zstd:3`, `discard=async` and `space_cache=v2`.
- **Snapshots.** Protect against local mistakes and failed updates. They share the same disk and are never treated as a backup.
- **Accounting.** `df` and Waybar can legitimately differ by one percentage point, because they use different denominators and rounding. The reasoning is documented in [docs/desktop.md](docs/desktop.md#why-df-reports-63-and-waybar-62).

---

## Backup and recovery

```mermaid
flowchart LR
    A[Running system] --> B[Local Btrfs snapshots]
    A --> C[Configuration in Git]
    A --> D[Native database exports]
    C --> E[Encrypted Restic repository]
    D --> E
    E --> F[Restore to a separate location]
    F --> G[Compare and verify]
```

| State | Condition |
|---|---|
| `SAFE` | Successful backup within 48 hours, recent quota reading, at least 2 GiB free |
| `WARN` | Less than 2 GiB free, stale reading or inconsistent state |
| `FULL` | Less than 1 GiB free |
| `SYNC` | Operation in progress |
| `FAIL` / `OLD` | Failed attempt, or last success too long ago |

Evidence collected so far:

- 42,564 files restored to a separate location.
- Six out of six files recovered in a selective restore test.
- Configuration bundle cloned, with control files compared byte for byte.

`SAFE` means that the backup is recent and there is room for the next one. It does **not** mean that the machine has been rebuilt from an empty disk. That test is still open.

See [docs/recovery.md](docs/recovery.md).

---

## Security model

| Control | Implementation |
|---|---|
| Kernel modules | Signature enforcement with SHA-512 |
| Kernel information | Restricted pointers and kernel log, restricted `ptrace`, no unprivileged BPF |
| Filesystem | Protected hard links, symbolic links, FIFOs and regular files in shared directories |
| Network | nftables with a default-drop input policy, container databases published on loopback only |
| Off-site data | Encrypted locally by Restic before upload |
| Repository | No passwords, tokens or private keys |

A valid signature proves who authorised a module. It does not prove that the code is free of defects or compatible with the kernel ABI. These controls are layered measures, not a claim of a complete chain of trust from firmware to applications.

---

## Performance

Sysbench CPU, prime limit 40,000:

| Test | Distribution kernel (May) | Current kernel (August, mean of three) | Difference |
|---|---:|---:|---:|
| 1 thread, events/s | 838.23 | 804.01 | -4.08% |
| 16 threads, events/s | 7,003.17 | 6,581.69 | -6.02% |

The specialised kernel shows **no CPU throughput gain** in these runs. They are not a controlled A/B test, since userspace and workload differed, and they are published because selecting only favourable numbers would be misleading.

With Docker, PostgreSQL, Redis and Ollama started, a light session in December used about 2.4 GiB of RAM and left about 26 GiB available.

---

## Validation status

| Area | Status | Notes |
|---|:---:|---|
| Kernel boot and module signing | Verified | 193 active modules checked cryptographically in August |
| Wi-Fi on MT7902 | Verified | Best results on 5 GHz |
| Bluetooth on MT7902 | Partial | Audio works with a phone; one speaker reconnects intermittently |
| USB and Wi-Fi failover | Verified | Both directions |
| Ethernet failover | Open | Not yet exercised with a live link |
| Major system update | Verified | December update completed after interruptions; critical artefacts checked by hash |
| Selective restore | Verified | See [Backup and recovery](#backup-and-recovery) |
| Database import from backup | Open | Exports exist; isolated import not yet tested |
| Full rebuild on an empty disk | Open | Highest-value remaining test |

The complete checklist is in [docs/validation.md](docs/validation.md).

---

## Design principles

1. **Measure before changing.** A percentage or a feeling is not a diagnosis.
2. **Prefer the smallest repair.** Rebuild one module, not the whole kernel.
3. **Never present stale data as current.** Status must carry an age.
4. **Distinguish presence from function.** An installed service may be stopped, and a connected device may not play audio.
5. **Keep failures on record.** Negative results stay in the documentation.
6. **Make complexity earn its place.** It is justified only when it reduces daily effort, protects data or solves a real need.

The trade-offs behind the main choices are explained in [docs/decisions.md](docs/decisions.md).

---

## Repository layout

```text
.
├── README.md
├── docs/
│   ├── decisions.md     Architectural choices and their costs
│   ├── desktop.md       Desktop, telemetry and tools
│   ├── kernel.md        Kernel, modules, signing and MT7902
│   ├── networking.md    Priorities, failover and radio coexistence
│   ├── recovery.md      Backup layers, states and restore evidence
│   └── validation.md    What is proven and what is not
└── scripts/
    └── collect.sh       Copies selected files from the live machine
```

---

## Using this repository

ZEN4 is a reference, not an installer. Paths, device identifiers and module choices match one machine.

To read the design, start with [docs/kernel.md](docs/kernel.md) or [docs/recovery.md](docs/recovery.md).

On the workstation itself, `collect.sh` gathers the scripts and configuration files that are candidates for publication:

```bash
git clone https://github.com/Raviolo605/zen4
cd zen4
bash scripts/collect.sh
```

The script never modifies the originals. It refuses to copy files that appear to contain credentials and reports the line numbers without printing the values. Pattern matching cannot detect every secret, so always review the result before committing.

---

## How it was built

The code was produced with AI assistance. The owner defined the goals, selected the compromises, ran the commands and accepted or rejected each result on the real machine.

Work on the system started in May 2026. The current kernel was completed in August, display responsiveness was tuned in October, and the recovery system, radio support and telemetry were completed in December.

---

## Roadmap

- [ ] Publish the reviewed Waybar, Bluetooth, ClipForge and monitoring scripts
- [ ] Publish the `btmtk` patch and the kernel configuration
- [ ] Restore one file automatically after every backup and include the result in `SAFE`
- [ ] Import PostgreSQL and Redis exports into isolated instances
- [ ] Rebuild the system on an empty disk and record the time required
- [ ] Describe each release in a versioned manifest

---

## FAQ

**Can I install this on my computer?**
Not directly. The kernel and several scripts assume specific hardware. The documentation and design patterns are the reusable part.

**Is the custom kernel faster?**
Not in the CPU benchmarks collected so far. Its value is control: fewer components, enforced signatures and selective repair.

**Why Gentoo rather than a declarative distribution?**
Gentoo offers fine control over how packages are built and allows the kernel to evolve independently from userspace. The cost is that full reproducibility has to be engineered and proven separately.

**Will this patch work for my MT7902?**
It targets the identifiers listed above. Other firmware or hardware revisions have not been tested.

---

## License

No license has been selected yet, so default copyright applies to this repository. Any patch derived from the Linux kernel will be published under the kernel's own license, GPL-2.0.
