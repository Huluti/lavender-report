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
##        make report ARGS="--country FR --year 2025 --month 5 --export csv"
## Override the container tool with COMPOSE_BIN=podman; an optional
## compose.<tool>.yaml (e.g. compose.podman.yaml) is layered on top.
COMPOSE_BIN ?= docker
DOCKER_ENV_FILE ?= .env
COMPOSE_FILES = -f compose.yaml $(wildcard compose.$(COMPOSE_BIN).yaml)
COMPOSE_CMD = $(COMPOSE_BIN) compose --env-file $(DOCKER_ENV_FILE) $(COMPOSE_FILES)
ARGS ?=

build:
	$(COMPOSE_CMD) build

report:
	$(COMPOSE_CMD) run --rm lavender-report $(ARGS)

.PHONY: agent build report
