#!/private/var/herolte/ssh/bin/sh
# A/B of a 0/1 sysctl (third argument; default kern.hero_panel_sleep) with the screen off, on the phone itself (no Wi-Fi needed): PAIRS times SECONDS with 0 and
# SECONDS with 1, marking each change with its time in /private/var/tmp/hero-ab.txt (hero-power.txt has the current).
# Usage: hero-ab-reposo.sh [PAIRS] [SECONDS] [SYSCTL]. The sysctl is left at 0.
export PATH=/private/var/herolte/ssh/bin:/usr/sbin:/usr/bin:/sbin:/bin
PAIRS=${1:-3}
SECONDS_EACH=${2:-180}
OUT=/private/var/tmp/hero-ab.txt
K=${3:-kern.hero_panel_sleep}
STATE=${K%_*}_state
mark() { echo "$(date +%s) want=$1 state=$(hero-sysctl $STATE)" >> "$OUT"; }
echo "$(date +%s) start pairs=$PAIRS seconds=$SECONDS_EACH sysctl=$K" >> "$OUT"
i=0
while [ "$i" -lt "$PAIRS" ]; do
  for v in 0 1; do
    hero-sysctl $K $v > /dev/null || { echo "$(date +%s) cannot write $K" >> "$OUT"; exit 1; }
    mark $v
    sleep "$SECONDS_EACH"
    mark $v
  done
  i=$((i + 1))
done
hero-sysctl $K 0 > /dev/null
echo "$(date +%s) end" >> "$OUT"
