# Development workflow

Before opening a pull request:

```bash
dart format .
flutter analyze
flutter test
```

Suggested pull request checklist:
- [ ] Business logic is outside widgets.
- [ ] Inputs are validated and bounded.
- [ ] Unit tests cover normal and boundary cases.
- [ ] No secrets or unnecessary permissions were added.
- [ ] Accessibility labels and keyboard behavior were considered.
- [ ] Privacy impact was considered for any new data collection.
- [ ] README or feature notes were updated where needed.
