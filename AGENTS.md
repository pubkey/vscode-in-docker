# Version pinning

- Never use `latest` or other floating version aliases for dependencies, tools, images, runtimes, or GitHub Actions.
- Pin every version explicitly to an exact release. For GitHub Actions, pin to a full commit SHA.
- When updating a dependency, resolve and use a specific version rather than an unpinned or moving reference.
