---
name: notch-manual-lookup
description: Look up Notch documentation through the notch-machine-manual MCP server - node types, their properties and inputs, and general Notch concepts. Use when the user asks how a Notch node, feature or workflow works, or before creating or editing nodes in Notch Builder so node-type, property and input identifiers are exact rather than guessed.
---

# Notch manual lookup

The `notch-machine-manual` MCP server is a search API over the Notch manual, written for machines. It exposes three tools. The two search tools carry a manual-version prefix in their names, and that prefix changes with every manual release, so pick them by their suffix:

| Tool | Use it for |
| --- | --- |
| The search tool ending in `_machine_node_types` | One record per node type: `node_type`, `title`, `short_description`, `properties`, `inputs`, `full_description`, `uri`. |
| The search tool ending in `_machine_knowledge` | General manual pages: concepts, workflows, UI, rendering, exporting, courses, FAQs. |
| `algolia_search_for_facet_values` | Listing real values of a facet (`node_type`, `title` or `uri`). Choose its `indexName` from the `..._machine_node_types` or `..._machine_knowledge` option in the tool's own list. Never type the version prefix yourself. |

Each search tool's own description has the full call patterns and record fields. Read it if a call fails validation.

## How to call the search tools

- `queries` - an array of searches, never a top-level `query`. Each entry is `{ "query": "<text>" }`, optionally with facet arrays: `facet_node_type`, `facet_title` or `facet_uri` on node types, `facet_uri` on knowledge. Hits from all entries are merged and deduplicated. There is no `filters` parameter.
- Keep each `query` to 1-3 words, one concept. A hit must match every word, so a long keyword list returns little or nothing. Put separate concepts in separate entries.
- `attributesToRetrieve` - always pass it. For discovery use `["uri", "title", "short_description", "node_type"]` (node types) or `["uri", "title", "short_description"]` (knowledge). Add `properties` / `inputs` / `full_description` only for the one record you have chosen.
- `hitsPerPage` - 3 is usually enough.
- `sessionId` - generate one UUIDv4 at the start of the conversation and reuse it for every manual call in that conversation.
- `userIntent` - one sentence on what the user is trying to do and why this search helps.

Never guess facet values. One unknown value fails the whole call. Only use a value you have seen in a hit, in a ref (below), or from `algolia_search_for_facet_values`. If you do not have one, search the concept as plain `query` text and read `node_type` / `uri` from the hits.

## How to search

1. For anything about a specific node, or before adding a node in Builder, search the **node_types** index first. Do discovery with plain queries, pick the node, then pull its `properties` / `inputs` with `facet_node_type` set to that hit's `node_type`. Use `node_type` verbatim. Do not construct it from the title.
2. For concepts ("how do layers work", "how do I export a block") search the **knowledge** index, then read one page in full with `facet_uri` set to the hit's `uri`.
3. If the first search misses, retry with shorter or alternative terms before telling the user the manual has nothing.

## Refs in `full_description` and `inputs`

Links between manual pages appear as backticked refs you can act on directly:

- `` `node_type=Group::Node` `` (for example `` `node_type=Cloning::Grid Cloner` ``) - a Notch Builder node-type identifier. Pass it to Builder verbatim, or look up its docs in `_machine_node_types` with `facet_node_type: ["Cloning::Grid Cloner"]`. The `inputs` table's `example_node_type` column uses the same form.
- `` `node_type=Group::*` `` (for example `` `node_type=Cloning::*` ``) - a group of node types, not a node. Never pass it to Builder or use it as a facet value. List its nodes with `algolia_search_for_facet_values` on the `_machine_node_types` index, `facetName: "node_type"`, `facetQuery: "Cloning::"`.
- `` `uri=docs/...` `` (for example `` `uri=docs/learning/fields` ``) - a general manual page. It is an exact `facet_uri` value for the `_machine_knowledge` index: use it as-is, `facet_uri: ["docs/learning/fields"]`.

## Identifiers

The manual uses the same identifiers as the `notch-builder` MCP. The full grammar is in the `build-in-notch` skill. Property ids and input ids come from the `properties` and `inputs` of the node-type record, already in Builder form. Node ids are GUIDs of node instances in the open project. Builder returns them, and the manual never contains them.

## Answering the user

- Cite the manual page you relied on (its `url` where available, otherwise its `uri`).
- Keep a node's `node_type`, property ids and input ids exactly as written, since the user or Builder may need them verbatim.
- Say so if the manual and Builder disagree. Builder reflects the installed version.
