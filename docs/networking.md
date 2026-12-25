# Networking

## Link priorities

| Link | Autoconnect priority | IPv4 and IPv6 metric |
|---|---:|---:|
| Ethernet | 100 | 10 |
| USB tethering | 80 | 50 |
| Wi-Fi | 40 | 200 |

NetworkManager uses the autoconnect priority to choose which profiles to activate. The kernel uses the route metric to choose between equivalent routes. A high profile priority alone does not guarantee that traffic uses that link.

## Failover tests

| Transition | Result | Script time |
|---|:---:|---:|
| USB to Wi-Fi | Pass | 3 ms |
| Wi-Fi to USB | Pass | 1,531 ms |
| Four Ethernet transitions | Not tested | n/a |

Script time is how long the check took to observe the new route. It is not a measurement of service interruption, and existing TCP connections may still be dropped when the source address changes.

## Known limits

- A link can be associated without providing Internet access. End-to-end connectivity checks with hysteresis are not implemented.
- The effective IPv6 path has not been verified.

## Radio coexistence on MT7902

Wi-Fi and Bluetooth share the same radio module. Four conditions were compared on 2.4 GHz, with test traffic bound to the Wi-Fi interface.

| Condition | Gateway latency | Internet latency | Packet loss |
|---|---:|---:|---:|
| A. Bluetooth off | 1.124 ms | 52.116 ms | 0% |
| B. Wi-Fi reconnected | 4.422 ms | 41.814 ms | 0% |
| C. Bluetooth on, no audio | 1.731 ms | 50.401 ms | 0% |
| D. A2DP audio playing | n/a | n/a | 100% |

A later run on 5 GHz showed no loss, with a gateway latency of 1.404 ms.

Using 5 GHz for Wi-Fi separates the two radios and is the recommended configuration on this machine. The sample is small and depends on the environment, access point and audio device, so it does not establish a universal defect or a structural fix.
