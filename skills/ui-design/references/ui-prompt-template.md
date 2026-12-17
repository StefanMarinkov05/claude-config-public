# Paste-ready UI prompt

<!-- Moved from ui-design SKILL.md 2026-12-17. -->

When the owner wants to generate UI in another Claude Code session or chat, produce a complete prompt they can paste. Good UI prompts are specific about subject, mood, motion, and constraints - vague prompts yield the templated defaults. Template:

```
Build [component/page]: [one-line subject + its single job].

Aesthetic: [modern figma-style / specific direction]. Palette: [4-6 named hex or a described direction]. Type: [display face + body face + role]. Signature element: [the one memorable thing].

Motion: [specific - e.g. "page-load stagger on hero, scroll-triggered reveal on sections, hover lift on cards"; name the library: Framer Motion / GSAP]. Respect prefers-reduced-motion.

3D (if any): [what, where, why it earns its place]. R3F + drei, glTF, lazy-loaded, static fallback.

Stack: [the project's framework / React / plain HTML]. TypeScript strict. Responsive to mobile. Visible focus states. Comments carry the why only [or: pedagogical comments - learning repo].

Do NOT: ship the current AI-default look clusters (paste the current list from ui-design `references/anti-generic-current.md` - it rotates); over-animate; block first paint with 3D.
```

Fill every bracket from the actual brief before handing it over - an unfilled template produces generic output. If the brief is thin, ASK the 1-3 questions needed to fill subject/mood/signature first (elicitation pattern).
