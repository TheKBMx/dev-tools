# 🛠️ dev-tools

This repository contains shared developer tooling used across multiple services, including Git automation scripts and a common Makefile. It standardizes how we manage feature branches, QA merges, and release tagging.

## 📦 Included Make Targets

The shared `Makefile` provides the following targets:

### `make start-feature your-feature-name`

- Creates a new `feature/your-feature-name` branch from `main`
- Switches to the new branch

### `make finish-feature your-feature-name`

- Merges `feature/your-feature-name` into `qa`
- Pushes the update to remote

### `make release`

- Merges qa into main
- Tags the current `main` branch with a SemVer version
- Version is auto updated based on the current version
- Must select what type of release it is for correct version.
- Pushes the release and tag to the remote repository

### `make tag-release`

- Tags the current `main` branch with a SemVer version
- Version is auto updated based on the current version
- Must select what type of release it is for correct version.
- Pushes the tag to the remote repository

### `make start-hotfix fix-name`

- Creates a new `hotfix/fix-name` branch from `main`
- Switches to the new branch

### `make release-hotfix fix-name`

- Merges `hotfix/fix-name` into `main` and `qa`
- Version is auto updated based on the current version
- Pushes the update to remote

### `make update-dev-tools`

- Updates the dev-tools submodule locally
- Optionally push changes

## 🧩 Integration Instructions

In each service repo:

1. Add this repo as a submodule:

   ```bash
   git submodule add https://github.com/TheKBMx/dev-tools.git .dev-tools
   ```

2. Include the shared Makefile in your project Makefile:

   ```makefile
   include .dev-tools/Makefile
   ```

3. Run `make` commands as usual:

   ```bash
   make start-feature name=my-new-feature
   ```

4. To update the shared tools:

   ```bash
   make update-dev-tools
   ```

## 🔐 Notes

- All scripts live in `./scripts/` and are automatically marked as executable.
- Do **not** modify this repo per project — instead, contribute improvements here for all teams to benefit.
- Each consuming project should pin to a specific commit or tag for stability.

## 🤝 Contributing

If you'd like to add a new script or Make target, open a PR with:

- A clear purpose
- Reusability across services
- Minimal assumptions about the host repo

---

Happy automating! 💻
