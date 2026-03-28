FROM node:20.4-bullseye

# --- additional binary dependencies ---
# RUN apt-get update && \
#     apt-get install -y --no-install-recommends \
#         ca-certificates \
#         curl \
#         jq \
#         git \
#         make \
#     && apt-get clean \
#     && rm -rf /var/lib/apt/lists/*

# RUN mkdir -p -m 0700 ~/.ssh \
#     && ssh-keyscan github.com >> ~/.ssh/known_hosts

# install uv and python:
WORKDIR /docker-caching
COPY --from=ghcr.io/astral-sh/uv:latest /uv /bin/uv

ENV UV_PYTHON=3.13
ENV PATH="/root/.local/bin:$PATH"

RUN --mount=type=cache,target=/root/.cache/uv \
    uv python install ${UV_PYTHON}

# install python dependencies:
COPY pyproject.toml uv.lock ./

ENV UV_LINK_MODE=copy
ENV VIRTUAL_ENV=/docker-caching/.venv
ENV PATH="$VIRTUAL_ENV/bin:$PATH"

RUN --mount=type=cache,target=/root/.cache/uv \
    uv venv .venv && \
    uv sync --frozen --active

# inhstall node dependencies:
WORKDIR /docker-caching/tests/e2e
COPY tests/e2e/package.json tests/e2e/package-lock.json ./

ENV NODE_ENV="development"
# NODE_PATH is optional...
ENV NODE_PATH="/docker-caching/tests/e2e/node_modules"
ENV PATH="$NODE_PATH/.bin:$PATH"
ENV NPM_CONFIG_UPDATE_NOTIFIER=false

RUN --mount=type=cache,target=/root/.npm \
    npm ci

WORKDIR /docker-caching
# if, we don't need to deliver our image production ready 
# no need to `COPY . .`
# in CI pipeline we can can share with container our checked in folder (pwd)
# as bind-mount.
