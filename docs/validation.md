# Validation

## Result classes

| Class | Meaning |
|---|---|
| Pass | An explicit criterion was met and the output was kept |
| Fail | The observed result contradicts the criterion |
| Warn | Degraded condition or incomplete evidence |
| Not tested | No evidence. Never treated as a pass |

A valid syntax check is not a functional test. A started service is not proof that its endpoint responds.

## Completed

- [x] Kernel boot and three suspend and resume cycles in August
- [x] Cryptographic verification of 193 active modules
- [x] Wi-Fi operation and USB failover in both directions
- [x] Bluetooth audio playback with a phone
- [x] Display modes confirmed after the December update
- [x] Large system update, with kernel, initramfs, firmware and custom module compared by hash
- [x] Large and selective restore from the off-site repository

## Open

- [ ] Full rebuild on an empty disk, with the elapsed time recorded
- [ ] PostgreSQL and Redis import into isolated instances, including row counts
- [ ] Automatic restore of one file after every backup, linked to `SAFE`
- [ ] Ethernet failover with a live link
- [ ] Bluetooth reconnection for every supported device after a long idle period
- [ ] Desktop session behaviour after extended standby
- [ ] Repeat of the July memory test: `memtester` passed, while `stress-ng` ended with exit code 3 and the cause was not isolated

## Acceptance sequence for a release

1. **Identity.** Confirm the running kernel, root filesystem and boot artefacts.
2. **Isolation.** Test each subsystem on its own.
3. **Workflows.** Exercise daily use, including network, display and audio transitions.
4. **Recovery.** Restore data to a separate location without touching the originals.

Each result is recorded with its date and version. Earlier results are kept, not overwritten.
