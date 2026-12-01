# Interaction patterns

`template.html` is data-driven. In the common case you edit only the `PRIMER` object and the prose sections, and leave the engine alone. This file documents the data model and how to extend the engine when a subject needs a view the template does not have.

## The `PRIMER` data model

```js
const PRIMER = {
  nodes: {                       // every box that can appear on the stage
    <id>: {
      label: "API",              // ≤ 14 chars; shown in the box
      sub: "users.ts",           // optional mono subtitle ≤ 20 chars (longer is truncated): file, key, table, port
      kind: "service",           // client | service | store | queue | external  → color bar
      x: 330, y: 170,            // box CENTER in the 760×340 graph viewBox (box is 150×58)
      role: "Owns the read path",// one sentence, shown in the Inspect tab
      ref: { file: "users", lines: [1, 14] }   // optional: code shown in Inspect
    }
  },
  links: [ { id: "api-db", a: "api", b: "db", label: "SQL" } ],  // undirected lines
  sequence: ["client", "api", "cache", "db"],  // lifeline order (left → right)
  views: [ { id: "graph", label: "Diagram" }, { id: "sequence", label: "Sequence" } ],
  code: {                        // real excerpts, never paraphrased
    <fileKey>: { file: "src/users.ts", start: 40, src: `...` }  // start = real first line number
  },
  tracks: {                      // scenarios: happy path, failure, edge case
    <trackId>: { label: "Cache miss", steps: [ Step, ... ] }
  }
};
```

### Step

```js
{
  title: "Read the source of truth",          // ≤ 6 words, imperative or event-style
  narration: "The API queries Postgres.",      // ≤ 2 short sentences; read aloud via aria-live
  nodes: ["api", "db"],                        // highlighted boxes (others dim)
  links: ["api-db"],                           // animated lines
  error: ["db"],                               // optional: boxes drawn in error color
  packet: { from: "api", to: "db",             // a dot that travels the link
            label: "SELECT …",                 // what is on the wire
            tone: "data" },                    // "" (request) | data | async | error
  code: { file: "users", lines: [6, 7, 8],     // 1-based, relative to that excerpt's `start`
          note: "Optional one-line annotation under the last highlighted line" },
  readouts: { latency: "18 ms", "db queries": 1 }, // merged cumulatively across steps
  why: ["Optional bullets for the Why tab. HTML allowed (<code>)."]
}
```

Rules:
- Every step must change something visible: a node, a link, a packet or a readout. If nothing changes, merge it into the previous step.
- Each step has exactly one `packet`, or none. A step without a packet is a local action, and the sequence view draws it as a note on the first active node's lifeline.
- Readouts are cumulative. Set a key once and it stays until a later step changes it. A changed value is highlighted, so readouts act as the "live instrument" for the run.
- The first step of every track should set every readout key, so they all appear from the start.

## Engine behaviour (already implemented)

| Feature | How it works |
| --- | --- |
| Stepper | `←`/`→`, Back/Next buttons, a range scrubber and an `n / N` counter. Home and End jump to the first and last step. |
| Play | Space or ▶ advances every `2400 / speed` ms and stops on the last step. Speed cycles 1× → 2× → 0.5×. |
| Scenarios | One segmented control per `tracks` key. `S` cycles through them. Switching resets to step 1. |
| Views | One button per `views` entry. Keys `1`–`9` switch views. The sequence view is generated from the current track's packets, so you never hand-draw it. |
| Inspect | Click or press Enter on a box to open the Inspect tab with its role and code. Click again or press Esc to close. |
| Packet | `<animateMotion>` runs from box edge to box edge. With reduced motion it is drawn at the midpoint instead. |
| Links | Active links show a marching-ants dash (`stroke-dashoffset` keyframes). This is disabled under `prefers-reduced-motion`. |
| Theme | Follows `prefers-color-scheme`, with a manual toggle that sets `data-theme`. The choice is stored in `localStorage` inside try/catch. |

## Adding a custom view

For a subject the graph and sequence views cannot show, such as a state machine, class diagram, array or tree, or pipeline lanes:

1. Add `{ id: "states", label: "States" }` to `views`.
2. Write a render function that returns an `<svg>` and reads `step()` for the current state. Use the `el()` helper and the existing CSS classes `.node`, `.active`, `.dim`, `.error`, `.link` and `.packet`, so color semantics stay consistent.
3. Register it: `RENDER.states = renderStates;`. The function goes inside the engine IIFE, next to `renderSequence`.
4. Put any extra per-step data the view needs straight on the step, e.g. `state: "PAID"`, `array: [3,1,4]`, `pointers: {i: 0, j: 2}`.

Sketch: a state machine view.

```js
function renderStates() {
  const s = step(), svg = el("svg", { viewBox: "0 0 760 340" }); defs(svg);
  for (const t of P.transitions) {              // [{from, to, label}]
    const a = P.states[t.from], b = P.states[t.to];
    const on = s.transition === `${t.from}->${t.to}`;
    el("path", { d: `M${a.x},${a.y} L${b.x},${b.y}`, class: "link" + (on ? " active" : ""), "marker-end": `url(#${on ? "arr-now" : "arr"})` }, svg);
  }
  for (const [id, st] of Object.entries(P.states)) {
    const g = el("g", { class: "node" + (s.state === id ? " active" : " dim") }, svg);
    el("rect", { class: "box", x: st.x - 60, y: st.y - 22, width: 120, height: 44, rx: 22 }, g);
    el("text", { x: st.x, y: st.y + 5, "text-anchor": "middle" }, g).textContent = id;
  }
  return svg;
}
RENDER.states = renderStates;
```

Sketch: an algorithm view, one array with pointers.

```js
function renderArray() {
  const s = step(), svg = el("svg", { viewBox: "0 0 760 200" }), w = 56;
  const x0 = (760 - s.array.length * w) / 2;
  s.array.forEach((v, k) => {
    const g = el("g", { class: "node" + ((s.hot || []).includes(k) ? " active" : "") }, svg);
    el("rect", { class: "box", x: x0 + k * w, y: 70, width: w - 6, height: 50, rx: 8 }, g);
    el("text", { x: x0 + k * w + (w - 6) / 2, y: 101, "text-anchor": "middle" }, g).textContent = v;
  });
  for (const [name, k] of Object.entries(s.pointers || {}))
    el("text", { x: x0 + k * w + (w - 6) / 2, y: 150, "text-anchor": "middle", class: "link-label" }, svg).textContent = `↑ ${name}`;
  return svg;
}
```

## "Try it yourself" sandbox

Add one only when the subject has real inputs that change the path, such as a cache hit or miss, auth valid or expired, an input size, or a feature flag. Keep it cheap:

- **Simplest form:** the scenario selector *is* the sandbox. Each input combination maps to a track.
- **Slightly richer form:** a small form with selects or toggles above the lab. A pure function maps its values to a track id and calls `setTrack(id)`. If the function needs to reach the engine, expose `window.primer = { setTrack, go }` at the end of the IIFE.
- **Algorithms:** an input box like "Array: 5,2,9,1". A pure function *generates* the steps by running the real algorithm with a recorder. Then set `P.tracks.custom = { label: "Your input", steps }` and call `setTrack("custom")`. Generating steps from a real run is more trustworthy than writing them by hand.

## Accessibility checklist

- Narration sits in an `aria-live="polite"` region, so screen readers hear each step.
- Boxes are focusable (`tabindex=0`, `role=button`) and Enter opens Inspect.
- Every control has a visible label or `aria-label`, and the keyboard legend sits under the stage.
- Color is never the only signal. Error steps also say what failed in the title and narration, and packets carry a text label.
- `prefers-reduced-motion` turns off the marching ants and the packet travel.
