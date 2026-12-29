#!/usr/bin/env bash
# Sends one enrolment. Usage: enrol.sh <name> <studentId> <cardToken>
# ENROLLMENT_URL replaces the local address, for instance with the address of a gateway.
set -eu
name=$1 student=$2 token=$3
url=${ENROLLMENT_URL:-http://localhost:8082/api/enrollments}
run=$(date +%H%M%S)
curl -s -o - -w '\nHTTP %{http_code} in %{time_total}s\n' -X POST "$url" \
  -H 'Content-Type: application/json' \
  -H "X-Correlation-ID: corr-$name-$run" \
  -H "Idempotency-Key: enrol-$name-$run" \
  -d "{\"studentId\":\"$student\",\"classId\":\"cls-101\",\"paymentMethod\":{\"type\":\"CARD_TOKEN\",\"token\":\"$token\"}}"
