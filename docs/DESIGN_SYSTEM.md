# Nova Design System

## Principles
Clarity before decoration; calm density; purposeful motion; adaptive layouts; local-first privacy.

## Foundations
- Typography: Inter via google_fonts. Display 30–34/800; page title 22–26/800; section 18/800; body 14–16; metadata 12.
- Primary: electric violet seeded from #9275FF; supporting accent: muted indigo.
- Dark canvas: graphite #090A10; elevated surface #151722. Light canvas: #F5F5FA; surface: white.
- Spacing: 4 / 8 / 12 / 16 / 20 / 24 / 32.
- Radius: 12 / 16 / 20 / 24 / 28.
- Elevation: surface contrast first; avoid heavy shadows.
- Material 3 semantic color roles are used for readable state contrast.

## Components
- Cards: 20dp radius, minimal elevation, 14–22dp padding.
- Section headers: 18sp/800 with optional text action.
- List rows: clear title, subdued metadata, trailing edit/delete affordance.
- Chips: concise filter/action labels with selected state.
- Buttons: filled primary; tonal/outlined secondary.
- Empty states: icon, concise title, helpful explanation and contextual action.
- Progress: ring and weekly bars derived from persisted user data.

## Motion
- Page transitions: 220ms AnimatedSwitcher.
- Focus/progress state changes use Material progress animation.
- Avoid decorative continuous animation and blur-heavy surfaces.

## Responsive
- Under 760dp: Material 3 bottom navigation.
- 760dp and above: NavigationRail; extended on wider layouts.
- Scrollable page content and keyboard-inset-aware task sheet.

## Accessibility
Material semantic controls, labeled icon buttons, readable text and touch-friendly targets. Color is not the only status signal.

## Privacy
SharedPreferences stores a local JSON workspace. No account or remote sync. Notification scheduling is not enabled; its preference is persisted for future integration.
