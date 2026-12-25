# Kernel and drivers

## Selection policy

The configuration starts from detected devices, required subsystems and real workloads. Reducing the module count is a result, not the goal.

| Kconfig state | Options |
|---|---:|
| Built in | 2,224 |
| Modular | 257 |
| Disabled | 3,751 |

One additional out-of-tree Wi-Fi module brings the total to 258 module files. Kconfig options and module files are different quantities and should not be compared directly.

| Build | Modules | Initramfs |
|---|---:|---:|
| V1 | 4,910 | 129 MiB |
| V2A | 4,051 | 123 MiB |
| Current | 193 HOT + 65 COLD | 12 MiB |

The current kernel was built in 11 minutes and 23 seconds on the reference machine.

## HOT and COLD modules

HOT modules live in the regular release tree and cover graphics, networking, audio, USB, virtualisation, ZRAM and FUSE. Being HOT does not mean being loaded: use `lsmod` to see what is resident.

COLD modules are stored in the Module Vault, outside the indexes used for automatic loading. They consume no memory and are invisible to the module loader.

### Promoting a COLD module

1. Identify the device modalias.
2. Confirm the exact kernel release, ABI and dependencies.
3. Verify the hash and the signature.
4. Install the module and regenerate the dependency indexes.
5. Test the device and update the manifests.

## Module signing

```text
CONFIG_MODULE_SIG=y
CONFIG_MODULE_SIG_FORCE=y
CONFIG_MODULE_SIG_ALL=y
CONFIG_MODULE_SIG_SHA512=y
```

| Check | Question it answers |
|---|---|
| SHA-256 | Are these the expected bytes? |
| Signature | Was this module authorised with a trusted key? |
| ABI | Does it match the running kernel? |
| Functional test | Does the device actually work? |

No single check replaces the others. A correctly signed module can still be incompatible or defective.

## Frozen Build Kit

The kit preserves the complete context needed to rebuild a module for the running kernel:

- sources and patches
- configuration and generated headers
- `Module.symvers`, `System.map` and `vmlinux`
- compiler and `pahole` versions
- certificate, manifest and checksums

It was used in December to rebuild `btmtk` alone, four months after the kernel itself. The kit and the private signing key are not part of this repository.

## MediaTek MT7902

| Function | Bus | Driver | Firmware |
|---|---|---|---|
| Wi-Fi | PCIe `14c3:7902` | `mt7902e` | `WIFI_RAM_CODE_MT7902_1.bin`, `WIFI_MT7902_patch_mcu_1_1_hdr.bin` |
| Bluetooth | USB `0e8d:7902` | `btusb`, patched `btmtk` | `BT_RAM_CODE_MT7902_1_1_hdr.bin` |

### Symptom

`btusb` enumerated the controller, but `btmtk` stopped with:

```text
Unsupported hardware variant (00007902)
```

### Repair

1. Recover the original build context.
2. Add recognition of variant `0x7902` in `btmtk.c`.
3. Declare the firmware with `MODULE_FIRMWARE`.
4. Rebuild only the affected module.
5. Sign it, install it under `updates/zen4` and refresh the indexes.
6. Compare hashes to confirm that the intended module is the one selected.

An out-of-tree module sets the kernel taint flag `O`. This is expected and does not indicate a crash or an invalid signature.

## CPU and scheduling

The machine uses AMD P-State in active mode with the `powersave` governor and the `balance_performance` energy preference. In this mode the governor still allows dynamic frequency changes. A temporary switch to `performance` produced no perceptible benefit and was reverted.
