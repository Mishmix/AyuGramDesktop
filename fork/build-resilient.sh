#!/bin/zsh
# fork/build.sh for a repo on a flaky external disk: waits for the disk to come back after it drops off USB and
# resumes the incremental build (up to 10 tries). Stops at the first real compile error. Log stays on the internal disk.
# Usage: [LOG=...] build-resilient.sh [repo-dir]  -> BUILD_OK / BUILD_FAILED errors=N / DISK_GONE / GAVE_UP
REPO=${1:-${0:A:h:h}}
LOG=${LOG:-$HOME/Library/Logs/ayugram-fork-build.log}
for try in {1..10}; do
  for i in {1..90}; do [[ -d $REPO/Telegram ]] && break; sleep 20; done
  [[ -d $REPO/Telegram ]] || { echo "DISK_GONE try=$try"; exit 2; }
  echo "=== try $try $(date +%H:%M)" >> $LOG
  "$REPO/fork/build.sh" "$REPO" >> $LOG 2>&1 </dev/null && { echo "BUILD_OK try=$try $(date +%H:%M)"; tail -1 $LOG; exit 0; }
  sleep 15
  if [[ -d $REPO/Telegram ]]; then
    n=$(tr -d '\r' < $LOG | grep -cE " error: |fatal error:")
    echo "BUILD_FAILED try=$try errors=$n $(date +%H:%M) (log: $LOG)"; exit 1
  fi
  echo "disk dropped during try $try $(date +%H:%M)"
done
echo "GAVE_UP"; exit 3
