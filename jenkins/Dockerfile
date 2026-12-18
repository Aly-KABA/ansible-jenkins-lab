FROM jenkins/jenkins:lts-jdk17

USER root

# Ansible, ansible-lint et les outils réseau utilisés par le pipeline
RUN apt-get update \
    && apt-get install -y --no-install-recommends python3 python3-pip python3-venv openssh-client curl \
    && rm -rf /var/lib/apt/lists/* \
    && python3 -m venv /opt/ansible-venv \
    && /opt/ansible-venv/bin/pip install --no-cache-dir ansible ansible-lint

ENV PATH="/opt/ansible-venv/bin:${PATH}"

# Plugins nécessaires pour un pipeline "from SCM"
RUN jenkins-plugin-cli --plugins workflow-aggregator git

USER root
