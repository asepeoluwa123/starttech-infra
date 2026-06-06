#!/bin/bash
set -e

cd "$(dirname "$0")/.."
cd terraform

terraform init

if [ -n "$BACKEND_IMAGE_TAG" ]; then
  terraform apply -auto-approve -var="backend_image_tag=$BACKEND_IMAGE_TAG"
else
  terraform apply -auto-approve
fi
