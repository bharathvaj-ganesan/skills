---
name: visual-primer
description: >-
  Explain how something works as an interactive visual primer: a single HTML
  page with a step-through diagram, scenarios, live readouts, linked real code
  and a recap. Use when asked to explain, visualize or walk through an
  implementation, a piece of logic, a request or data flow, an algorithm, a state
  machine, a system design or an LLD (classes, entities, interactions).
metadata:
  visibility: exported
---

# Visual Primer

Turn "how does X work?" into a small interactive lesson instead of a wall of text. The output is one self-contained HTML page:

1. A big diagram you **step through**, where something visibly moves on every step.
2. **Scenarios**: the happy path, failures and edge cases.
3. **Views**: the same system shown as a diagram and as a sequence.
4. **Click-to-inspect** components.
5. **Live readouts** such as latency, counters and state.
6. The **real code** for each step, highlighted.
7. A recap.

The style follows the dilum.dev primers (Algo Lab, System Design, Protocol Explorer and others): stage-centric, stepped, multi-view, hands-on, in plain words.

## When to use

- "Explain / walk me through / help me understand how X works"
- "Visualize this flow / logic / algorithm / state machine"
- "Draw the system design / LLD / class structure for Y"
- Onboarding a teammate onto a subsystem, or preparing for a design review or interview

Skip it when a two-sentence answer is enough: one-liners, trivial functions, yes/no questions. Use **visual-plan** to review a plan *before* coding, and **visual-recap** to review a diff. This skill is for *understanding* logic that exists or is proposed.

## Workflow

### 1. Ground it in reality

Read the real thing before drawing anything.

- **Code subject.** Trace the entry point to its exit. Record:
  - Each actor or component, with the file it lives in.
  - Each hop, in order: call, query, message or event.
  - Each branch and failure path, including gaps such as a missing try/catch, a race or no timeout.
  - The concrete names: functions, keys, tables, topics, status codes.
  - `file:line` for everything.
  - For large codebases, delegate the sweep to a subagent and ask for this exact list back.
- **Design subject** (no code yet). Pin down the requirements and scale numbers first. Write every assumption down. It goes in the footer.
- **Never invent** components, fields or numbers. If something is unknown, label it as an assumption on the page.

### 2. Classify and pick visuals

Use the table in `references/visual-vocabulary.md`:

| Subject | Visual |
| --- | --- |
| Request flow | graph + travelling packet + sequence |
| System design | architecture graph + read/write/failure tracks |
| LLD | class/entity diagram + a sequence per use case |
| State machine | state pills + transition arrows |
| Algorithm | the data structure itself, with pointers |
| Branching logic | flowchart linked to code |
| Pipeline | lanes with sample records |

Choose **one primary view**. Add a second only when it shows something the first cannot.

### 3. Write the step script before you draw

Write each scenario as a numbered list. Each step has:

- a title (≤ 6 words)
- narration (≤ 2 sentences)
- the active boxes
- the packet (from → to, label, tone)
- the code lines
- any readouts that change

5–15 steps per track. One idea per step. Every step changes something visible. If a step changes nothing visible, merge it into the next one.

Pick the scenarios: the happy path first, then the one or two failures or edge cases that teach the most. A real gap in the code makes a good track. Show it honestly.

### 4. Build the page from the template

Copy `references/template.html` (it works as is; open it to see the demo). Then:

1. Replace the `PRIMER` data block: nodes, links, sequence order, views, code excerpts and tracks. The schema and engine are in `references/interaction-patterns.md`.
2. Rewrite the prose sections in the order given in `references/page-anatomy.md`:
   - hero (title, three-verb tagline, TL;DR)
   - mental model
   - (ladder)
   - lab
   - (try it yourself)
   - (edge cases)
   - trade-offs
   - recap and glossary
   - footer with sources and assumptions
3. Keep the CSS and engine. When the subject needs a view the template lacks, add it with a render function registered in `RENDER`. There are ready sketches for state machines and arrays.
4. Paste code excerpts **verbatim** and set `start` to the real first line number, so the line numbers on the page match the repo.
5. Remove sections that have nothing real to say. Never pad.

### 5. Verify

Check all of these before handing the page over:

- [ ] Every box, label and number traces to the code or to a stated assumption. Code line numbers match the files.
- [ ] Every step changes something visible, and the narration matches what moves.
- [ ] All tracks play from start to end with no console errors.
- [ ] `←`/`→`, Space, `1`–`9`, `S` and Esc all work, and clicking a box opens Inspect.
- [ ] It is legible in light and dark. At 375px wide the page does not scroll sideways (only the canvas may).
- [ ] The page is one self-contained `.html` with no network needed. If you add a library, pin an exact version from a reputable CDN.

If a headless browser is available (Playwright, Chrome DevTools, a browser-automation skill), open the page, step through each track and take screenshots at desktop and mobile widths. Look at the screenshots, then fix what is wrong.

### 6. Deliver

- Save the page to `docs/primers/<slug>.html` in the user's repo when it documents that repo. Otherwise save it to a scratch or temp directory. Tell the user the full path.
- Open it (`open <file>` on macOS, `xdg-open` on Linux) or tell the user how.
- If the host has an artifact or publish tool, offer to publish the page so it can be shared.
- In chat, give the TL;DR and the 2–3 most surprising findings (for example a gap you found). Do not repeat the whole page.

## Quality bar

- **Stage first.** The diagram is the lesson, and the prose supports it. Don't write a long article with a picture added on.
- **Motion with meaning.** Only the thing that is happening now moves or glows. Everything else dims.
- **Consistent color semantics:**
  - accent: now
  - data: payload or success
  - async: background work
  - error: failure
  - warn: degraded
  - Component kinds appear only as a thin color bar.
- **Real over pretty.** Use real names, real numbers, real code and real gaps. A plain but correct diagram is better than a beautiful wrong one.
- **≤ 7 boxes per view.** Group the rest and drill in through Inspect or a second lab.
- **Plain words.**
  - Use short imperative sentences.
  - Define each term once, in the glossary.
  - Avoid filler: "As we can see", "simply", "leverage", "robust".
- **Anti-patterns:**
  - A static image presented as "interactive".
  - Steps where nothing changes.
  - Decorative gradients and icons.
  - Invented microservices.
  - Ten-sentence narration.
  - A diagram of the *folder structure* when the question was about *behaviour*.

## References

- `references/template.html`: a working starter (a cache-aside read demo) with the stepper, scenarios, graph and sequence views, inspect, readouts, code panel and light/dark themes.
- `references/interaction-patterns.md`: the `PRIMER` schema, engine features, how to add custom views (with state-machine and array sketches), sandbox patterns and accessibility.
- `references/page-anatomy.md`: section order, LLD and system-design variants, copy rules, layout and color tokens.
- `references/visual-vocabulary.md`: the subject-to-visual table, SVG layout recipes and step-script examples (JWT flow, URL shortener, LRU cache, binary search, subscription states).
