# Performance Optimization

## Model Selection Strategy

- **Opus**: the default for coding and other multi-step work.
- **Sonnet**: lighter, well-scoped tasks.
- **Haiku**: simple, high-volume tasks.

Check current prices before choosing a model on cost.

## Reasoning Depth

The effort level (`/effort` or `--effort`) sets reasoning depth, not prompt text or a token budget.

## Build Troubleshooting

Fix build failures directly, working from the full error output. Use the **build-error-resolver** agent only when the failure is large and separate from the current task.
