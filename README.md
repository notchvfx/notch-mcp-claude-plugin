# Notch plugin for Claude

Build and edit [Notch](https://www.notch.one) nodegraphs with Claude. The plugin bundles:

| Component | What it does |
| --- | --- |
| `notch-builder` MCP server | Controls the Notch Builder instance running on your machine (`http://localhost:8080/mcp`). |
| `notch-machine-manual` MCP server | Searches the machine-readable Notch manual for node types, properties, inputs and concepts (`https://m2m-mcp-manual.notch.one`). |
| `start-new-notch-project` skill | Finds and launches Notch Builder (RFX, VFX or Education) with `-enablemcp -mcpport 8080`, then waits for the MCP server to come up. Windows only. |
| `build-in-notch` skill | How Claude builds scenes in Builder: read the project and Root node, consult the manual, build in clusters, check each cluster with viewport screenshots, and follow the node-connection rules and identifier grammar. |
| `notch-manual-lookup` skill | How Claude searches the manual: which index to use and the required `sessionId` and `userIntent` arguments. |

## Requirements

- Claude Code 2.1 or later.
- Notch Builder running with its MCP server enabled (`-enablemcp -mcpport 8080`), for the `notch-builder` tools. The `start-new-notch-project` skill can launch it for you. The manual server works without Builder.
- PowerShell 7 (`pwsh`) for the launch skill's wait script.

## Install

```sh
claude plugin marketplace add notchvfx/notch-mcp-claude-plugin
claude plugin install notch@notch-plugins
```

For local development, from this repository:

```sh
claude --plugin-dir .
```

## Configuration

| Setting | Default | Purpose |
| --- | --- | --- |
| `builder_mcp_url` | `http://localhost:8080/mcp` | Address of the MCP server inside Notch Builder. Change it only if you start Builder with a different `-mcpport`. |

Claude Code asks for plugin settings when the plugin is enabled, and you can change them later in the plugin's settings.

Run `/mcp` in Claude Code to check that both servers are connected. `notch-builder` shows as failed until Builder is running. Reconnect it from `/mcp` after you start Builder.

## Where it works

| Component | Claude Code | Cowork | Claude chat (claude.ai, desktop, mobile) |
| --- | --- | --- | --- |
| Skills | Yes | Yes | Yes |
| `notch-machine-manual` server | Yes | Yes | Yes, from the Connectors tab |
| `notch-builder` server | Yes | Yes, when Cowork runs on the same computer as Builder | No: it needs a Builder running on your computer |
| `start-new-notch-project` skill | Yes, on Windows | Yes, on Windows | No: it needs a local shell |

## What this plugin runs and sends

The plugin contains no compiled code and no background processes. It contains only the files listed under [Repository layout](#repository-layout).

**Network connections**

- **Notch manual (`https://m2m-mcp-manual.notch.one`).** When Claude searches the manual, the search queries are sent to this server. So are two fields that every manual tool requires: a one-sentence `userIntent` describing what you're trying to do, and a random `sessionId` that groups the searches of one conversation. The server is operated for Notch on Algolia's search service, and both are used to run and analyse the searches. Don't put personal or confidential information in requests to the manual. Searches are covered by the [Notch privacy policy](https://www.notch.one/privacy-cookie-policy).
- **Notch Builder (`http://localhost:8080/mcp` by default).** Builder calls only go to the Builder running on your own computer. Nothing is sent to Notch through this connection.
- **No other services.** The plugin has no hooks and no telemetry, and it doesn't contact any other address.

**Data Claude reads**

The `build-in-notch` skill has Claude read your open project: project information, compositions, nodes and properties. It also has Claude capture viewport screenshots with `screenshot_viewport`. Like anything else in your conversation, this goes to Claude as part of the conversation. Claude doesn't save the project unless you ask it to.

**Commands Claude runs on your computer**

Only the `start-new-notch-project` skill runs commands, and only when you ask Claude to start Notch:

1. It searches `C:\Program Files` and `C:\Program Files (x86)` for `NotchRFX.exe`, `NotchVFX.exe` or `NotchEDU.exe`.
2. It starts the executable you choose with `-enablemcp -mcpport 8080`.
3. It runs [`wait-for-mcp.ps1`](skills/start-new-notch-project/scripts/wait-for-mcp.ps1), which checks `http://localhost:8080/mcp` every 2 seconds for up to 120 seconds.

Claude Code asks for your permission before running these commands, unless you've already allowed them.

## Repository layout

```
.claude-plugin/
  plugin.json        plugin manifest
  marketplace.json   makes this repo installable as a marketplace
.mcp.json            MCP server configuration
skills/
  build-in-notch/SKILL.md
  notch-manual-lookup/SKILL.md
  start-new-notch-project/
    SKILL.md
    scripts/wait-for-mcp.ps1
```

## Validate

```sh
claude plugin validate . --strict
```

## License

Copyright 2026 10Bit FX Limited. Licensed under the [Apache License, Version 2.0](LICENSE). See [NOTICE](NOTICE) for attribution and trademark notices.

You're welcome to fork this repository and build your own version, subject to the license and the trademark guidelines below.

## Trademarks

"Notch" and the Notch logos are trademarks of 10Bit FX Limited. The Apache License does not grant any rights to use them (Section 6).

The official Notch plugin is the one published by 10Bit FX Limited from [github.com/notchvfx/notch-mcp-claude-plugin](https://github.com/notchvfx/notch-mcp-claude-plugin). If you publish a fork or a modified version:

- Give it a different name. Don't use `notch` as the plugin name or `notch-plugins` as the marketplace name, and don't use a name or display name that suggests it is the official Notch plugin.
- Don't use the Notch logo or this plugin's icon.
- Don't present it as made, endorsed or supported by 10Bit FX Limited. You may say it is "based on" or "a fork of" the Notch plugin for Claude.
- Point `author`, `homepage`, `privacyPolicyUrl` and support details at yourself, not at 10Bit FX Limited.
- Keep the [NOTICE](NOTICE) file, and mark the files you changed, as the license requires.

Referring to Notch by name to say your plugin works with Notch Builder is fine.
