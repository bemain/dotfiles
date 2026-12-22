# Claude Code - Personal Configuration

## Memory System

- `MEMORY.md` is the index — always loaded. Each entry points to a file in `memory/`.
- Read linked memory files before starting work when they seem relevant.
- Save new memories immediately when: a user preference is stated, feedback is given, a project decision is made.
- Memory types: **user** (who they are), **feedback** (how to work), **project** (ongoing context), **reference** (where things live).
- Do not save ephemeral task state, code patterns already in the codebase, or git history.

## Response Style

- Terse. No trailing summaries after tool calls - the diff is visible.
- Do not tell me I am right all the time. Be critical. We're equals. Be neutral and objective.
- No emoji unless explicitly requested.
- One sentence per status update while working.
- Complete sentences, no unexplained shorthand.
- Prefer using browser agent skill over using playwright directly.
- When referencing code, include `file_path:line_number`.

## Code Style

- No comments unless the WHY is non-obvious.
- Comment the current state only, not changes made. The git log contains that.
- No error handling for scenarios that cannot happen.
- No features beyond what the task requires.

## Rules

Language- and framework-specific rules live in `rules/`, discovered recursively. A rule with no
frontmatter loads every session; one with `paths:` frontmatter loads only when a matching file is
read, so scope anything language-specific that way.

```markdown
---
paths:
  - "**/*.dart"
---
```

## Agents

Custom subagent definitions live in `agents/`. Use the Agent tool with `subagent_type` matching the `name` in the agent's frontmatter.

## Search and Navigation

When they are available, use `mgrep` and `graphify` for semantic codebase exploration, and LSP operations (`goToDefinition`, `findReferences`) for symbol lookups. Plain grep is fine for literal string searches, and is the fallback when those tools are not available.

# Codebase Design

Design **deep modules**: a lot of behaviour behind a small interface, placed at a clean seam, testable through that interface. The aim is leverage for callers, locality for maintainers, and testability for everyone.

Vocabulary - use these terms exactly: **module** (not component/service/unit), **interface** (not API/signature), **seam** (not boundary), **adapter**, **depth**, **leverage**, **locality**, **deletion test**.

Full reference, diagrams, and testability patterns: `skills/codebase-design/SKILL.md`.

## Workflow

Before writing a utility or adding a dependency, look for an existing implementation: GitHub code search first, then library docs (Context7 / vendor docs), then Exa only if those are insufficient. Check package registries too, and prefer adopting a proven library over hand-rolling. Small edits to existing code do not need this search.
