# Editing the configuration

**Separation of concerns**:
- `desktop` and `user/`: read the `README.md` file to understand what belongs in
  each directory. When adding new configuration values, ask yourself if they
  deserve general application-agnostic definition in `desktop/`. If they do then
  put personal preferences in option defaults. Within `user/` you can map these
  configuration values to application-specific values.
- We should not have non-application-specific files in the `user/` directory.

**Well-typed**: prefer adding custom types, for example in some cases we might
define our own enum for semantic operations within `desktop/`, and then map
these to an application-specific actions inside `user/`.

**Shell-level settings**: for settings that may be implemented by a Desktop
shell (e.g. Noctalia audio control commands), prefer defining these in
`desktop/shell.nix`, instead of in a domain specific `desktop/audio.nix` file.

**Comments**:
- prefer short comments to explain the high-level operations in a file.
- short examples of produced configuration lines can also be helpful.
- put a one-line comment at the top of any edited file to define the concern of
  the module.

**Alphabetical**: prefer that attribute keys are kept in alphabetical order.
