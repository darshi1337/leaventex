FROM ubuntu:24.04

ARG DEBIAN_FRONTEND=noninteractive
ARG INSTALL_TEX=false

RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates \
    curl \
    git \
    build-essential \
    && rm -rf /var/lib/apt/lists/*

ENV PATH="/root/.elan/bin:${PATH}"

RUN curl --proto '=https' --tlsv1.2 -sSf \
    https://elan.lean-lang.org/elan-init.sh \
    | sh -s -- -y --no-modify-path --default-toolchain none

RUN if [ "$INSTALL_TEX" = "true" ]; then \
    apt-get update && apt-get install -y --no-install-recommends \
    texlive-latex-base \
    texlive-latex-recommended \
    && rm -rf /var/lib/apt/lists/*; \
    fi

WORKDIR /workspaces/leaventex
