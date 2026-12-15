> [!IMPORTANT]
> The Notch MCP is not yet publicly released. This plugin is for internal alpha testing in preparation for later launch.

# Notch plugin for Claude

A Claude plugin to interact with the [Notch](https://www.notch.one) MCP.

Notch MCP can work with many LLMs and LLM Clients. This plugin provides convenience and a starting point for working with Claude and Notch.

## Requirements

- Claude Desktop or Claude Code 2.1 or later, running on your desktop.
- Notch Builder (alpha branch) running with its MCP server enabled. (Enable in Project Settings)

## Install

```sh
claude plugin marketplace add notchvfx/notch-mcp-claude-plugin
claude plugin install notch@notch-plugins
```

### Configuration

When enabling the plugin you will be prompted for `builder_mcp_url` which is the MCP server address. Simply accept the default: `http://localhost:8080/mcp`

## Update

### In the Claude desktop app

1. Open **Settings** > **Plugins** and select **Notch**.
2. Click **Update**.

### Command line

Refresh the marketplace listing, then update the plugin:

```sh
claude plugin marketplace update notch-plugins
claude plugin update notch@notch-plugins
```

### In Claude Code

1. Run `/plugin`.
2. Go to the **Installed** tab, select `notch`, then choose **Update now**.
3. Run `/reload-plugins`, or restart Claude, to load the new version.

To get updates automatically, open the **Marketplaces** tab in `/plugin`, select `notch-plugins` and turn on auto-update. It's off by default for marketplaces outside Anthropic's own.

## Using the plugin

Ensure Notch MCP is running either by:
- Starting Notch -> Project Settings -> Enabling the MCP Server
- Starting Notch via the `start-new-notch-project` skill, which will open a blank project with MCP enabled.

Run `/mcp` in Claude Code or Cowork to check that `notch-builder` MCP is connected, as it shows as failed until Builder is running. Reconnect it from `/mcp` after you start Builder.

## Contents

The plugin connects to two MCPs:

| MCP | What it does |
| --- | --- |
| `notch-builder` | Controls the Notch Builder instance running on your machine (`http://localhost:8080/mcp`). |
| `notch-machine-manual` | Searches the machine-readable Notch manual for node types, properties, inputs and concepts (`https://m2m-mcp-manual.notch.one`). |

The plugin contains numerous skills:

| Skills | What it does |
| --- | --- |
| `build-in-notch` skill | Builds in Notch Builder nodegraph, iterating using viewport screenshots. |
| `start-new-notch-project` skill | Finds and launches Notch Builder (RFX, VFX or Education) with `-enablemcp -mcpport 8080`, then waits for the MCP server to come up. |
| `notch-manual-lookup` skill | Searches the machine-readable manual optimally to discover how to utilise Notch. |

## Where it works

The plugin needs to reach Notch Builder on your computer, so use it on the computer where Builder runs.

| Product | Can use the plugin? | Details |
| --- | --- | --- |
| **Claude Code** | Yes | Can be used in a terminal, in an IDE, or in the Code tab of the Claude desktop app. All of these run locally on your machine. |
| **Cowork** | Yes | This mode in the Claude desktop app runs locally on your machine. |
| **Claude chat** | No | Conversations mode on claude.ai, in the Claude desktop and mobile apps runs in Anthropic's cloud and can't reach Notch Builder on your computer. |

## Privacy - What this plugin runs and sends

The plugin contains no compiled code and no background processes.

**Network connections**

- **Notch manual (`https://m2m-mcp-manual.notch.one`).** Manual searches go to this Algolia-hosted server, along with a one-sentence summary of what you're trying to do and a random session ID. Notch uses them to run and analyse searches, under the [Notch privacy policy](https://www.notch.one/privacy-cookie-policy).
- **Notch Builder (`http://localhost:8080/mcp` by default).** Builder calls only go to the Builder running on your own computer. Nothing is sent to Notch through this connection.
- **No other services.** The plugin has no hooks and no telemetry, and it doesn't contact any other address.

**Data Claude reads**

The `build-in-notch` skill has Claude read (& write to) your open project: project information, compositions, nodes and properties. It also has Claude capture viewport screenshots with `screenshot_viewport`. Like anything else in your conversation, this goes to Anthropic's cloud services as part of the conversation.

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
