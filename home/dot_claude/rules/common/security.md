# Security Guidelines

## Before Committing

Every commit: no hardcoded secrets (API keys, passwords, tokens), and error messages don't leak sensitive data.

When the change touches web endpoints, authentication, or user input, also check:
- User input is validated
- Queries are parameterized (no SQL injection)
- Rendered HTML is sanitized (no XSS)
- State-changing endpoints have CSRF protection
- Authentication and authorization are enforced
- Public endpoints are rate limited

## Secret Management

- Never hardcode secrets in source code; use environment variables or a secret manager.
- Validate that required secrets are present at startup.
- Rotate any secret that may have been exposed.

## When You Find a Security Issue

Stop the current work, review it with the **security-reviewer** agent, and fix critical issues before continuing. Rotate any exposed secrets, and check the rest of the codebase for the same flaw.
