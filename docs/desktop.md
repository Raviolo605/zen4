# Desktop, telemetry and tools

## Structure

| Layer | Component |
|---|---|
| Compositor | Hyprland |
| Bar and taskbar | Waybar |
| Menus | Rofi |
| Notifications | Mako |
| Idle, lock and wallpaper | Hypridle, Hyprlock, mpvpaper, swaybg |
| File manager | Thunar |

Waybar modules are adapters. Each one reads a source, validates it and returns JSON with text, tooltip and state. The bar never needs elevated privileges: privileged helpers publish a readable status file instead.

## Minimise and restore

Hyprland does not provide a conventional minimise action. ZEN4 implements it as a small state machine:

1. `SUPER+O` selects the window under the cursor, or the active window if there is none.
2. The window address, workspace, monitor and layout mode are saved as JSON.
3. The window moves to a personal special workspace.
4. A click in the taskbar triggers a daemon that restores the saved context.
5. The stored record is removed.

## Memory monitor

- Global counters refresh about once per second, and processes every two seconds in a worker thread.
- The graph covers the last 60 seconds.
- Processes can be viewed individually or grouped by executable.
- Ranking can use PSS or RSS.
- If PSS cannot be read for part of a group, the group value is reported as unavailable.

RSS counts every resident page in full, including shared ones. PSS divides shared pages between the processes that use them, which makes multi-process applications such as browsers readable.

## Disk monitor

- Lists directories, the largest files and known Gentoo and application caches.
- Uses allocated blocks rather than apparent file size.
- Counts each hard-linked file once.
- Skips cloud mounts, overlay filesystems, snapshots and the separate boot partition.
- Locates files. It never deletes them.

### Why `df` reports 63% and Waybar 62%

Both are correct.

| Tool | Formula | Rounding | Result |
|---|---|---|---:|
| Waybar | used / total | Truncated | 62% |
| `df` | used / (used + available) | Rounded up | 63% |

## Network meter

Rates are derived from interface counters:

```text
rate = 8 × (bytes₂ − bytes₁) / (t₂ − t₁)
```

A sample is discarded when the interface, the boot ID or the direction of the counter changes. Time is monotonic, so clock adjustments cannot create false peaks. A lock and atomic file replacement keep several Waybar modules from corrupting each other's readings. Eight concurrent requests were tested.

## Bluetooth manager

The manager combines a Rofi menu, a D-Bus pairing agent and a Waybar status module. It treats discovery, pairing, connection and audio profile as separate states, because a connected device is not necessarily a usable audio output.

## ClipForge

1. Clear the clipboard.
2. Copy the current selection from the active window.
3. Capture and normalise the text encoding.
4. Open the action menu.
5. Send the text to a local model through Ollama and present the result.

Copying before the menu opens is deliberate. It prevents the tool from processing text left over from an earlier copy.

## Ollama indicator

| State | Evidence |
|---|---|
| Off | No process |
| Idle | Process present without measurable work |
| Working | CPU activity or an active API request |

A model loaded in memory is not reported as working. The indicator is a heuristic, not a profiler.

## Notification Hub

A Chrome extension communicates with a native C host through length-prefixed JSON messages. A daemon schedules polling, SQLite stores sources and history, and a portal bridge forwards browser notifications to Mako.

## Calendar

Notes are stored in SQLite with a composite key of day and hour. A date marker prevents the same daily reminder from being shown twice. Backups use the SQLite backup interface instead of copying a live file.

## Responsiveness

| Setting | Before | After |
|---|---:|---:|
| Primary display | 74.97 Hz | 120 Hz |
| Secondary display | 60 Hz | 74.97 Hz |
| Window animation | 479 ms | 280 ms |
| Window opening animation | 410 ms | 230 ms |

These changes improve perceived latency. They do not increase CPU performance.
