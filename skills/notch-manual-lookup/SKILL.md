---
name: notch-manual-lookup
description: Look up Notch documentation through the notch-machine-manual MCP server - node types, their properties and inputs, and general Notch concepts. Use when the user asks how a Notch node, feature or workflow works, or before creating or editing nodes in Notch Builder so node-type, property and input identifiers are exact rather than guessed.
---

# Notch manual lookup

The `notch-machine-manual` MCP server is a search API over the Notch manual, written for machines. It exposes three tools:

| Tool | Use it for |
| --- | --- |
| `algolia_search_index_prod_manual_1_0_machine_node_types` | One record per node type: `node_type`, `title`, `short_description`, `properties`, `inputs`, `full_description`, `uri`. |
| `algolia_search_index_prod_manual_1_0_machine_knowledge` | General manual pages: concepts, workflows, UI, rendering, exporting. |
| `algolia_search_for_facet_values` | Listing the values of a facet (for example a category or `uri`) in either index. |

## Required arguments on every call

- `sessionId` - generate one UUIDv4 at the start of the conversation and reuse it for every manual call in that conversation.
- `userIntent` - one sentence on what the user is trying to do and why this search helps.
- `queries` (search tools) - pass several short variations of the query (synonyms, the node's likely title, the feature name). The tool merges and deduplicates the hits.

## How to search

1. For anything about a specific node, or before adding a node in Builder, search the **node_types** index first. Use the `node_type` value from the hit verbatim. Do not construct it from the title.
2. For concepts ("how do layers work", "how do I export a block") search the **knowledge** index.
3. Links in descriptions:
   - `/docs/reference/nodes/...` points to a node_types record. Look it up in that index by its `uri`.
   - Any other `/docs/...` link points to a knowledge record. Look it up by its `uri`.
4. If the first search misses, retry with broader or alternative terms before telling the user the manual has nothing.

## Identifiers

The manual uses the same identifiers as the `notch-builder` MCP. The full grammar is in the `build-in-notch` skill. Property ids and input ids come from the `properties` and `inputs` of the node-type record. Node ids are GUIDs of node instances in the open project. Builder returns them, and the manual never contains them.

## Answering the user

- Cite the manual page (`uri`) you relied on.
- Keep a node's `node_type`, property ids and input ids exactly as written, since the user or Builder may need them verbatim.
- Say so if the manual and Builder disagree. Builder reflects the installed version.
