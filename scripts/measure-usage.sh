#!/usr/bin/env bash
# Sample CPU and memory per container in the platform namespaces with metrics-server
# (D-090, D-093, D-094), then print p95 CPU and peak memory per container, with the values the
# sizing rule gives (D-092: CPU request = p95 + 20%; memory request = limit = peak + 20%).
# Run from Git Bash: ./scripts/measure-usage.sh [minutes]   (default 10; one sample every 15 s)
set -euo pipefail

minutes=${1:-10}
interval=15   # the metrics-server resolution (--metric-resolution=15s)
namespaces="airbyte airflow argocd duckdb polaris postgres spark-operator velero"
samples=$(( minutes * 60 / interval ))
data=$(mktemp)
trap 'rm -f "$data"' EXIT

for i in $(seq 1 "$samples"); do
  start=$(date +%s)
  # One call per sample. Columns: namespace, pod, container, CPU (e.g. 3m), memory (e.g. 643Mi)
  kubectl top pods -A --containers --no-headers 2>/dev/null |
    awk -v keep=" $namespaces " 'index(keep, " " $1 " ")' >> "$data" || true
  echo "sample $i/$samples" >&2
  # Wait the rest of the interval, so samples stay 15 s apart
  wait=$(( interval - ($(date +%s) - start) ))
  if [ "$i" -lt "$samples" ] && [ "$wait" -gt 0 ]; then sleep "$wait"; fi
done

# One row per container: sample count, p95 CPU (nearest rank), peak memory, and the D-092 values
awk '
  function cpu_m(v) { if (v ~ /m$/) return v + 0; return v * 1000 }
  function mem_mi(v) {
    if (v ~ /Ki$/) return v / 1024
    if (v ~ /Gi$/) return v * 1024
    return v + 0
  }
  function ceil(x) { return (x == int(x)) ? x : int(x) + 1 }
  {
    key = $1 "/" $2 "/" $3
    n[key]++
    cpu[key, n[key]] = cpu_m($4)
    m = mem_mi($5)
    if (m > peak[key]) peak[key] = m
  }
  END {
    print "| Namespace | Pod | Container | Samples | p95 CPU | Peak memory | CPU request | Memory request = limit |"
    print "|---|---|---|---|---|---|---|---|"
    PROCINFO["sorted_in"] = "@ind_str_asc"
    for (key in n) {
      delete v
      for (i = 1; i <= n[key]; i++) v[i] = cpu[key, i]
      asort(v)
      p95 = v[ceil(0.95 * n[key])]
      split(key, k, "/")
      printf "| %s | %s | %s | %d | %dm | %dMi | %dm | %dMi |\n",
        k[1], k[2], k[3], n[key], p95, ceil(peak[key]),
        ceil(p95 * 1.2), ceil(peak[key] * 1.2)
    }
  }
' "$data"
