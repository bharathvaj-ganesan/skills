# Page anatomy

A primer reads top to bottom like a short lesson. A reader should leave with the idea in their head, not just a diagram they looked at.

## Section order

| # | Section | Required? | What goes in it |
| --- | --- | --- | --- |
| 1 | **Hero** | yes | An eyebrow (`Flow · Caching`, `LLD · Payments`), a title phrased as "How X works", a three-verb tagline and the TL;DR. |
| 2 | **Mental model** | yes | One analogy or one static picture that the reader keeps. Two to three sentences. |
| 3 | **Ladder** *(optional)* | for big subjects | Concept lessons before the full case study, e.g. "1. One server → 2. Add a cache → 3. Add a queue". Each rung is its own track or its own small lab. |
| 4 | **The lab** | yes | The stage, scenarios, views, stepper, readouts and the side panel (Why / Code / Inspect). This is the main section of the page. |
| 5 | **Try it yourself** | if inputs exist | A sandbox that changes the path. See interaction-patterns.md. |
| 6 | **Edge cases / failure modes** | if any exist | Usually extra tracks in the lab. Add tiles here only for cases that are not worth animating. |
| 7 | **Trade-offs** | design subjects | Good / meh / bad tiles: what it buys, what it costs, what to watch. |
| 8 | **Recap** | yes | 3–5 numbered takeaways and a short glossary of terms the page used. |
| 9 | **Footer** | yes | Sources: the files and commits the primer was built from, plus any assumptions. |

For an **LLD** subject, put a *Structure* lab first: the class or entity diagram, where Inspect shows fields and methods. Follow it with a *Behaviour* lab: one use case as a sequence through those classes.

For **system design**, follow this order:
1. Requirements and scale numbers, shown as a readout strip.
2. The architecture lab, with tracks for the read path, the write path and a failure.
3. Scaling moves, each as a toggle or track ("add read replica", "shard by user_id").
4. Trade-offs.

## Copy rules

Copy should be short, imperative and concrete, like a good instructor talking over a diagram.

- **Title:** "How a cache-aside read works", "How checkout reserves stock". Never "An overview of …".
- **Tagline:** three verbs separated by middle dots, each one a phase of the flow: `Check · Fetch · Remember`, `Validate · Reserve · Charge`.
- **TL;DR:** 2–3 sentences with real names and real numbers. Someone who reads only this should get the gist.
- **Step titles:** at most 6 words. Use an event ("Miss") or an action ("Read the source of truth").
- **Narration:** at most 2 sentences. Say what moves and why, using the real component names. No "Now we will…" and no "As we can see…".
- **Why bullets:** the insight behind the step, such as a design reason, a cost, a gotcha or a real gap in the code. Skip them if there is nothing to add.
- **Plain words:** define a term on first use or put it in the glossary. Avoid "leverage", "robust", "seamless", "simply" and "just".
- **Honesty:** if the code has a bug or gap, show it as a track (the template's "Redis down" is an example). Never smooth it over.

## Layout

- On desktop, the stage sits left (about 62%) and the side panel right. At 860px and below, they stack: stage first, then narration.
- The canvas keeps a 760-wide viewBox. Under 520px it scrolls sideways inside its card, with `min-width: 600px`, instead of shrinking text below legibility. The page itself never scrolls horizontally.
- Use a 16px side gutter and a max width of 1180px.
- The `n / N` counter and the step kicker ("Cache miss · step 3 of 7") always show where the reader is.
- The keyboard legend is a single quiet line under the stage controls.

## Visual tokens

The colors are semantic. Use them for the same meaning everywhere on the page.

| Token | Meaning |
| --- | --- |
| `--accent` | What is happening *now*: the active box, link, packet and code line. |
| `--data` | A payload or successful response coming back. |
| `--async` | Background, queued or fire-and-forget work. |
| `--error` | A failure path. |
| `--warn` | Degraded, slow or stale. |
| `--k-*` | The kind of a component (client, service, store, queue, external), shown only as the box's left bar. |

Everything else stays neutral: surface, border, text, muted. A primer that uses color for decoration loses the signal.
