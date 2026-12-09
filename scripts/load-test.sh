#!/usr/bin/env bash
# Boots a 26.3 server with the built datapack, summons every boss, and fails on any load or runtime
# error. Usage: scripts/load-test.sh [workdir]   (needs Java 25 on PATH and a built .sandstone/output)
set -euo pipefail
cd "$(dirname "$0")/.."
. scripts/lib/check-log.sh
. scripts/lib/server-jar.sh
PACK=${PACK:-$PWD/.sandstone/output/datapack}
DIR=${1:-/tmp/yab-ci}

[ -f "$PACK/pack.mcmeta" ] || { echo "no built datapack, run the build first"; exit 1; }
mkdir -p "$DIR"; cd "$DIR"
fetch_server_jar
rm -rf world log.txt
mkdir -p world/datapacks
cp -r "$PACK" world/datapacks/yadv
echo eula=true > eula.txt
# A normal world, so the pack's worldgen runs too
printf '%s\n' level-seed=12345 pause-when-empty-seconds=0 > server.properties

# Commands go in through a fifo; the server's stdout goes to log.txt. timeout kills a server that
# hangs instead of stopping
rm -f in; mkfifo in
timeout 600 java -Xmx2G -jar server.jar nogui < in > log.txt 2>&1 &
PID=$!
exec 3> in
run() { printf '%s\n' "$@" >&3; }
for _ in $(seq 300); do
  grep -q 'Done (' log.txt && break
  kill -0 $PID 2>/dev/null || break
  sleep 1
done

if kill -0 $PID 2>/dev/null; then
  run 'datapack list enabled' 'forceload add -32 -32 31 31'
  sleep 3
  # Summon every boss on the surface, 12 blocks apart, and let the tick loops run with them
  x=-30
  for b in iceologer illusioner wildfire ominous_iceologer ominous_illusioner ominous_wildfire; do
    run "execute in minecraft:overworld positioned $x 0 0 positioned over motion_blocking_no_leaves run function yadventures-bosses:commands/summon/$b"
    x=$((x + 12))
  done
  sleep 10
  # Each should count 2 (normal + ominous); the real Illusioner has no yadventures.boss tag, only its clones
  run 'execute if entity @e[tag=yadventures.boss.iceologer]' \
    'execute if entity @e[type=minecraft:illusioner,tag=!yadventures-bosses.illusion]' \
    'execute if entity @e[tag=yadventures.boss.wildfire]'
  run 'reload'
  sleep 3
  run stop
fi
exec 3>&-
wait $PID || true

cat log.txt
echo '----'
fail=0
grep -q 'Done (' log.txt || { echo 'server did not finish starting'; fail=1; }
grep -q 'file/yadv' log.txt || { echo 'datapack not enabled'; fail=1; }
passed=$(grep -c 'Test passed. Count: 2$' log.txt || true)
[ "$passed" = 3 ] || { echo "expected 2 of each boss alive after 10 s, $passed of 3 checks passed"; fail=1; }
# The yadventures:heart/* overrides have no parent without yAdventures, so vanilla skips them
if log_problems log.txt \
  | grep -Ev "Couldn't load advancements: \[(yadventures:heart/[a-z_]+(, )?)+\]$"; then
  echo 'errors or warnings in the log (above)'; fail=1
fi
[ $fail = 0 ] && echo 'load test passed'
exit $fail
