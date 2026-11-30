# D-099 — Where the EKS Add-ons Are Created

Status: Accepted
Date: 2026-11-30
Phase: specs/06-workload-resource-sizing

## Context

On 2026-11-30 the bring-up started on two `c6a.large` nodes instead of m6a.large. The snapshot
controller ([D-084](084-snapshot-controller-addon-version.md)) and metrics-server
([D-090](090-metrics-server-installation.md)) add-ons were created with the cluster, in
`infra/aws/cluster`. Their four pods were the cluster's first pods, and EKS Auto Mode creates a node
only for a pending pod, so it created the nodes from the only NodePool that existed then, the
built-in `general-purpose`. The `m6a-large` NodePool ([D-096](096-nodepool-location.md)) can only
be created once the cluster exists, so it came about 7 minutes later. Auto Mode keeps existing nodes
and replaces a node only with a cheaper one, so one `c6a.large` stayed. The add-ons must exist
before Velero, which needs the snapshot controller.

## Alternatives

| Alternative | Best Practices | Simplicity | Cost | Consistency with the Whole |
|---|---|---|---|---|
| A. Create the add-ons in `infra/aws/backup`, applied after the NodePool; Velero depends on the snapshot controller | No official best practice (not verified online) | No new root; metrics-server sits in a root named for backup | Only m6a.large nodes from the start | Keeps the `general-purpose` fallback (D-095); mixes two topics in one root |
| B. Turn off `general-purpose` (`node_pools = []`), so `m6a-large` is the only pool | No official best practice (not verified online) | The add-on pods wait with no node until the NodePool exists, so the cluster apply may time out; the `default` NodeClass and node role, created only with a built-in pool, must be created by hand (both not verified) | Only m6a.large nodes | Contradicts D-095 (fallback kept) |
| C. Own root `infra/aws/addons`, applied by `up.sh` after the NodePool and before `infra/aws/backup`; destroyed by `down.sh` after it | No official best practice (not verified online) | One more small root (two files, `init`/`apply`/`destroy` lines); each root's name says what it holds | Only m6a.large nodes from the start | Keeps the fallback (D-095); one root per topic, ordered by the scripts, like D-077 |

## Decision

- **Recommended:** C, because with no official best practice simplicity decides (principle 2), and
  a layperson reads a root per topic more easily than add-ons inside the backup root; the extra
  root is small and follows the D-077 layout.
- **Chosen:** C
- **Reason:** follows the recommendation; the user asked not to mix backup and add-ons.
- **Changes:** the add-on location in D-084 and D-090 (`infra/aws/cluster` → `infra/aws/addons`);
  their versions are unchanged.

## Sources

- Cluster events of 2026-11-30: `FailedScheduling` (no nodes) for the add-on pods, then
  `Nominated` on `general-purpose` node claims; `m6a-large` NodePool created at 11:47:49Z
- Karpenter events: `Unconsolidatable: Can't replace with a cheaper node`
