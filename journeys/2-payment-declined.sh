#!/usr/bin/env bash
# Expected: 422 PAYMENT_DECLINED, and a DELETE of the booking in the journal of the simulator.
exec "$(dirname "$0")/enrol.sh" declined stu-001 tok-test-declined
