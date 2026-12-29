#!/usr/bin/env bash
# Starts the four applications, already built, against the simulators of localhost:9090.
# Usage: run-local.sh <folder of the repository> <folder for logs and pids>
# The four secrets come from the environment. The simulators accept any value.
# Each application gets its own management port: they all default to 9876.
set -eu
repo=$1 out=$2
: "${STUDIO_APIKEY:?}" "${PROCESSOR_APIKEY:?}" "${FINERP_PASSWORD:?}" "${SAPI_CLIENTSECRET:?}"
mkdir -p "$out"
management=9876
for app in studio-sapi payments-sapi finerp-sapi enrollment-papi; do
  management=$((management + 1))
  QUARKUS_MANAGEMENT_PORT=$management java -Dstdout.encoding=UTF-8 -jar "$repo/apps/$app/target/quarkus-app/quarkus-run.jar" > "$out/$app.log" 2>&1 &
  echo $! > "$out/$app.pid"
done
