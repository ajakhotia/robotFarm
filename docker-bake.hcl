# Builds every stage of docker/ubuntu.dockerfile on every operating system:
#
#   docker buildx bake                          every image
#   docker buildx bake deploy                   the deploy stage on every operating system
#   docker buildx bake ubuntu-26-04-deploy      the deploy stage on one operating system
#
# The images are named <REGISTRY>/<os>/<stage>:<tag>.


variable "REGISTRY" {
  default = "ghcr.io/ajakhotia/robotfarm"
}

# Where layer caches live. It is separate from REGISTRY so that a build which pushes its image
# elsewhere still reads the caches on GHCR.
variable "CACHE_REGISTRY" {
  default = "ghcr.io/ajakhotia/robotfarm"
}

# Whether to read the layer caches. Set it to false when offline, so the build does not wait on them.
variable "CACHE_FROM" {
  default = true
}

# The branch whose layer caches are read first and written by PUSH_CACHE:
#   Set:           CACHE_BRANCH
#   Unset on CI:   the pull request source branch or pushed branch
#   Unset locally: main
variable "CACHE_BRANCH" {
  default = ""
}

# The tag of an image built on a developer machine.
variable "TAG" {
  default = "local"
}

# The operating systems to build every stage on. Each image is passed to the dockerfile as OS_IMAGE;
# its digest fixes the exact upstream image.
variable "OS_IMAGES" {
  default = [
    {
      name  = "ubuntu-24-04"
      image = "ubuntu:24.04@sha256:168a88cc61bdd95c8f871e3903d4e0a525e340c2b28a70dadd6d1503ecc7c391"
    },
    {
      name  = "ubuntu-26-04"
      image = "ubuntu:26.04@sha256:a8417def3fc37c2d8cf513fe69ef871d415a45a27847779fae461c5047710edd"
    },
  ]
}


# GitHub Actions sets these five environment variables, and bake reads them by name.
# On a developer machine they are unset and the defaults apply.

# Whether this is a CI run: true on GitHub.
variable "CI" {
  default = false
}

# The full hash of the commit being built.
#   Example: 3912f8c0a1b2c3d4e5f60718293a4b5c6d7e8f90
variable "GITHUB_SHA" {
  default = ""
}

# The branch, tag or pull request that started the run, as a full path that says which kind it is.
#   Branch:       refs/heads/main
#   Tag:          refs/tags/v1.2.3
#   Pull request: refs/pull/42/merge
variable "GITHUB_REF" {
  default = ""
}

# The source branch of a pull request:
#   Pull request:      feature/x
#   Branch or tag run: ""
variable "GITHUB_HEAD_REF" {
  default = ""
}

# The target branch of a pull request:
#   Pull request:      main
#   Branch or tag run: ""
variable "GITHUB_BASE_REF" {
  default = ""
}


# The processor architectures to build for, separated by commas.
# ARM64 is temporarily commented out until native ARM64 runner capacity is enabled:
#   default = CI ? "linux/amd64,linux/arm64" : ""
variable "PLATFORMS" {
  default = CI ? "linux/amd64" : ""
}


# Uploads layers to CACHE_BRANCH's local cache slot for one platform:
#   CACHE_BRANCH="$(git branch --show-current)" PUSH_CACHE=true PLATFORMS=linux/amd64 docker buildx bake deploy
variable "PUSH_CACHE" {
  default = false

  validation {
    condition     = CI || !PUSH_CACHE || contains(["linux/amd64", "linux/arm64"], PLATFORMS)
    error_message = "PUSH_CACHE takes one platform at a time. Set PLATFORMS to linux/amd64 or linux/arm64."
  }
}


# Sanitized human-readable branch tag component:
#   main:                  main
#   ajakhotia/docker-bake: ajakhotia-docker-bake
function "branch_tag_slug" {
  params = [branch]
  result = substr(trim(sanitize(replace(lower(branch), "/", "-")), "_.-"), 0, 120)
}

# Collision-free OCI-safe cache tag component for a branch:
#   main:      main
#   feature/x: feature_x-d052ed30
function "cache_branch_slug" {
  params = [branch]
  result = branch == "main" ? "main" : "${substr(sanitize(branch), 0, 63)}-${substr(sha256(branch), 0, 8)}"
}

# Branch name for a CI run:
#   Pull request:             GITHUB_HEAD_REF
#   Branch push or dispatch:  refs/heads/<branch> -> <branch>
#   Version tag:              ""
function "ci_branch" {
  params = []
  result = GITHUB_HEAD_REF != "" ? GITHUB_HEAD_REF : (
    substr(GITHUB_REF, 0, 11) == "refs/heads/" ? trimprefix(GITHUB_REF, "refs/heads/") : ""
  )
}

function "active_cache_branch" {
  params = []
  result = CACHE_BRANCH != "" ? CACHE_BRANCH : (CI ? ci_branch() : "main")
}

function "read_cache_branches" {
  params = []
  result = distinct(compact([active_cache_branch(), GITHUB_BASE_REF, "main"]))
}

function "branch_cache_ref" {
  params = [os_name, stage_name, kind, branch, platform]
  result = "${CACHE_REGISTRY}/${os_name}/${stage_name}:cache-${kind}-${cache_branch_slug(branch)}-${replace(platform, "/", "-")}"
}


# The tags an image gets, by where it is built:
#   Developer machine:         <TAG>, which is "local" unless set
#   CI, non-default branch/PR: <commit> and <branch-slug> (e.g. ajakhotia-docker-bake)
#   CI, main:                  <commit> and latest
#   CI, version tag:           <commit>, <major>.<minor>.<patch> and <major>.<minor>
function "semver_tags" {
  params = [image, version]
  result = concat(
    ["${image}:${version}"],
    length(split(".", version)) >= 2 ? ["${image}:${split(".", version)[0]}.${split(".", version)[1]}"] : [],
  )
}

function "tags" {
  params = [image]
  result = !CI ? ["${image}:${TAG}"] : concat(
    ["${image}:${GITHUB_SHA}"],
    ci_branch() != "" && ci_branch() != "main" ? ["${image}:${branch_tag_slug(ci_branch())}"] : [],
    GITHUB_REF == "refs/heads/main" ? ["${image}:latest"] : [],
    substr(GITHUB_REF, 0, 11) == "refs/tags/v" ? semver_tags(image, trimprefix(GITHUB_REF, "refs/tags/v")) : [],
  )
}


# The names that build one stage on every operating system.
group "base" {
  targets = [for os in OS_IMAGES : "${os.name}-base"]
}

group "throw-away-deploy" {
  targets = [for os in OS_IMAGES : "${os.name}-throw-away-deploy"]
}

group "deploy" {
  targets = [for os in OS_IMAGES : "${os.name}-deploy"]
}

# What a plain "docker buildx bake" builds.
group "default" {
  targets = ["base", "deploy"]
}


# One image for each pairing of an operating system with a stage, such as ubuntu-26-04-deploy.
target "image" {
  matrix = {
    os    = OS_IMAGES
    stage = ["base", "throw-away-deploy", "deploy"]
  }
  name = "${os.name}-${stage}"

  context    = "."
  dockerfile = "docker/ubuntu.dockerfile"
  target     = stage
  platforms  = PLATFORMS != "" ? split(",", PLATFORMS) : []

  args = {
    OS_IMAGE           = os.image
    COMPILER_LAUNCHER  = "ccache"
    CUDA_ARCHITECTURES = "75-real;89-real;90"
  }

  tags = tags("${REGISTRY}/${os.name}/${stage}")

  # Links the published image to its repository.
  labels = {
    "org.opencontainers.image.source" = "https://github.com/ajakhotia/robotFarm"
  }

  # Read branch-scoped caches with fallback to main and pre-branch-cache slots;
  # deploy carries the shared base and throw-away-deploy layers.
  cache-from = !CACHE_FROM ? [] : concat(
    flatten([
      for cached_stage in distinct(["deploy", stage]) : [
        for platform in (PLATFORMS != "" ? split(",", PLATFORMS) : [
          "linux/amd64",
          # "linux/arm64",
        ]) : [
          for branch in read_cache_branches() : [
            "type=registry,ref=${branch_cache_ref(os.name, cached_stage, "ci", branch, platform)}",
            "type=registry,ref=${branch_cache_ref(os.name, cached_stage, "local", branch, platform)}",
          ]
        ]
      ]
    ]),
    flatten([
      for cached_stage in distinct(["deploy", "base", stage]) : [
        for legacy_slot in ["amd64-arm64", "amd64"] :
        "type=registry,ref=${CACHE_REGISTRY}/cache/${os.name}/${cached_stage}:${legacy_slot}"
      ]
    ]),
  )

  # Version tags have no branch and skip cache export; mode=max includes intermediate stages.
  cache-to = CI ? (
    active_cache_branch() == "" ? [] : [
      for platform in split(",", PLATFORMS) :
      "type=registry,ref=${branch_cache_ref(os.name, stage, "ci", active_cache_branch(), platform)},mode=max,oci-mediatypes=true,image-manifest=true"
    ]
  ) : PUSH_CACHE ? [
    "type=registry,ref=${branch_cache_ref(os.name, stage, "local", active_cache_branch(), PLATFORMS)},mode=max,oci-mediatypes=true,image-manifest=true",
  ] : []
}
