# D-100 — Measuring Memory at Startup

Status: Accepted
Date: 2026-11-30
Phase: specs/06-workload-resource-sizing

## Context

The memory values of step 06.04 came from the platform idle ([D-093](093-measurement-scenarios.md)).
On the 2026-11-30 bring-up, startup needed more: the Airflow log groomers (2Mi) could not start
(`container init was OOM-killed`), DuckDB (92Mi) was OOM-killed in a loop while loading its init SQL,
and the Argo CD controller and server were OOM-killed before settling. The Linux kernel keeps each
container's highest memory use since it started (cgroup v2 file `memory.peak`), readable with
`kubectl exec`. On 2026-11-30 it showed about 15 containers at their limit, so their real need is
unknown, while the rest stayed below it. metrics-server keeps no history, so the startup peak can
only be read while the container still runs. CPU has no limit ([D-092](092-resource-sizing-rule.md)),
so nothing failed because of CPU.

## Alternatives

| Alternative | Best Practices | Simplicity | Cost | Consistency with the Whole |
|---|---|---|---|---|
| A. At the next bring-up, every memory limit removed (requests kept); one `memory.peak` read per container once every application is Healthy; memory = peak + 20%; limits back; the bring-up after checks them | No official best practice on the window (not verified online) | One read, about 12 minutes on top of a normal bring-up | No extra environment | Keeps D-092; replaces D-093 for memory |
| B. Same, plus 15 s `kubectl top` sampling, a 10-minute idle window and a pod restart to check the new values | No official best practice (not verified online) | About 1 to 1.5 hours | About 1 more hour of environment | Keeps D-092; replaces D-093 for memory |
| C. No measurement: the values at their limit are raised by an estimate (for example, doubled) | Against D-092, which sizes from measurement | No measurement | No extra environment | Contradicts D-092 |

## Decision

- **Recommended:** A, because one read gives each container's exact startup peak, the idle values
  for CPU stay valid, and the next bring-up checks the result at no extra cost.
- **Chosen:** A
- **Reason:** follows the recommendation.
- **Supersedes:** D-093 for memory; its idle CPU values are kept. Containers whose `memory.peak`
  cannot be read (images without `cat`) keep their 06.03 value. The log groomers and DuckDB get
  measured values, so D-097's no-floor choice no longer leaves them unable to start.

## Sources

- Cluster on 2026-11-30: `memory.peak` and `memory.max` read in each container; pod events
  (`OOMKilled`, `container init was OOM-killed`)
- [Linux kernel: cgroup v2 memory interface (`memory.peak`)](https://docs.kernel.org/admin-guide/cgroup-v2.html) (not re-read today)
