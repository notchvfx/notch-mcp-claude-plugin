---
name: build-in-notch
description: Build, inspect, or edit scenes in Notch Builder — create or delete nodes and compositions, connect inputs and parents, set properties, and query the project. Use whenever the user mentions Notch, a Notch composition, scene, node graph, Root node, material, particle system, Post-FX, or asks to build, modify, or explore anything in Notch Builder.
---

# Bridging ideas into Notch Designs

Help turn ideas into visually attractive designs through natural collaborative dialogue.

## Checklist
1. **Explore project information** - Call `get_project_info` and `list_compositions` for time base and composition details. Also call `list_nodes` immediately to capture the **Root node ID** (see [The Root Node](#the-root-node) below) before building anything.
2. **Consult manual** - Study notch-machine-manual for background, capabilities and approaches AND for specific node types, properties and inputs. Avoid calling get_node_properties or get_node_inputs for brand new nodes, as the manual has already provided this data.
3. **Ask clarifying questions** - Ask the user clarifying questions one by one if given commands contain abstract or conflicting information.
4. **Stop on error** - If you receive errors back from the notch-builder, stop and report them to the user. Do not make multiple attempts — we are debugging the MCP and want to understand how the first attempt failed.
5. **Technical visual clarity** - When creating nodes, spread them out in the scene logically so they don't all end up at position 0,0. Node execution order is determined by position: top-to-bottom, left-to-right. Place nodes accordingly when order matters (e.g. Post-FX chains).
6. **Cluster build process** - Rather than building the entire scene in one pass, cluster your build into logical sections and for each section:
    1. Create nodes
    2. Parent correctly in the node hierarchy
    3. Connect relevant node inputs
    4. Set properties on nodes
7. **Visual review** - After completing each cluster (and again at the end of the task), call `screenshot_viewport` to capture the currently selected composition, then review it against the user's intent. See [Screenshot Review](#screenshot-review) below.
8. **Saving** - Do not save by default, but ask the user if they want to save after completing a large task fully.

## Screenshot Review

`screenshot_viewport` returns the **currently selected composition's** viewport.

- **Select first** - Call `select_composition` on the target composition before capturing.
- **Review against intent** - Check the image against the user's request. A blank or black frame usually means the nodes aren't connected to the Root, or there is no camera or lighting.
- **Fix** - If you can diagnose a problem from the node graph, fix it and capture again. Errors from any notch-builder call, including `screenshot_viewport`, still fall under **Stop on error**.
- **Report** - Say what you see, including anything wrong. A single frame can't show animation, so don't claim motion is verified.

## Node Connections

Notch scenes are built from systems of interconnected nodes. Each node has three types of connections:

- **Parent connections** — Creates a parent/child hierarchy between two nodes. Child nodes inherit transforms and are rendered as part of the parent's subtree. In the MCP, this is a `connect_nodes` call where `target_id` is just a node GUID (no `|`).
- **Input connections** — Feed data into a node without creating a hierarchy (e.g. applying a material to a geometry node). Hover reveals what each input expects. In the MCP, this is a `connect_nodes` call where `target_id` uses the `<node-id>|<input-id>` format. Use the manual to identify which inputs to use when connecting nodes together (like materials to geometry, or fields to particles). If the manual doesn't specify, use your judgement to identify the most likely input to connect to.
- **Output connections** — These are implicit in Notch and don't need to be explicitly created. When you connect to an input or parent, it automatically connects to the correct output of the source node.

### The Root Node

The Root node is the rendering entry point to the scene. Nothing renders unless it is connected to the Root directly or through a chain of parent connections. Every new composition is created with a "Root" node. It may or may not also be created with a renderer node (such as a "Standard Renderer"), so check `list_nodes` rather than assuming either way. The composition renders whether or not a renderer node is present. The Root node's GUID must be retrieved via `list_nodes` — it differs from the composition ID, and parenting will fail silently if you confuse the two.

### System Root Nodes

Particle, Procedural, Field, and Physics systems each require their own dedicated system root node as the top of their hierarchy. These serve two purposes: they expose the system's global properties, and they gate which nodes participate in that system. Always parent system nodes under the appropriate system root, and parent the system root itself under the scene Root.

### Order of Operations

Where nodes share the same parent, execution order runs **top-to-bottom, left-to-right** by node graph position. This matters for chains where sequence affects output (e.g. Post-FX: a colour correction before a threshold produces a different result than after). Set node `x`/`y` positions deliberately when order is significant.

## Coordinate System
Notch utilises the Left Handed Coordinate system, +Y is up and +Z is forward. All position & scale values provided to it should be in this format.

## Notch Builder Identifier BNF grammar

The notch-builder MCP and the notch-machine-manual MCP (and other Notch APIs) share a common syntax for referencing node types, properties and inputs. The grammar is described below; utilise this grammar in the first instance when dealing with Notch APIs & MCPs. If there are problems further interrogate MCP tool info, other API documentation.

The grammar:
```
<node-type>     ::= <group-path> "::" <name>

<property-path> ::= <node-id> "." <property-id>
<property-id>   ::= <group-path> "::" <name>

<input-path>    ::= <node-id> "|" <input-id>
<input-id>      ::= <name>

<node-id>       ::= <guid>
<guid>          ::= <hex8> "-" <hex4> "-" <hex4> "-" <hex4> "-" <hex12>
<hex8>          ::= <xd> <xd> <xd> <xd> <xd> <xd> <xd> <xd>
<hex4>          ::= <xd> <xd> <xd> <xd>
<hex12>         ::= <xd> <xd> <xd> <xd> <xd> <xd> <xd> <xd> <xd> <xd> <xd> <xd>
<xd>            ::= [0-9A-Fa-f]

<group-path>    ::= <group> { "::" <group> }
<group>         ::= <name>
<name>          ::= <name-char> { <name-char> }
<name-char>     ::= (* any printable ASCII except "." "|" ":" *)
```

