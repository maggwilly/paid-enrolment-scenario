#!/usr/bin/env bash
# Expected: 201, status CONFIRMED, erpSync.status SYNCED.
exec "$(dirname "$0")/enrol.sh" enrolled stu-001 tok-test-0001
