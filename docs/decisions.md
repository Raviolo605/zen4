# Design decisions

Each choice preserves a property and accepts a cost. A decision is reviewed when its condition is met, not on a fixed schedule.

| Decision | Benefit | Cost | Review when |
|---|---|---|---|
| Gentoo and Portage | Granular control over builds and dependencies | Build time and maintenance | Maintenance conflicts with daily use |
| OpenRC | Explicit, modular services | More integration work | A required dependency cannot be resolved |
| Specialised kernel | Controlled components and selective repair | Responsibility for future hardware | A relevant vulnerability or incompatibility appears |
| Enforced module signing | Integrity at the module loader | Key custody and build context | The kernel baseline changes |
| Module Vault | Support available without exposure | Manual promotion | A device needs a COLD module regularly |
| Btrfs | Snapshots and compression | Complex space accounting | Space or snapshot management becomes unreliable |
| ZRAM | Less swap traffic to storage | CPU time and physical memory | Sustained memory pressure is measured |
| Hyprland and Waybar | A workflow built around real use | Upstream configuration changes | An update breaks required behaviour |
| Layered backup | Different failures have different answers | Quota, credentials and restore work | A restore test fails |
| AI-assisted development | Faster implementation and diagnosis | Every result needs verification | Changes become irreversible or untested |

## Freezing the kernel

A frozen kernel provides a stable ABI for drivers and repairs. It is not a reason to postpone security fixes. A relevant vulnerability requires a new baseline, built and validated in the same way as the current one.

## Reproducibility

Several properties are often confused:

| Level | What it requires |
|---|---|
| Same package list | Selected packages and profile |
| Same configuration | Versioned files and service roles |
| Same binaries | Fixed repository revisions, sources, flags and toolchain |
| Same behaviour | Acceptance tests on a rebuilt machine |

ZEN4 has solid foundations at each level, but the last one has not been demonstrated yet.
