#!/usr/bin/env bash

set -euo pipefail

# Create private key
openssl genrsa -out "./keys/private.pem" 2048

# Create corresponding public key
openssl rsa -in "./keys/private.pem" -pubout -out "./keys/public.pem"
