# Coding Style

## Immutability

Create new objects instead of mutating existing ones:

```
// Pseudocode
WRONG:  modify(original, field, value) → changes original in-place
CORRECT: update(original, field, value) → returns new copy with change
```

Rationale: Immutable data prevents hidden side effects, makes debugging easier, and enables safe concurrency.

## File Organization

Prefer a few deep modules over many small files:
- High cohesion, low coupling
- 800 lines max per file
- Extract code into its own module only when that module passes the deletion test
- Organize by feature/domain, not by type

## Error Handling

Handle the errors that can actually occur, and skip handling for cases that cannot happen:
- Handle each error explicitly, at the level that can act on it
- Provide user-friendly error messages in UI-facing code
- Log detailed error context on the server side
- Never silently swallow errors

## Input Validation

ALWAYS validate at system boundaries:
- Validate all user input before processing
- Use schema-based validation where available
- Fail fast with clear error messages
- Never trust external data (API responses, user input, file content)

## Naming Conventions

Follow the language's own convention where it has one, such as PEP 8 for Python. Otherwise:

- Variables and functions: `camelCase` with descriptive names
- Booleans: prefer `is`, `has`, `should`, or `can` prefixes
- Interfaces, types, and components: `PascalCase`
- Constants: `UPPER_SNAKE_CASE`
- Custom hooks: `camelCase` with a `use` prefix

## Code Smells to Avoid

### Deep Nesting

Prefer early returns over nested conditionals once the logic starts stacking. Keep nesting to 4 levels or fewer.

### Magic Numbers

Use named constants for meaningful thresholds, delays, and limits.

### Long Functions

Split large functions into focused pieces with clear responsibilities. Keep functions under 50 lines.
