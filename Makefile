SHELL := /bin/bash
ROOT  := $(shell dirname $(realpath $(firstword $(MAKEFILE_LIST))))
DATE  := $(shell date '+%Y%m%d-%H%M%S')

DOCKER_NAME    = openclaw
DOCKER_VERSION = 0.1

export DOCKER_BUILDKIT = 1

# -----------------------------------------------------------------------------
# default
# -----------------------------------------------------------------------------

.DEFAULT_GOAL = docker-run

# -----------------------------------------------------------------------------
# docker ops
# -----------------------------------------------------------------------------

.PHONY: docker-prune
docker-prune:
	@docker image prune --force

.PHONY: docker-build
docker-build: docker-prune
	@docker build \
		--network host \
		--progress plain \
		--tag "$(DOCKER_NAME):$(DOCKER_VERSION)" \
		.

.PHONY: docker-pull
docker-pull:
	@docker pull "$(DOCKER_NAME):$(DOCKER_VERSION)"

.PHONY: docker-push
docker-push:
	@docker push "$(DOCKER_NAME):$(DOCKER_VERSION)"

# -----------------------------------------------------------------------------
# docker run
# -----------------------------------------------------------------------------

.PHONY: docker-folders
docker-folders:
	@mkdir --parents --mode=777 "$(ROOT)/work/openclaw"

.PHONY: docker-run
docker-run: docker-folders
	@docker run \
		--name "openclaw" \
		--hostname "openclaw" \
		--network host \
		--read-only \
		--rm \
		--interactive \
		--tty \
		--volume "$(ROOT)/work/openclaw:/home/agent/.openclaw:rw" \
		"$(DOCKER_NAME):$(DOCKER_VERSION)"

