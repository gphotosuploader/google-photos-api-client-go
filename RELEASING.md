# Releasing

How to publish a new version of `google-photos-api-client-go` module. Only repository admins can do this: `v*` tags are protected, and the release workflow needs a maintainer's approval.

## What gets published

Pushing a `v*` tag runs the [Create Release](.github/workflows/create-release.yml) workflow.

[CHANGELOG.md](CHANGELOG.md) is written by hand and isn't generated. Each PR with user-facing changes adds an entry under `## Unreleased`.

## Steps

1. **Pick the version.** Follow [Semantic Versioning](https://semver.org/), based on what's under `## Unreleased` in `CHANGELOG.md`:
   - major: something removed or changed in a way that breaks existing contracts.
   - minor: new features or deprecations.
   - patch: only fixes and dependency updates.

2. **Prepare the release in a PR** titled `docs: prepare release vX.Y.Z`:
   - In `CHANGELOG.md`, rename `## Unreleased` to `## X.Y.Z` and add a new, empty `## Unreleased` above it.
   - Check that every user-facing change since the last release has an entry. `git log --oneline vPREVIOUS..main` lists them.
   - For a major release, add the migration steps to [UPGRADING.md](UPGRADING.md).

3. **Merge the PR**, and wait for the checks on `main` to pass.

4. **Tag `main` and push the tag:**

   ```sh
   git switch main && git pull
   git tag -a vX.Y.Z -m "Version X.Y.Z"
   git push origin vX.Y.Z
   ```

5. **Approve the deployment.** The workflow waits for approval on the `release` environment. Approve it from the workflow run in the Actions tab.

6. **Check the result:**
   - the [release page](https://github.com/gphotosuploader/google-photos-api-client-go/releases) has the files.
