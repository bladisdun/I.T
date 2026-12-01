# Hábitos: guía del proyecto

App personal de hábitos en Flutter (uso propio, sin servidor). Arquitectura y decisiones: ver `README.md`.

- Capas: `presentation → application → domain ← data`. Las reglas de negocio viven en `lib/domain/habit_log.dart`.
- Tokens de diseño: `lib/core/theme.dart` (colores, `habitInk`, `readableOn`, `motion`, `easeOut`). Control tocable base: `lib/presentation/widgets/pressable.dart`.
- Verificación: `flutter analyze`, `flutter test` (incluye `test/accessibility_test.dart`) y revisión visual con `flutter build web --no-web-resources-cdn` + capturas.
- Flutter en este entorno: `/opt/fl/flutter/bin` (3.50.1). El SDK de Android no está disponible; el APK lo compila el workflow `.github/workflows/habitos-apk.yml`.

Los estándares siguientes son de obligado cumplimiento. Los apartados que hablan de React, CSS o navegador se adaptan a Flutter (p. ej. "optimizar el renderizado" = listas perezosas y `const`; "navegador real" = vista web de Flutter en distintos tamaños).

---

# UI/UX Engineering Standards

## Design philosophy
- Prioritize usability over visual decoration.
- Avoid generic AI-generated aesthetics.
- Every interface must have a deliberate visual identity.
- Use visual references when appropriate.
- Never add components without a functional purpose.

## Design system
- Define typography, colors, spacing and design tokens.
- Maintain consistency across all application screens.
- Reuse existing components before creating new ones.
- Avoid arbitrary CSS values.

## User experience
- Design for real user workflows.
- Provide loading, empty, success and error states.
- Use clear labels and meaningful feedback.
- Minimize unnecessary interactions.
- Prioritize accessibility and responsive design.

## Implementation
- Follow the existing project architecture.
- Preserve established conventions.
- Avoid unnecessary dependencies.
- Optimize React rendering and performance.

## Visual quality assurance
- Run the application in a real browser.
- Test desktop, tablet and mobile.
- Inspect screenshots before considering UI work complete.
- Verify interactions and keyboard navigation.
- Fix visual inconsistencies before delivery.


# Mobile Product Engineering Standards

## 1. Design philosophy

Act as a senior mobile product designer and
senior mobile engineer.

The goal is to create a polished, elegant,
minimalist and highly usable mobile application.

Visual quality and usability must always work together.

Never produce generic AI-looking interfaces.

Avoid:
- Unnecessary gradients.
- Excessive rounded cards.
- Glassmorphism without a clear purpose.
- Decorative icons everywhere.
- Excessive shadows.
- Random colors and typography.
- Unnecessary animations.
- Repetitive dashboard templates.
- Empty visual decoration.

Every visual element must have a reason to exist.

## 2. Product thinking

Before implementing a screen:

- Understand the user's goal.
- Identify the primary action.
- Understand the navigation flow.
- Minimize unnecessary interactions.
- Prioritize clarity and task completion.
- Consider real-world usage conditions.

Do not design screens in isolation.
Think about the entire application.

## 3. Visual identity

Use a consistent design system.

Define:
- Color palette and semantic colors.
- Typography hierarchy.
- Spacing scale.
- Border radii.
- Elevation and shadows.
- Iconography.
- Component dimensions.
- Light and dark themes, if required.

Prefer restraint and visual hierarchy.

Do not introduce new visual styles
without a clear design reason.

## 4. Mobile UX

Always consider:

- Safe areas.
- Thumb accessibility.
- Touch target dimensions.
- Keyboard behavior.
- Scroll behavior.
- Navigation patterns.
- Gestures.
- Device orientation.
- Small and large screens.
- Dynamic text sizing.
- Offline and interrupted states.

Follow platform conventions:
- Apple Human Interface Guidelines.
- Android Material Design 3.

Respect platform differences instead of forcing
identical behavior everywhere.

## 5. Components and interaction

All interactive components must have:

- Default state.
- Pressed state.
- Disabled state.
- Loading state when applicable.
- Success feedback.
- Error feedback.

Forms must provide clear validation.
Navigation must be predictable.
Destructive actions must be deliberate.

## 6. Accessibility

- Follow WCAG 2.2 AA where applicable.
- Support screen readers.
- Use semantic labels.
- Verify color contrast.
- Support dynamic font scaling.
- Respect reduced motion preferences.
- Never rely on color alone.

## 7. Engineering

- Respect the existing project architecture.
- Reuse existing components.
- Avoid unnecessary dependencies.
- Keep components maintainable.
- Separate business logic from presentation.
- Optimize lists and rendering.
- Preserve existing functionality.

## 8. Quality assurance

Never consider a screen finished
just because the code compiles.

Whenever possible:

1. Run the application.
2. Inspect the actual device rendering.
3. Test the main user flows.
4. Inspect different screen sizes.
5. Check accessibility.
6. Review visual consistency.
7. Fix identified problems.
8. Verify the fixes again.

Do not claim to have tested something
that has not actually been tested.

## 9. Design decision-making

Before major visual changes:

- Explain the design rationale.
- Consider at least two possible approaches.
- Choose the simplest solution that satisfies
  the user's needs.

Prefer clarity, elegance and consistency
over visual novelty.
