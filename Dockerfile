FROM debian:bookworm-slim
ARG ERGCTL_VERSION=0.3.2
ARG ERGCTL_LINUX_SHA256=1cd20471b980b576063f1bdafd44469e5d7d1b345e5f5413d5b059c6e4f004f5
RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates curl libcurl4 \
    && curl -fsSL "https://github.com/raydeoliveira/ergctl/releases/download/v${ERGCTL_VERSION}/ergctl-${ERGCTL_VERSION}-linux-x86_64.tar.gz" -o /tmp/ergctl.tar.gz \
    && echo "${ERGCTL_LINUX_SHA256}  /tmp/ergctl.tar.gz" | sha256sum -c - \
    && tar -xzf /tmp/ergctl.tar.gz -C /tmp \
    && install -m 0755 "/tmp/ergctl-${ERGCTL_VERSION}-linux-x86_64/ergctl" /usr/local/bin/ergctl \
    && rm -rf /tmp/ergctl.tar.gz "/tmp/ergctl-${ERGCTL_VERSION}-linux-x86_64" /var/lib/apt/lists/*
USER nobody
ENTRYPOINT ["ergctl", "mcp", "--sim"]
