FROM ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive

# Serveur de test : SSH + Python (requis par Ansible) + sudo
RUN apt-get update \
    && apt-get install -y --no-install-recommends openssh-server python3 sudo ca-certificates procps \
    && rm -rf /var/lib/apt/lists/* \
    && mkdir -p /run/sshd \
    && useradd -m -s /bin/bash ansible \
    && echo "ansible ALL=(ALL) NOPASSWD:ALL" > /etc/sudoers.d/ansible \
    && chmod 0440 /etc/sudoers.d/ansible

COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

EXPOSE 22 80
ENTRYPOINT ["/entrypoint.sh"]
