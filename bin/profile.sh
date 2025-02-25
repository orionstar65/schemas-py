#!/bin/bash

# Exit if any of the intermediate steps fail
set -e

read APP_NAME APP_VERSION <<< $(poetry version)
echo "---"
echo "appVersion: $APP_VERSION"
echo "appName: $APP_NAME"
echo "---"

export APP_NAME
export APP_VERSION

# gcloud Variables / Login
export CLOUDSDK_CORE_DISABLE_PROMPTS=1
export CLOUDSDK_CORE_PROJECT="${GCLOUD_PROJECT:-operations-214718}"
export CLOUDSDK_ARTIFACTS_LOCATION="us-central-1"
export CLOUDSDK_ARTIFACTS_REPOSITORY="pryon-python"
export GOOGLE_ARTIFACT_REGISTRY="us-docker.pkg.dev"

# poetry Environment
export POETRY_VIRTUALENVS_IN_PROJECT=true
export POETRY_SYSTEM_GIT_CLIENT=true
export POETRY_REPOSITORIES_INTERNAL_URL="https://${GOOGLE_ARTIFACT_REGISTRY}/${CLOUDSDK_CORE_PROJECT}/${CLOUDSDK_ARTIFACTS_REPOSITORY}"


function check_return {
    retval=$?
    if [ $retval -ne 0 ]; then
        echo "Error: $retval"
        exit $retval
    fi
}


function login {
    gcloud auth activate-service-account \
        --key-file="${GOOGLE_APPLICATION_CREDENTIALS}"
}


# ! Configure any secret environment variables here
function bitbucket_secrets {
    mkdir -p "/var/secrets/gcloud/pryon-helm2"

    # gcloud credentials
    echo "${SA_PRYON_HELM2_GCLOUD_API_KEYFILE}" |
        base64 --decode > "/var/secrets/gcloud/pryon-helm2/credentials.json"

    export GOOGLE_APPLICATION_CREDENTIALS="/var/secrets/gcloud/pryon-helm2/credentials.json"

    # list secrets
    ls -R /var/secrets
}


if [ $CI ]; then
    export PATH="/usr/bin:$PATH"
    bitbucket_secrets
    login
fi

export check_return
