# vpn-tools

A set of shell scripts for connecting to VPNs via OpenVPN, verifying the tunnel is working, and killing a target process if a VPN leak is detected. 
This was developed and tested with NordVPN, but should work with any OpenVPN-compatible provider as long as you have the appropriate config files.

## Scripts

| Script | Description |
|---|---|
| `openvpn-nord-connect` | Benchmarks NordVPN servers and connects to the fastest one |
| `openvpn-check` | Verifies that TCP, UDP, and DNS traffic is routed through the VPN |
| `openvpn-killswitch` | Monitors a process and kills it if a VPN leak is detected |

## Prerequisites

- `openvpn`
- `fping` — used for server benchmarking
- `tcpdump` — used for traffic verification
- `curl` — used for IP and DNS leak checks
- `dig` — used for DNS routing verification (`bind-tools` / `dnsutils`)
- `jq` — used for parsing IP location info

All scripts require **root privileges**.

### NordVPN config files

Download `.ovpn` config files from the [NordVPN server tools page](https://nordvpn.com/servers/tools/) and place them in a directory (default: `/etc/openvpn/nord_ovpn`).

Create a credentials file with your NordVPN username on the first line and password on the second (default: `/etc/openvpn/nord_auth`):
```
your@email.com
your_password
```

## Installation

```bash
sudo ./install.sh
```

To uninstall:

```bash
sudo ./uninstall.sh
```

## Usage

### openvpn-nord-connect

Pings all servers matching a prefix, connects to the lowest-latency one, then starts `openvpn-killswitch` and `openvpn-check` automatically.

```bash
sudo openvpn-nord-connect -f <config-folder> -p <prefix> -c <credentials-file> [options]
```

| Option | Description |
|---|---|
| `-f, --folder` | Directory containing `.ovpn` files (default: `/etc/openvpn/nord_ovpn`) |
| `-p, --prefix` | Filename prefix to filter configs (e.g. `us-`, `uk-`) |
| `-c, --creds` | Path to credentials file (default: `/etc/openvpn/nord_auth`) |
| `-P, --protocol` | Protocol to use: `udp` (default) or `tcp` |
| `-n, --no-connect` | Benchmark servers without connecting |
| `-h, --help` | Show help |

**Examples:**

```bash
# Connect to the fastest US server over UDP
sudo openvpn-nord-connect -p "us-"

# Connect using TCP
sudo openvpn-nord-connect -p "us-" --protocol tcp

# Benchmark without connecting
sudo openvpn-nord-connect -p "uk-" --no-connect
```

---

### openvpn-check

Verifies that TCP, UDP, and DNS traffic is all routed through the VPN interface. Exits with a non-zero code on failure.

```bash
sudo openvpn-check [options]
```

| Option | Description |
|---|---|
| `-s` | Silent mode (suppress all output) |
| `-v` | Verbose mode (show detailed per-check output) |
| `-e` | Exit with failure code if any check fails |
| `-c [SEC]` | Continuous mode, repeat every `SEC` seconds (default: 60) |
| `-C` | Clear the previous summary on each redraw (use with `-c`) |
| `-h` | Show help |

**Examples:**

```bash
# One-shot check
sudo openvpn-check

# Continuous check every 30 seconds
sudo openvpn-check -c 30

# Continuous with in-place redraw
sudo openvpn-check -c 30 -C
```

---

### openvpn-killswitch

Waits for a process to start, then monitors it. If `openvpn-check` reports a leak, the process is immediately killed. Returns to wait mode when the process is restarted.

```bash
sudo openvpn-killswitch <process_name>
```

**Examples:**

```bash
sudo openvpn-killswitch transmission-gtk
sudo openvpn-killswitch qbittorrent
```
