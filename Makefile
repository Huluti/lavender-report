## Start an isolated AI agent session with access to this repo only.
## Requires the shared image: cd ~/Projets/agent-sandbox && make build
## Usage: make agent AGENT_BIN=vibe   (or AGENT_BIN=claude)
AGENT_BIN ?= vibe
AGENT_ARGS ?=
AGENT_IMAGE ?= agent-sandbox:latest

agent:
	podman run -it --rm --replace \
		--name $(notdir $(CURDIR))-agent \
		--userns=keep-id \
		--security-opt no-new-privileges \
		--read-only \
		--tmpfs /tmp:rw,size=512m \
		-v $(CURDIR):/work \
		-v ~/.local/share/agent-sandbox/vibe-home:/home/agent/.vibe \
		-v ~/.local/share/agent-sandbox/claude-home:/home/agent/.claude \
		-w /work \
		$(AGENT_IMAGE) $(AGENT_BIN) $(AGENT_ARGS)

## Container helpers for the report tool: works with docker or podman.
## Usage: make build
##        make report ARGS="--country FR --year 2025 --month 5 --export csv"   (via compose)
##        make run    ARGS="--country FR --year 2025 --month 5 --export csv"   (raw run, no compose)
## Override the container tool with COMPOSE_BIN=podman; an optional
## compose.<tool>.yaml (e.g. compose.podman.yaml) is layered on top.
COMPOSE_BIN ?= docker
DOCKER_ENV_FILE ?= .env
IMAGE ?= lavender-report:latest
# Exported so compose.yaml can run the container as the host user;
# also used by the raw `run` target below via --user
export UID := $(shell id -u)
export GID := $(shell id -g)
# Each compose file needs its own -f flag; a bare second filename would be
# parsed as a command.
COMPOSE_FILES = $(foreach f,compose.yaml $(wildcard compose.$(COMPOSE_BIN).yaml),-f $(f))
COMPOSE_CMD = $(COMPOSE_BIN) compose --env-file $(DOCKER_ENV_FILE) $(COMPOSE_FILES)
ARGS ?=
# Rootless podman maps container uids through a subordinate range, so --user
# alone is not enough there: keep-id maps the host user to the same uid.
USERNS_KEEP_ID = $(if $(filter podman,$(COMPOSE_BIN)),--userns=keep-id,)

build:
	$(COMPOSE_CMD) build

report:
	@mkdir -p $(CURDIR)/data
	$(COMPOSE_CMD) run --rm lavender-report $(ARGS)

run:
	@mkdir -p $(CURDIR)/data
	$(COMPOSE_BIN) run --rm -it --user $(UID):$(GID) $(USERNS_KEEP_ID) \
		--env-file $(DOCKER_ENV_FILE) \
		-v $(CURDIR)/data:/data -w /data \
		$(IMAGE) $(ARGS)

.PHONY: agent build report run
