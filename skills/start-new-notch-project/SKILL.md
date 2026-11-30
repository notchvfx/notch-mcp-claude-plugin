---
name: start-new-notch-project
description: Launch a new Notch Builder instance (Notch RFX, VFX, or Education) with the MCP server enabled on port 8080. Use when the user asks to start, launch, open, or spin up Notch, Notch Builder, NotchRFX, NotchVFX, NotchEDU, or a new Notch project.
---

# Start a new Notch project

Launches a Notch Builder executable with the flags required for the local MCP server used by the `build-in-notch` skill.

## Checklist

1. **Ask for the edition.** Use one question to ask which edition to launch:
   - Notch RFX: `NotchRFX.exe`
   - Notch VFX: `NotchVFX.exe`
   - Notch Education: `NotchEDU.exe`
2. **Find installs.** Search Program Files for that executable:

   ```powershell
   Get-ChildItem -Path "C:\Program Files","C:\Program Files (x86)" -Filter "<Exe>" -Recurse -Depth 3 -ErrorAction SilentlyContinue | Select-Object -ExpandProperty FullName
   ```

   The search can exit with code 1 because some folders deny access. Ignore that if paths are returned.
3. **Choose the location.**
   - If the search finds more than one path, ask the user which one to launch. Offer each path as an option and label each option with its install folder name, such as `Notch 1.0 Dev`.
   - If it finds exactly one path, launch it without asking.
   - If it finds none, tell the user and ask for the full path to the executable.
4. **Launch** the chosen executable:

   ```powershell
   Start-Process "<full path>" -ArgumentList "-enablemcp","-mcpport","8080"
   ```
5. **Wait for the MCP server.** Run the wait script from this skill's folder. It polls `http://localhost:8080/mcp` every 2 seconds and treats any HTTP response as online:

   ```powershell
   powershell -NoProfile -ExecutionPolicy Bypass -File "<skill dir>/scripts/wait-for-mcp.ps1" -Port 8080 -TimeoutSeconds 120
   ```

   Exit code 0 means the server is online. Exit code 1 means it timed out; tell the user that Notch may still be loading or failed to start.
6. **Reconnect.** Once the server is online, ask the user to reconnect `notch-builder` from `/mcp`, then confirm with `get_project_info`.

## Arguments

- `-enablemcp` turns on the MCP server built into Notch Builder.
- `-mcpport 8080` binds that server to port 8080. This matches the default `builder_mcp_url` setting (`http://localhost:8080/mcp`) that the `notch-builder` MCP client in [plugin.json](../../.claude-plugin/plugin.json) connects to.

## After launch

- Until Notch is ready, the `notch-builder` MCP server fails with `ECONNREFUSED`. That's why step 5 waits before reconnecting.
- Once Notch is running, hand off to the `build-in-notch` skill for any scene work.
