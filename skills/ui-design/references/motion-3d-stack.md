# Motion and 3D stack

<!-- Moved from ui-design SKILL.md 2026-12-17. Library versions age: check current docs before relying on an API detail. -->

- **Animation**: Framer Motion (React) for component/layout/gesture animation and orchestrated sequences; GSAP + ScrollTrigger for timeline and scroll-driven work; CSS transforms/transitions for cheap micro-interactions (hover, focus). Prefer transform/opacity (GPU-composited) over layout-triggering properties
- **3D**: React Three Fiber + drei (React) or raw Three.js; model loading via glTF/GLB (draco-compressed), `useGLTF`/loaders; lazy-load and code-split 3D so it never blocks first paint; provide a static/reduced fallback for reduced-motion and low-power devices
- **Performance discipline**: 3D and heavy animation are the biggest perf risks - budget them. Lighthouse-conscious: defer offscreen 3D, compress textures, cap devicePixelRatio, dispose geometries/materials, throttle scroll handlers. A beautiful site that janks is a failed site
- Claude chat artifacts (React) historically ran Three r128 (no OrbitControls, no CapsuleGeometry); check the claude-artifacts `guide` for what the current runtime allows before relying on either
