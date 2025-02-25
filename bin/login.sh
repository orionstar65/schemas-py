#!/bin/bash

# Use Bash source if exists for source in bash, else fallback
if [ -n "${BASH_SOURCE}" ]; then
	SCRIPT_PATH=$(dirname $(realpath "${BASH_SOURCE[0]}"))
else
	SCRIPT_PATH=$(dirname $(realpath "$0"))
fi

if [ -n "${GCLOUD_API_KEYFILE}" ]; then
    # Configure gcloud
    echo "${GCLOUD_API_KEYFILE}" | base64 --decode > ${SCRIPT_PATH}/gcloud.json
    gcloud auth activate-service-account --key-file ${SCRIPT_PATH}/gcloud.json
    gcloud auth configure-docker "us-docker.pkg.dev"
    gcloud config set project "${GCLOUD_PROJECT}"
    export GOOGLE_APPLICATION_CREDENTIALS=${SCRIPT_PATH}/gcloud.json
fi