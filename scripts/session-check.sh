#!/usr/bin/env bash
#
# The repository's session check.  A repository may declare one check in its
# guide, so this wrapper runs the one thing a session has to know before it
# starts: the open issues that still carry no subsystem label or no type
# (`scripts/triage-issues.sh`).
#
# The changelog extractor now lives in the docext repository; its comparison
# against ctex-kit's committed changelogs runs in docext's CI, not here.
#
# Exit 0 silent, 2 when the check cannot run here, and 1 with one summary line
# per part that needs attention.

set -u

issues=$(bash scripts/triage-issues.sh 2>/dev/null)
issues_status=$?

if [ "$issues_status" -eq 2 ]; then
  exit 2
fi

if [ "$issues_status" -ne 0 ]; then
  numbers=$(printf '%s\n' "$issues" | awk '{ printf "%s%s", sep, $1; sep = ", " }')
  count=$(printf '%s\n' "$issues" | wc -l | tr -d ' ')
  printf '%s open issue(s) without a label or type: %s (run scripts/triage-issues.sh)\n' \
    "$count" "$numbers"
  exit 1
fi

exit 0
