# Contributing to robotFarm

Read [How it works](README.md#how-it-works) first, and set up a build as described in
[Compiling robotFarm](docs/compiling.md).

## Add a library or change a version

- **A recipe** is one file, `externalProjects/<Name>ExternalProject.cmake`. It calls
  `robot_farm_add_project`, whose options are documented in
  [cmake/robotFarmAddProject.cmake](cmake/robotFarmAddProject.cmake). Every recipe in that directory
  is part of the default build.
- **OS packages** the recipe needs go in [systemDependencies.json](systemDependencies.json), in a
  group named after the recipe.
- **A patch** goes in [patches/](patches). It applies only to the version the recipe pins, so check
  it whenever you change that version.
- **A Python wheel** needs the `WHEEL` option and commands that put the wheel in
  `<BINARY_DIR>/dist`. The helpers are in
  [cmake/robotFarmPython.cmake](cmake/robotFarmPython.cmake). Use the name PyPI uses and the
  upstream version followed by `+${ROBOT_FARM_WHEEL_LABEL}`. Add the package to the `robotfarm` group in
  [exampleProject/pyproject.toml](exampleProject/pyproject.toml) and to the list in
  [exampleProject/tests/test_robotfarm.py](exampleProject/tests/test_robotfarm.py), which checks that
  all the wheels import in one program.

When you change a version, update it in the README's [version table](README.md#versions) too.

## Release

Set the new version in `project()` in [CMakeLists.txt](CMakeLists.txt) before you tag it: `3.2.0` for
the tag `v3.2.0`. Every wheel's version ends in it, and that is how `uv` and `pip` see that a wheel
changed when its library did not. A release that keeps the old number leaves outdated wheels in its
users' environments, where they can crash.

## Check a change

Check the dockerfile and [docker-bake.hcl](docker-bake.hcl) without building:

```bash
docker buildx bake --print > /dev/null &&                                                          \
docker buildx bake --call=check
```

Build only your recipe and what it depends on with
[`ROBOT_FARM_REQUESTED_BUILD_LIST`](docs/compiling.md#choose-what-to-build).

Check that installing PyPI packages beside robotFarm's wheels brings in no second copy of a library:

```bash
docker run --rm --init --volume "${PWD}/tools:/tools:ro" <image>                                   \
  python3.14 /tools/checkWheelConflicts.py ultralytics open3d onnx
```

- `<image>` -> The image to check, such as `ghcr.io/ajakhotia/robotfarm/ubuntu-26-04/deploy:local`.

Continuous integration runs this check on every pull request, along with a full build on both Ubuntu
releases and a `find_package` of every installed CMake package. The steps are in
[.github/workflows/docker-image.yaml](.github/workflows/docker-image.yaml).

## Images and tags

[docker-bake.hcl](docker-bake.hcl) builds [docker/ubuntu.dockerfile](docker/ubuntu.dockerfile) for
each Ubuntu release. Images are named `ghcr.io/ajakhotia/robotfarm/<os>/<stage>:<tag>`. Continuous
integration publishes these tags:

| Tag | Published for |
|---|---|
| The full commit hash | Every build |
| The branch name, with `/` replaced by `-` | Pull requests and branches other than `main` |
| `latest` | `main` |
| `<version>` and `<major>.<minor>` | A release tag such as `v3.2.0` |

**NEVER** push an image under one of these tags by hand. Use a tag of your own, such as
`local-<name>`.

Pushing images needs write access to the registry. Sign in with the GitHub CLI:

```bash
gh auth refresh -h github.com -s write:packages &&                                                 \
gh auth token | docker login ghcr.io -u "$(gh api user -q .login)" --password-stdin
```

Build and push an image under your own tag:

```bash
bash scripts/normalize_repo_permissions.sh &&                                                      \
PLATFORMS=linux/amd64 TAG=<tag> docker buildx bake --builder robotfarm --push ubuntu-26-04-deploy
```

Upload the layers you built, so that others on your branch can reuse them:

```bash
bash scripts/normalize_repo_permissions.sh &&                                                      \
PLATFORMS=linux/amd64 CACHE_BRANCH="$(git branch --show-current)" PUSH_CACHE=true                  \
  docker buildx bake --builder robotfarm ubuntu-26-04-deploy
```

The other settings are described in [docker-bake.hcl](docker-bake.hcl).

## Update the Ubuntu images

[docker-bake.hcl](docker-bake.hcl) pins each Ubuntu image by its digest. Print the current ones:

```bash
docker buildx imagetools inspect ubuntu:24.04 | grep Digest &&                                     \
docker buildx imagetools inspect ubuntu:26.04 | grep Digest
```

Put the new digests in `OS_IMAGES`. Changing one rebuilds everything for that Ubuntu release.
