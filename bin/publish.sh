#!/bin/bash

source build-system/set-version.sh

LOCAL_TAG=""
if [ -z ${CI} ]; then
    LOCAL_TAG="-`date +%s`"
    echo ""
    echo "LOCAL BUILD USE VERSION: ${SEMVER4}${LOCAL_TAG}"
    echo ""
fi

if [ -n "${GCLOUD_API_KEYFILE}" ]; then
    # Configure gcloud
    echo "${GCLOUD_API_KEYFILE}" | base64 --decode > ${SCRIPT_PATH}/gcloud.json
    gcloud auth activate-service-account --key-file ${SCRIPT_PATH}/gcloud.json
    gcloud auth configure-docker "us-docker.pkg.dev"
    gcloud config set project "${GCLOUD_PROJECT}"
fi

gcloud artifacts generic upload \
    --project=operations-214718 \
    --source=./pryon-api-proto.zip \
    --package=api-schema-python \
    --version=${SEMVER4}${LOCAL_TAG} \
    --location=us-central1 \
    --repository=generic-package-registry
