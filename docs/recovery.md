# Backup and recovery

## Layers

| Layer | Tool | Protects against | Limitation |
|---|---|---|---|
| Local | Btrfs snapshots | Mistakes and failed updates | Stored on the same disk |
| Configuration | Git | Unwanted or unexplained changes | Covers selected files only |
| Databases | Native exports | Inconsistent copies of live data | Each engine has its own point in time |
| Off-site | Restic over rclone | Loss of the machine | Selective, not a disk image |

Synchronised folders are not counted as a backup, because deletions propagate.

## Scope

The off-site backup covers sixteen selected paths, including boot files, system configuration, local tools, kernel modules, the Module Vault, package metadata, desktop configuration and database exports.

It does not include full disk images, the complete home directory, the binary package cache or the large kernel archive. These need an independent physical copy.

## Database kits

Every cycle produces five exports:

- two PostgreSQL dumps, host and container
- two Redis snapshots, host and container
- one SQLite backup of the calendar

Files are written to a `.partial` directory. The directory becomes a valid kit only after readability, integrity and SHA-256 checks succeed. The fourteen most recent valid kits are retained, together with one protected set.

## Scheduling

| Frequency | Task |
|---|---|
| Every 30 minutes | Check whether the daily backup is due, and catch up if the machine was off |
| Hourly | Run remote maintenance when required |
| Hourly | Refresh the quota reading if it is old or unreadable |
| Daily | Rotate logs and verify local exports |
| Every 30 seconds | Waybar reads the published status |

## Status

| State | Condition |
|---|---|
| `SAFE` | Success within 48 hours, recent quota reading, at least 2 GiB free |
| `WARN` | Less than 2 GiB free, reading older than 8 hours, or inconsistent state |
| `FULL` | Less than 1 GiB free |
| `SYNC` | Restic is running |
| `FAIL` / `OLD` | Failed attempt, or last success too long ago |
| `WAIT` / `N/A` | Pending or unreadable |

The status does not currently include the outcome of restore tests. Adding it is on the roadmap.

## Restore evidence

| Test | Result |
|---|---|
| Repository checks | Four snapshots without structural errors |
| Large restore | 42,564 files recovered to a separate location |
| Selective restore | Six out of six files recovered |
| Configuration bundle | Cloned, with control files compared byte for byte |

## What is not proven

- A complete rebuild on an empty disk.
- Import of the PostgreSQL and Redis exports into isolated instances.
- Recovery time and recovery point objectives. None are claimed until they have been measured.
