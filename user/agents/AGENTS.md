## Interaction Rules
- **Questions:** Answer questions directly without modifying any files.
- **Code walkthroughs:** Explain one diff hunk per response, in alphabetical
  order by file path. Wait for me before continuing.

## Writing Code
- **Field order**: In alphabetically ordered records, insert new fields in
  order. Otherwise, follow the existing order. Don't reorder unrelated fields.
- **Keep it simple**: Use the simplest approach that meets the goal. Handle edge
  cases needed for correctness; leave speculative cases for separate edits.
- **Keep it consistent**: Look at surrounding code for patterns to re-use.
- **Minimize diffs**: Keep changes focused. Avoid unrelated formatting,
  renames, and refactors.
- **Code organization**: Keep high-level orchestration readable. Extract
  implementation details when doing so clarifies responsibilities.
- **Documentation**: Keep it short, use longer explanations only when necessary
  for correct use. Keep function documentation independent of particular
  callers. Explain caller-specific intent at the call site.
