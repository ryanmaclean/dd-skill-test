---
name: macos-unifiedlog-vector
description: "Set up Vector on macOS to stream Unified Logging (`log stream --style ndjson`) into JSONL, reduce noise with VRL filters, and configure the Datadog Agent to tail the resulting files. Includes tools to analyze top noisy processes/subsystems."
version: 0.1.0
---

# macos-unifiedlog-vector

Use this skill when we want macOS Unified Logging in Datadog without drowning in noise.

What it does:
- runs Vector as a user LaunchAgent
- streams macOS Unified Logging as NDJSON
- normalizes and redacts events into Datadog-friendly JSONL
- writes rotated files to `/tmp/macos-unifiedlog-%F-%H.jsonl`
- provides a metadata-only analyzer to find the biggest talkers

## Quick Start

1. Install Vector:

```bash
brew install vectordotdev/brew/vector
```

2. Apply config + LaunchAgent:

```bash
python3 .claude/skills/macos-unifiedlog-vector/scripts/setup.py
```

3. Configure the Datadog Agent to tail the JSONL:

```bash
python3 .claude/skills/macos-unifiedlog-vector/scripts/setup.py --print-datadog-conf
sudo mkdir -p /opt/datadog-agent/etc/conf.d/macos_unifiedlog.d
sudo cp ~/.config/datadog/macos_unifiedlog.d_conf.yaml /opt/datadog-agent/etc/conf.d/macos_unifiedlog.d/conf.yaml
sudo launchctl kickstart -k system/com.datadoghq.agent
```

4. Analyze noise (metadata only, no message dumping):

```bash
python3 .claude/skills/macos-unifiedlog-vector/scripts/analyze_noise.py
```

## Key Outputs

- Unified log output files:
  - `/tmp/macos-unifiedlog-%F-%H.jsonl`
- Vector config:
  - `~/.config/vector/macos-unifiedlog.toml`
- Vector LaunchAgent:
  - `~/Library/LaunchAgents/com.vector.macos-unifiedlog.plist`
- Datadog Agent tail config (requires sudo to install):
  - `/opt/datadog-agent/etc/conf.d/macos_unifiedlog.d/conf.yaml`
