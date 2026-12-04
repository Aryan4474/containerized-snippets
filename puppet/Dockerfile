# Small Debian image that carries Puppet + the Docker CLI.
# It talks to the host's Docker daemon through the mounted socket,
# so Puppet can configure the containers running on the Mac.
FROM docker:cli AS dockercli

FROM debian:12-slim
RUN apt-get update \
 && (apt-get install -y --no-install-recommends puppet-agent ca-certificates \
     || apt-get install -y --no-install-recommends puppet ca-certificates) \
 && rm -rf /var/lib/apt/lists/*
COPY --from=dockercli /usr/local/bin/docker /usr/local/bin/docker
WORKDIR /etc/puppet-code
