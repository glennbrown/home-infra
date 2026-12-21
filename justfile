export PATH := justfile_directory() + "/env/bin:" + env_var("PATH")

# Recipes
@default:
    just --list

bt := '0'
export RUST_BACKTRACE := bt
log := "warn"
export JUST_LOG := log

# pre-commit install
install-commit-hook:
    pre-commit install

# Ansible Galaxy Roles/Collections
ansible-galaxy-install:
    cd ansible && ansible-galaxy install -r requirements.yml --force

# Bootstrap a new host
bootstrap +HOST:
    ansible-playbook run.yml --tags bootstrap --limit {{ HOST }}

# Run/Builds
build HOST *TAGS:
    ansible-playbook run.yml --limit {{ HOST }} {{ TAGS }}

# Update Docker Compose on a host
compose +HOST:
    ansible-playbook run.yml --tags compose --limit {{ HOST }}

# Update Nginx vhosts
nginx-update +HOST:
    ansible-playbook run.yml --tags web,vhosts --limit {{ HOST }}

# Docker Container updates
docker-update:
    ansible-playbook docker.yml

package-update HOST="":
    #!/usr/bin/env sh
    if [ -n "{{ HOST }}" ]; then \
        ansible-playbook update.yml --limit "{{ HOST }}"; \
    else \
        ansible-playbook update.yml; \
    fi

# Ansible Vault Decrypt
ansible-vault ACTION *ARGS:
    ansible-vault {{ ACTION }} group_vars/all/vault.yml
