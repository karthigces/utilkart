# Architecture notes

## Dependency direction

Presentation -> Domain. Data implementations (when introduced) implement domain-facing contracts. Domain code should not import Flutter, Riverpod, GoRouter, or platform SDKs.

## Feature boundaries

Each feature owns its screens, widgets, models, and calculation rules. Shared code belongs in `core/` only when at least two features genuinely need it.

## State management

Use Riverpod for shared or asynchronous state and dependency injection. Local ephemeral form state may remain in a StatefulWidget when that is simpler. Avoid adding providers solely to wrap trivial local state.

## Navigation

All routes are defined centrally in `app/app_router.dart`. Features should not create their own global router.

## Monetization boundary

When ads and purchases are introduced, place them behind interfaces in a dedicated monetization module. Feature screens must not import AdMob or billing packages. A purchase entitlement must be validated through the platform purchase flow; a local boolean is not proof of purchase.

## Data and privacy

Do not persist health measurements by default. If history is later requested, make storage opt-in, explain retention, and provide deletion controls.
