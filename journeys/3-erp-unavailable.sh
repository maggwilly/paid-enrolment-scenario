#!/usr/bin/env bash
# Expected: 201, status CONFIRMED, erpSync.status PENDING, after the retries of the ERP call.
exec "$(dirname "$0")/enrol.sh" erpdown stu-003 tok-test-0001
