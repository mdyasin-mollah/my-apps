# Nova UI — Design System

## Principles

1. Clarity first — hierarchy should be obvious before decoration.
2. Calm density — use generous spacing and avoid visual noise.
3. Motion with purpose — transitions should explain state, not distract.
4. Adaptive by default — mobile and larger screens share the same visual language.
5. Reusable primitives — cards, actions, stats and navigation should compose consistently.

## Visual language

- Primary: electric violet
- Secondary accent: cool blue
- Dark canvas: near-black graphite
- Light canvas: cool off-white
- Corner system: 12 / 16 / 24 / 28
- Typography: Inter
- Elevation: mostly expressed through contrast and surface changes rather than shadows

## Navigation

- Compact screens: Material 3 NavigationBar
- Wide screens: floating navigation rail shell
- Page changes use a short AnimatedSwitcher transition

## Component roadmap

- [x] App shell
- [x] Theme switching
- [x] Responsive navigation
- [x] Dashboard hero
- [x] Stats
- [x] Quick actions
- [x] Activity timeline
- [ ] Authentication
- [ ] Remote data layer
- [ ] Firebase/Crashlytics
- [ ] Notifications
- [ ] Settings
