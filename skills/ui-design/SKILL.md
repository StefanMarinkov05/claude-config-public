---
name: ui-design
description: "Owns all visual and interactive frontend work: concept, the anti-generic audit (why a UI looks templated or AI-made, and the direction that fixes it), type, colour, layout, motion, 3D, design tokens, the accessibility baseline, and paste-ready UI prompts. Use whenever a UI is built, restyled or critiqued, when something looks generic, boring or AI-made, or animation, 3D or visual polish is asked for. Not for throwaway UI variants answering one question (prototype), the code structure underneath (code-quality) or browser testing (website-testing)."
---

# UI design

Generic UI comes from defaulting on every axis at once. Distinctive UI comes from a deliberate concept executed consistently. Professionalism comes from restraint: few decisions, strongly committed.

**The owner's defaults**, where a brief leaves them open: modern Figma-style (generous whitespace, a confident type scale, soft depth, a crisp grid, one intentional accent per project); entertaining and alive, with motion as a first-class material spent in one signature place; responsive from mobile up, visible keyboard focus, and reduced motion respected (motion-rich never means motion-forced). The brief's own words always win.

## Step 0 - Ask first

Visual work is subjective. If mood, brand or the single signature idea is unspecified, ask the 1-3 questions that fill them before building; one clarifying round saves a full rebuild.

## Step 1 - Pick a concept before writing CSS

Write one sentence: "*This interface feels like ___ because the user is ___*" (e.g., "a well-organized lab notebook, because the user is analyzing experiments"). Every subsequent choice (type, color, spacing, motion) must serve that sentence. No concept → templated output, guaranteed.

Derive a direction from the domain, not from fashion: a finance tool can borrow from ledgers and print typography; a music app from album art and stage lighting; a dev tool from terminals and blueprints. Steal from adjacent physical/print worlds - that's where distinctiveness lives, since every web app already looks like every other web app.

### Step 1b - Audit the plan before writing code

Work in two passes, and put a gate between them. First write a compact plan, not prose: **Color** (4-6 named hex values), **Type** (the faces and their roles), **Layout** (one or two sentences, plus an ASCII wireframe if comparing options - include alignment: left, centered, justified), **Principles** (what makes this page specifically this page).

Then, before any CSS: **re-derive the plan from a generic version of the same brief and see whether you land somewhere similar.** If you would have produced this same palette and type pairing for any dashboard / any landing page / any shop, that part is a default wearing the brief's clothes. Revise it, and say what changed and why.

This is the same discipline as a verification gate: the check has to be capable of failing. A plan that "looks distinctive" without that comparison has not been audited, it has been admired. Only once the plan survives it should code start - and then the code follows the revised plan, not the original.

## Step 2 - The anti-generic audit

Never ship all the defaults together. The older recognisable template is: Inter/system font + purple-to-blue gradient + centred hero + three feature cards with icons + rounded-2xl + soft shadows + emoji bullets. **The tells rotate**: read `references/anti-generic-current.md` (dated) before writing CSS, every time; recognising only the old cluster is how you ship the new one. All of them are legitimate for *some* brief; they are defaults rather than choices when they appear regardless of subject. Where the brief pins an axis down, follow it exactly; where it leaves an axis free, don't spend that freedom on a default.

The timeless rules:

- **Type**: never default-stack-only. Pick one distinctive display face + one workhorse text face (pairing contrast: serif+sans, mono+sans, high-contrast weights). Real typographic scale (e.g., 1.25 ratio), tight leading on headlines (1.05-1.15), generous on body (1.5-1.7). Type does more for distinctiveness per byte than anything else.
- **Color**: one committed accent + a disciplined neutral ramp beats a gradient. Neutrals should be tinted toward the accent (warm/cool), not pure gray. Check contrast (WCAG AA minimum, 4.5:1 body). If using gradients at all: subtle, same-hue-family, never purple-on-white hero.
- **Layout**: not everything centered. Use asymmetry, a real grid (12-col or a deliberate editorial grid), generous whitespace as a feature, and at least one confident large element (oversized headline, big number, full-bleed image). Density should match the domain - dashboards earn density, marketing earns air.
- **Depth & borders**: pick one language - flat with hairline borders, OR soft layered shadows, OR neo-brutalist hard offsets - and use it everywhere. Mixed depth languages read as templated.
- **Details**: consistent corner radius scale (pick 2 values, not 5), real icons from one set at one stroke weight, no emoji as UI, custom empty/loading/error states (these are where "delight" actually lands, because nobody expects effort there).

## Step 3 - Motion and delight, professionally

- Motion has a job: orient (where did that come from), confirm (it worked), or reveal hierarchy. Decorative-only motion is noise.
- 150-250ms for micro-interactions, ease-out for entrances, ease-in for exits; spring physics only for playful brands. Everything respects `prefers-reduced-motion`.
- One signature moment per app maximum - a memorable transition or hover on the core action - executed superbly. Ten animations at 70% feel worse than one at 100%.
- Hover/focus/active states designed for every interactive element (focus visible - keyboard users exist; it's also a professionalism tell).

Libraries, 3D, performance budgets and artifact constraints: `references/motion-3d-stack.md`.

## Step 4 - System, not vibes

Encode decisions as tokens (CSS custom properties / theme object): color ramp, spacing scale (4 or 8px base), type scale, radii, shadows, durations. All values in components come from tokens - that's what makes the design *coherent*, and coherence is what reads as professional.

Components own their states: default, hover, focus, active, disabled, loading, error, empty. A component missing states is half a component.

**Watch selector specificity when writing the CSS.** It is easy to generate classes that silently cancel each other - a type-based selector (`.section`) fighting an element-based one (`.cta`) over the padding and margin between sections. The symptom is spacing that is right in isolation and wrong in composition, and it hides in the gap between source and rendered output. Structure the cascade so it does not undo your own spacing, and check the rendered result rather than trusting the stylesheet.

## Non-negotiable professional baseline

Semantic HTML (nav/main/button - not div-with-onclick), keyboard operability, visible focus, alt text, contrast AA, responsive from 320px up (design mobile and desktop as first-class, not desktop-shrunk), text zoom to 200% without breakage, real content tested (long names, empty lists, 0 and 10,000 items).

## Self-review before shipping

1. Cover the logo - could this be any product, or only this one? 2. Name the concept sentence - does each screen serve it? 3. Squint test - clear hierarchy: one primary action per view? 4. The template test - how many items from the anti-generic checklist did I actually break from? 5. Tab through it - fully keyboard usable? 6. Does the empty state show as much care as the hero?

## Building it

- **Artifact pages**: one self-contained file; read the claude-artifacts `guide` (topics `pages` and `design`) before writing. **Real projects**: the project's AGENTS.md and stack; components per code-quality.
- Comments carry the why (D7, global CLAUDE.md); a learning repo may opt in to more in its AGENTS.md.
- A prompt for building UI in another session or tool: `references/ui-prompt-template.md`. Fill every bracket from the brief; an unfilled template produces generic output.

## Hand-offs

Code structure → code-quality. Secrets and input handling → security-baseline. Testing the rendered UI → website-testing (live, in Brave via chrome-devtools-brave). Comparing throwaway variants → prototype.
