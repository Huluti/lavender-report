# LavenderReport: Python 3.15 + uv, from the official uv image.
# Build:  docker build -t lavender-report .
# Run:    docker run --rm -it --env-file .env -v "$PWD:/data" -w /data lavender-report --country FR
FROM ghcr.io/astral-sh/uv:python3.15-trixie-slim

WORKDIR /app

# Install dependencies first so this layer stays cached when only
# the source changes. --locked fails the build if uv.lock is stale.
COPY pyproject.toml uv.lock ./
RUN uv sync --locked --no-dev

COPY main.py cache.py fx_rates.py report_csv.py report_html.py ./

# Run as non-root. /data is the working directory at runtime: mount the
# project directory there so .env, .cache/ and the exported reports
# land on the host instead of inside the container.
RUN useradd --create-home --uid 1000 lavender \
    && mkdir /data \
    && chown lavender:lavender /data
USER lavender
WORKDIR /data

# When the container is run as the host user's uid (see compose.yaml), HOME
# may not resolve to a writable directory; point uv's cache and HOME at /tmp.
ENV HOME=/tmp UV_CACHE_DIR=/tmp/uv-cache

ENTRYPOINT ["uv", "run", "--project", "/app", "--no-sync", "/app/main.py"]
