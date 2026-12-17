# The one recipe for robotFarm's images, run unchanged by CI and by hand:
#
#   docker buildx bake                                            # every image, every platform
#   PLATFORMS=linux/amd64 docker buildx bake ubuntu-26-04-deploy  # one image, one platform
#   PUSH_CACHE=true docker buildx bake                            # also share the build cache
#
# Registry cache needs a docker-container builder.

repository_url      = "https://github.com/ajakhotia/robotFarm"
supported_platforms = ["linux/amd64", "linux/arm64"]

# Bump a digest with `docker buildx imagetools inspect <name>`.
base_images = [
  {
    name   = "ubuntu:24.04"
    digest = "sha256:168a88cc61bdd95c8f871e3903d4e0a525e340c2b28a70dadd6d1503ecc7c391"
  },
  {
    name   = "ubuntu:26.04"
    digest = "sha256:a8417def3fc37c2d8cf513fe69ef871d415a45a27847779fae461c5047710edd"
  },
]

variable "IMAGE_PREFIX" {
  default = "ghcr.io/ajakhotia/robotfarm"
}

# Comma-separated tags applied to every image.
variable "TAGS" {
  default = "local"
}

# Comma-separated platforms to build.
variable "PLATFORMS" {
  default = join(",", supported_platforms)
}

variable "PUSH_CACHE" {
  default = false
}

# The path segment naming a base image, such as ubuntu-24-04 for ubuntu:24.04.
function "image_slug" {
  params = [name]
  result = replace(replace(name, ":", "-"), ".", "-")
}

# The tag naming a platform set, such as amd64-arm64 for linux/amd64 and linux/arm64.
function "platform_tag" {
  params = [platforms]
  result = join("-", [for platform in platforms : split("/", platform)[1]])
}

function "image_repository" {
  params = [base_image, stage]
  result = "${IMAGE_PREFIX}/${image_slug(base_image.name)}/${stage}"
}

function "cache_repository" {
  params = [base_image, stage]
  result = "${IMAGE_PREFIX}/cache/${image_slug(base_image.name)}/${stage}"
}

group "default" {
  targets = ["images"]
}

target "images" {
  name = "${image_slug(base_image.name)}-${stage}"
  matrix = {
    base_image = base_images
    stage      = ["base", "deploy"]
  }

  context    = "."
  dockerfile = "docker/ubuntu.dockerfile"
  target     = stage
  platforms  = split(",", PLATFORMS)

  args = {
    BASE_IMAGE         = base_image.name
    BASE_DIGEST        = base_image.digest
    COMPILER_LAUNCHER  = "ccache"
    CUDA_ARCHITECTURES = "75-real;89-real;90"
  }

  tags = [for tag in split(",", TAGS) : "${image_repository(base_image, stage)}:${tag}"]

  # Each platform set has its own cache, so a single-platform push never evicts CI's.
  cache-from = [
    for platforms in concat([supported_platforms], [for platform in supported_platforms : [platform]]) :
    "type=registry,ref=${cache_repository(base_image, stage)}:${platform_tag(platforms)}"
  ]
  cache-to = PUSH_CACHE ? [
    "type=registry,ref=${cache_repository(base_image, stage)}:${platform_tag(split(",", PLATFORMS))},mode=max,image-manifest=true,oci-mediatypes=true"
  ] : []

  # Links the packages to the repository; GHCR reads the annotation, from the index when there is one.
  annotations = [
    "${length(split(",", PLATFORMS)) > 1 ? "index,manifest" : "manifest"}:org.opencontainers.image.source=${repository_url}"
  ]
  labels = {
    "org.opencontainers.image.source" = repository_url
  }
}
