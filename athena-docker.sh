#!/usr/bin/env bash

set -e

function general_help {
    cat <<HELP
Usage:
  ./$(basename "$0") <command> [options]

Commands:
  start <image_tag> <git_ref> <domain>    Start Athena.
  stop                                   Stop Athena.
  restart <image_tag> <git_ref> <domain>  Restart Athena.
  run <docker compose cmd>               Run a Docker Compose subcommand.
  logs                                   Follow logs.
  logs-short                             Follow the most recent logs.
  cleanup                                Remove unused Docker images.
HELP
}

function download {
    local ref=$1 source=$2 target=$3
    local staging
    staging=$(mktemp "${target}.XXXXXX")
    if curl --fail --silent --show-error --location --output "$staging" \
        "https://raw.githubusercontent.com/ls1intum/Athena/$ref/$source"; then
        mv "$staging" "$target"
    else
        rm -f "$staging"
        return 1
    fi
}

function download_configuration {
    local ref=$1 file
    for file in docker-compose.prod.yml docker-compose.cofee.yml docker-compose.playground.prod.yml Caddyfile postgres-init.sql; do
        download "$ref" "$file" "$file"
    done

    mkdir -p module_text_cofee
    for file in traefik.docker.yml node_config.docker.yml init-mongo.js; do
        download "$ref" "modules/text/module_text_cofee/$file" "module_text_cofee/$file"
    done
}

function compose_cmd {
    export ATHENA_ENV_DIR="$PWD/athena-env"
    docker compose -f docker-compose.prod.yml -f docker-compose.playground.prod.yml -f docker-compose.cofee.yml "$@"
}

function start {
    local tag=$1 ref=$2 domain=$3
    download_configuration "$ref"
    printf 'Starting Athena image tag %s with configuration from %s\n' "$tag" "$ref"
    export ATHENA_TAG="$tag" ATHENA_DOMAIN="$domain"
    compose_cmd up -d --pull always --no-build --remove-orphans
}

case "${1:-}" in
    -h|--help)
        general_help
        exit 0
        ;;
    start|restart)
        if [[ $# -ne 4 || -z "$2" || -z "$3" || -z "$4" ]]; then
            general_help >&2
            exit 1
        fi
        ;;
    stop|run|logs|logs-short|cleanup) ;;
    *)
        general_help >&2
        exit 1
        ;;
esac

if [[ ! -d athena-env ]]; then
    printf 'Create an athena-env directory using https://github.com/ls1intum/Athena/tree/main/env_example as a template.\n' >&2
    exit 1
fi

subcommand=$1
shift
case "$subcommand" in
    start)
        start "$@"
        ;;
    stop)
        export ATHENA_TAG="${1:-${ATHENA_TAG:-}}" ATHENA_DOMAIN="${3:-${ATHENA_DOMAIN:-}}"
        compose_cmd stop
        ;;
    restart)
        ATHENA_TAG="$1" ATHENA_DOMAIN="$3" compose_cmd stop
        start "$@"
        ;;
    logs-short)
        compose_cmd logs -f --tail 1000
        ;;
    logs)
        compose_cmd logs -f
        ;;
    cleanup)
        docker image prune -a -f
        ;;
    run)
        compose_cmd "$@"
        ;;
esac
