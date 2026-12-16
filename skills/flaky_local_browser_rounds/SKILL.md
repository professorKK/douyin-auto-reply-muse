# Run Rounds on a Flaky Local Browser

## Pin the round rules before the first trigger

- Read the designated playbook and record file before acting, and treat short trigger messages as references to those rules rather than as complete instructions.

- Keep one round active at a time. Ignore a duplicate trigger that arrives while a round is still running, and say so in one short line.

- Treat a rule change that arrives mid-round as an update to the running round, never as a new round. Send it to the same browser task as a continuation, and if you cannot confirm the running task took it, say it applies from the next round instead of claiming this round already follows it.

- Consult the designated record before replying to anyone, so an item that already has a reply is not opened or answered again. When you add a reply to the record, insert it into that person's existing group in chronological place rather than prepending it as a separate group, then verify the group count, the entry count and that each group is contiguous.

- Treat an updated conversation preview as a prompt to look, never as proof the other person wrote. Open the thread and confirm the newest message is theirs, on the incoming side, before replying to it. A newest message on the account side is never replied to, however new the preview looks, because the preview also updates when the account itself sends.

- Apply each correction the user makes at the layer they name, and record it as a durable rule change when they ask for changes to be remembered.

## Verify the surface before acting

- Confirm the work is running on the browser surface the user designated before opening the target site or sending anything.

- Stop the round at once when execution lands on a different browser than the one designated. Do not open the target site there and do not send any reply from it.

- Write the stop rule and the incoming-direction check into every `browser.browse` delegation itself, since the browser task cannot see this skill, the playbook or the conversation. State in the task text that if the surface changes or the designated browser is lost, it must stop before opening the target site, must not ask the user to sign in or scan a code on the wrong surface, and must report what was checked, what was not checked and what was sent before the change.

- Retry a failed read only within the limits the playbook allows, then stop rather than improvising a new route.

- Verify a sent reply in the conversation itself before recording it, and treat a verification prompt or a login prompt as a blocker to report rather than a step to bypass.

## Handle what covers the page

- When an overlay or autoplaying media covers the page mid-round, neutralize it before dismissing it. Pause and mute first, then dismiss an acknowledgement prompt only when it actually appears, ignoring its absence rather than hunting for it, then close the overlay and return to the round's home state without scrolling or tapping the content area.

- When the user stages a page situation and says not to touch anything yet, observe and report what you see and the order you would handle it in, then wait. Afterwards report which steps you actually completed and which the user completed by taking over, and never claim the whole sequence as yours.

## Report each round

- Report each round in the exact format the user set, and keep that format until they change it. When a round found nothing new, send that bare format alone, with no routine state repeated outside it. Reserve outside text for anomalies the user may need to act on, such as a misjudgment, a loading failure, a changed count or sensitive content spotted, and flag each anomaly once rather than repeating it every round while it persists.

- Separate page state from connection state. A page can be open and visible to the user while your connection to it has dropped, so name which one you observed and at what time.

- State exactly what was checked, what was not checked, what was sent and what was not sent whenever a round fails partway.

- Declare a fix effective only after it holds across several rounds. One successful round after a change is a data point, not proof.

## Diagnose without overclaiming

- List competing hypotheses for repeated disconnects, such as tab discarding, memory pressure or a long connection timing out, and mark each one unproven until evidence separates them. Name a browser extension or plugin as a hypothesis only when its existence on that machine is confirmed, never as the default explanation.

- Check the facts you can see before asserting a cause, including how many tabs are actually open and whether the machine is local, remote or always on. Never present a guessed setup as the found cause. Label any measurement with the machine it was taken on, since a speed test run on your own server says nothing about the user's machine or connection.

- Ask for one decisive piece of evidence at a time, such as a task manager reading during a failure, and do not repeat the same request after every failed round while waiting for it.

- Take the user's live word about their own machine and installed software over anything stored in memory, a playbook or an earlier handoff. When they correct a stored assumption, concede in that same reply, drop the assumption entirely rather than renaming it to keep it alive, and do not cite the old record back at them. Restate the corrected fact, mark the cause unknown, and re-rank the hypotheses from there.

- Distinguish what a workaround can and cannot prevent, and say plainly when a change is still untested on the user's machine.

## Available connectors

- Use `muse.connector_search` to find other connectors and `muse.skill_search` to find related skills.

- If nothing here fits, look on the web for a maintained API or MCP server and set it up with [Custom Connectors and MCPs](/opt/muse/skills/custom-connector-setup/SKILL.md), or build a custom connector.

## Alternatives for better results

- Lengthen the trigger interval when rounds regularly take longer than the gap between triggers, since overlapping triggers add load without adding checks.

- Reduce per-round page work, such as an automatic refresh, when the target page is heavy and the machine is memory constrained, and let the user decide since it trades freshness for stability.

- Offer to file feedback about the disconnects once, with the observed failure pattern and no unverified cause, when the connection keeps failing at the same point.
