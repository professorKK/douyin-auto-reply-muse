# Single-Source Record Display

## Pin the source first

- Identify the one file the user designates as the source of truth before building anything. Confirm its exact path and that it sits where the user can find it, such as the resource library, rather than assuming a workspace copy is visible to them.

- Treat every other surface as a view of that file. Do not create a second copy, a synced duplicate or a separate data store unless the user asks for one.

- Ask only when the source is genuinely ambiguous. When the user has already named the file and its role, execute without re-asking.

## Put the rules in the source format

- Apply grouping, ordering and merging rules inside the source file format itself when the user says the file controls the format. Repeat entries for the same person or subject belong together in the file, in chronological order within the group, when that is the stated rule.

- Keep the display layer simple. It renders what the source already expresses and does not re-implement grouping or merging logic that belongs to the source.

- Record each correction the user makes as a durable rule at the layer they name. A correction about the file format changes the file and its format rules, not just the page that shows it.

## Build a read-only display

- Default to display only. Leave out add, edit and delete entries, filters and search unless the user asks for them.

- Add expand and collapse affordances only for reading long grouped entries, with a way to collapse at the end of an expanded group when the user asks for one.

- Update only the source file when new records arrive. Let the display read that same file again instead of writing the update in two places.

## Verify and report

- Verify the finished display against the source with concrete counts, such as the number of groups and the total entries preserved, and check that ordering inside each group matches the source.

- Check the visible result itself, not only the underlying data. Confirm no editing entry points remain and that the file the user opens is the one being updated.

- Report what changed, the counts you verified and anything still untested. Name the single source file so the user can check it directly.

## Available connectors

- Use `muse.connector_search` to find other connectors and `muse.skill_search` to find related skills.

- If nothing here fits, look on the web for a maintained API or MCP server and set it up with [Custom Connectors and MCPs](/opt/muse/skills/custom-connector-setup/SKILL.md), or build a custom connector.

## Alternatives for better results

- Offer an editable surface only when the user wants to change records from the display itself. Keep the source file authoritative either way and write edits back to it alone.

- Offer a plain file view when the user only needs to read the records. A simple rendering of the source beats a feature-rich page that drifts from it.
