FROM debian:bookworm-slim
ARG ERGCTL_VERSION=0.3.1
ARG ERGCTL_LINUX_SHA256=609c0269e3099c9475c1b1319f53ae9f3a31b73bab33e1f20d1c59d36e38cf66
RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates curl libcurl4 \
    && curl -fsSL "https://github.com/raydeoliveira/ergctl/releases/download/v${ERGCTL_VERSION}/ergctl-${ERGCTL_VERSION}-linux-x86_64.tar.gz" -o /tmp/ergctl.tar.gz \
    && echo "${ERGCTL_LINUX_SHA256}  /tmp/ergctl.tar.gz" | sha256sum -c - \
    && tar -xzf /tmp/ergctl.tar.gz -C /tmp \
    && install -m 0755 "/tmp/ergctl-${ERGCTL_VERSION}-linux-x86_64/ergctl" /usr/local/bin/ergctl \
    && rm -rf /tmp/ergctl.tar.gz "/tmp/ergctl-${ERGCTL_VERSION}-linux-x86_64" /var/lib/apt/lists/*
USER nobody
ENTRYPOINT ["ergctl", "mcp"]
