# Contributing to Starlight 
Thank you for helping improve Starlight Gen2. You can edit/modify the project for your personal use or to contribute to the Starlight Ecosystem.  
This guide takes a new contributor from a clean checkout to a pull request that is ready for review.  
  
## Before you start

Use the repository's `master` branch should you be modifying for personal use. The `master` branch only contains working and release-ready code. If you are helping to contribute back to Starlight, use the `dev` branch. Search the [existing issues](https://github.com/Nebula-Softworks/Starlight-Interface-Suite/issues) and pull requests before starting work. For a substantial change, create an addon in `/addon` to implement a new feature without affecting the base library.  
  
### Prerequisites

You need:

- [Git](https://git-scm.com/).
- [Rokit](https://github.com/rojo-rbx/rokit).
- [Stylua](https://marketplace.visualstudio.com/items?itemName=JohnnyMorganz.stylua) and [Selene](https://marketplace.visualstudio.com/items?itemName=Kampfkarren.selene-vscode) VSC extensions.
- PNPM and optionally, Python.

Do not install separate versions of Lune or Darklua for this project. Compatible versions are already pinned - newer versions may/will break CLI commands.

On Windows, inspect `%USERPROFILE%\.rokit\tool-storage` when troubleshooting the Rokit-managed CLI tools instead of relying on system-wide installs.


## Set up a clean checkout

```bash
git clone https://github.com/Nebula-Softworks/Starlight-Interface-Suite.git
cd Starlight-Interface-Suite
git switch dev # Use master for a stable build. Recommended for local/personal changes.
git pull --ff-only
```
  
Then, if you are trying to fix an issue, create a focused branch from the your local `dev` branch:  

```bash
git switch -c <type>/<issue-number><short-description>
```
For example: `git switch -c fix/42dropdown-focus` or `git switch -c feat/11autosave-configs`.  
  
| Branch Name | Description |
| --- | --- |
| `fix` | Fixing a bug or issue. Include the issue number. |
| `feat` | Adding a new feature, component, or user-facing capability. Include the issue number if it is from a suggestion. |
| `chore` | Maintenance, dependency updates, or project system changes like build files. |
| `refactor` | Cleanup without changing end-user behaviour. |
| `style` | Code cleanup/formatting; no production code change. |
| `docs`| Changes to documentation. |
    
Install Rokit Tools and PNPM Modules:

```bash
rokit install
pnpm install
```
  
If you do not have the sUNC Luau types file, you can ask for help in our discord server. We will provide you with a copy of it as well as how to install it for contributers new to Luau LSP.  

You may now begin editing the code and start you work/changes to the repository.  

## Repository structure

| Path | Purpose |
| --- | --- |
| `src/init.luau` | Starlight's Main Module. |
| `src/components/` | Main UI components and their behavior. |
| `src/elements/` | User Element components and their behaviour. |
| `src/themes/` | Built-in theme definitions. |
| `src/config/` | Configuration Module(s). |
| `src/Acrylic/` | Old Acrylic Module. Unused. |
| `src/utility/` | Shared runtime, filesystem, asset, persistence, and other helpers. |
| `src/Packages/` | Helper modules created by others. |
| `src/types.luau` | Shared Luau type definitions. |
| `test/` | Example Scripts. |
| `addons/` | Community made Addons for Starlight |
| `build/` | Compiler configuration used for release bundling |
| `rokit.toml` | Pinned contributor and CI toolchain. |
| `selene.toml` | Linter configuration. |
| `default.project.json` | Rojo project used for Studio development. Unused. |
| `build.project.json` | Rojo project used for generating an RBXM of the UI in `dist/`. |
| `package.json` | Project definition and CLI command entry points. |
| `assets/` | Repository-managed visual assets. |
| `.github/` | GitHub configuration. |

Folders and Files such as `dist/`, `node_modules/`, `sourcemap.json`, `pnpm-lock.yaml`, and `.vscode` are generated locally and ignored by Git. Do not commit them.

## Coding and documentation conventions

- Write Luau that follows the surrounding module's organization and naming.
- Use the default StyLua configuration.
- Keep the code compatible with the nonstrict Luau configuration in `.luaurc`. Add or preserve useful types where the surrounding API uses them.
- Do not bypass Selene warnings that arent ignored by `selene.toml` without a documented project-level reason.
- Keep components relatively focused and try to place shared behavior in `src/utility/` rather than duplicating it.
- Document public API changes and update `example.test.luau` when contributors need an example (unless it is for an addon).
- Update relevant comments, types, tests, and user-facing documentation in the same pull request as the behavior change.
- Avoid unrelated formatting or refactoring in a focused fix.  
  
Make sure your code follows all these guidelines before making your pull request.  
  
## Report a bug or propose a feature

Do not use a blank issue when a form applies:

- [Report a bug](https://github.com/Nebula-Softworks/Starlight-Interface-Suite/issues/new?template=bug_report.yml)
- [Propose a feature](https://github.com/Nebula-Softworks/Starlight-Interface-Suite/issues/new?template=feature_request.yml)

Include a minimal reproduction, environment details, relevant logs, and screenshots or recordings for visual bugs. Feature proposals should describe the problem, desired behavior, alternatives, and expected user impact.  

Do not report security vulnerabilities in a public issue.  

## Security vulnerabilities

Report suspected vulnerabilities privately through [GitHub's private vulnerability reporting form](https://github.com/Nebula-Softworks/Starlight-Interface-Suite/security/advisories/new). Include reproduction steps, affected versions or commits, impact, and any suggested mitigation. Allow the maintainers time to investigate before public disclosure.

## Compiling Changes

Generate a compiled version of `src/` with the commands defined in `package.json`

```bash
pnpm build
```

Your changes will be bundled into the result at `dist/Starlight.Interface.Suite.luau` and `dist/Starlight.Interface.Suite.rbxm`.  
  
If you require a version that updates dynamically for testing, you can use `dev-server` to generate a much less compressed file that will update upon a file in the repository being changed.
```bash
pnpm dev-server
```

A local url at `localhost:8642/dist/main.luau` will be setup to fetch mentioned dynamically updating file.  

## Commits and pull requests

1. Branch from an up-to-date `dev` branch and keep the branch limited to one issue or coherent change where possible.
2. Write commit messages professionally and with common sense. Describe the changes you've made in a short and coherent way. 
3. Rebase or merge the latest `dev` branch when needed to resolve conflicts, without rewriting other contributors' work.
4. Open the pull request against `dev`. Complete the selected pull request template with the change, user impact, validation, compatibility notes, screenshots for UI changes, and any follow-up work.
5. Link the pull request to its issue with a closing keyword, for example `Closes #42`. Use `Refs #42` when the pull request should not close the issue.
6. Respond to review feedback. Prefer follow-up commits during active review; maintainers may squash when merging.

## Licensing and attribution

Starlight is licensed under the CC-BY-NC 4.0 License. By contributing, you agree your contributions are licensed under the same terms.

The repository does not currently define a Contributor License Agreement or Developer Certificate of Origin sign-off requirement. No additional contributor sign-off is required at this time.

Do not submit AI Slop. Your work will be credited by default and you will be mentioned in the next GitHub release. If you do not wish for attribution/credit, you may request so in the pull request before it is closed/deleted.  