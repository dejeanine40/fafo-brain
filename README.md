# FAFO Architect

An AI-powered legal self-help "war room" built with Flutter and Firebase.

Pick your battle from 20 legal arenas (illegal repossession, eviction defense,
debt collection, small claims, and more), describe what happened in plain
English, and the app's big-sister strategist persona builds you a personalized
strategy with a concrete 3-step action plan — powered by Gemini through
Firebase AI Logic.

> **Not legal advice.** FAFO Architect helps you get organized and understand
> your leverage. For legal advice, talk to a licensed attorney in your state.

## How it works

1. **Sign in** — email/password or Google, via Firebase Auth (`AuthGate` in
   `lib/main.dart`).
2. **Select your battle** — the dashboard grid lists the legal agents.
3. **Tell your story** — a bottom sheet collects your location and what
   happened, then saves the case to the `cases` collection in Cloud Firestore.
4. **Get your strategy** — `lib/services/strategy_service.dart` sends your
   story plus the persona prompts (`lib/modules/auto/repo_workflow.dart`) to
   Gemini and writes the result back to the case document.
5. **War room** — `StrategyScreen` streams the case doc and renders the
   strategy and its "Action Plan" steps as soon as they land. `MyCasesScreen`
   ("My Battles") lists all of your past cases.

## Project layout

| Path | What it is |
| --- | --- |
| `lib/main.dart` | App entry, auth gate, battle-selection dashboard |
| `lib/services/strategy_service.dart` | Gemini strategy generation via `firebase_ai` |
| `lib/strategy_screen.dart` | Live-streaming strategy view |
| `lib/my_cases_screen.dart` | Case history ("My Battles") |
| `lib/fafo_widgets.dart` | Shared persona UI components |
| `lib/theme/persona_theme.dart` | Persona copy (loading/success/error states) |
| `lib/modules/auto/repo_workflow.dart` | Persona prompt rules fed to the model |
| `functions/`, `fafo_brain/` | Firebase Functions / App Hosting scaffolding |

## Running it

```sh
flutter pub get
flutter run            # or: flutter run -d chrome
```

Requires a Firebase project with Authentication (Email + Google), Cloud
Firestore, and Firebase AI Logic enabled. Firebase config lives in
`lib/firebase_options.dart` (regenerate with `flutterfire configure` to point
at your own project).

Deploy the web build to Firebase Hosting:

```sh
flutter build web
firebase deploy --only hosting
```
