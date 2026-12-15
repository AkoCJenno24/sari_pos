# Sari POS development instructions

Read TASKS.md and STATUS.md before work. Follow the requested role and task. One implementation conversation edits the code at a time. Review conversations are read-only.

Build for Philippine sari-sari store owners. Target Android and iOS, with a future web owner dashboard. Start with a small phone layout, readable peso amounts, large controls and clear error messages. No Figma dependency.

- Use Flutter and Dart. Keep money in integer centavos. Test calculations separately from UI.
- Use fake data for the prototype. Do not collect real customer records or process real payments.
- Keep checkout usable offline. Avoid network dependencies for a local demo.
- Introduce Drift and SQLite at POS-002. Defer Supabase until local sale integrity is tested.
- Preserve existing work. Avoid unrelated changes. Ask the owner before changing agreed business behavior.
- For implementation tasks, format touched Dart files, run flutter analyze and flutter test, fix introduced issues and report unavailable checks honestly.
- As technical writer, update STATUS.md after implementation with changes, evidence, unresolved issues and next step. Never mark owner acceptance without user confirmation.
