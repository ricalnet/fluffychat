#!/usr/bin/env bash

set -euo pipefail

IMAGE_NAME="fluffychat-privoss"
TAG="arm64"
REGISTRY="127.0.0.1:9503"
REPO="rical/privoss-chat"
LOCAL_IMAGE="${IMAGE_NAME}:${TAG}"
LOCAL_TAGGED="localhost/${LOCAL_IMAGE}"
REMOTE_IMAGE="${REGISTRY}/${REPO}:${TAG}"

log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $*"
}

error_exit() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] ERROR: $*" >&2
    exit 1
}

command -v podman >/dev/null 2>&1 || error_exit "podman tidak ditemukan di PATH"

if [[ ! -f "Dockerfile" && ! -f "Containerfile" ]]; then
    error_exit "Dockerfile/Containerfile tidak ditemukan di direktori $(pwd)"
fi

log "Building image: ${LOCAL_IMAGE}"
podman build -t "${LOCAL_IMAGE}" . || error_exit "Gagal build image"

log "Tagging ${LOCAL_TAGGED} -> ${REMOTE_IMAGE}"
podman tag "${LOCAL_TAGGED}" "${REMOTE_IMAGE}" || error_exit "Gagal tag image"

log "Pushing image: ${REMOTE_IMAGE}"
podman push "${REMOTE_IMAGE}" || error_exit "Gagal push image"

log "Selesai! Image ${REMOTE_IMAGE} berhasil di-build, di-tag, dan di-push."