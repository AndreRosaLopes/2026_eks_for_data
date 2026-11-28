# D-094 — Where the Sampling Lives

Status: Accepted
Date: 2026-11-28
Phase: specs/06-workload-resource-sizing

## Context

The idle measurement ([D-093](093-measurement-scenarios.md)) samples `kubectl top pods -A
--containers` every 15 s for about 10 minutes and reduces it to p95 CPU and peak memory per
container. D-093 calls for measuring again after the next bring-up, and metrics-server stays
installed so the measurement can be repeated ([D-090](090-metrics-server-installation.md)). The
values are recorded in the step spec.

## Alternatives

| Alternative | Best Practices | Simplicity | Cost | Consistency with the Whole |
|---|---|---|---|---|
| A. Script in the repository (`scripts/measure-usage.sh`) | No official best practice (checked: EKS Best Practices, data plane and cost pages) | One more file in `scripts/`; the same measurement runs again after the next bring-up | Zero | Same place as `up.sh` and `down.sh`; meets AGENTS §1.9 (reproducibility) |
| B. Run ad hoc by the agent; only the results go into the spec | No official best practice (same sources) | No new file; each new measurement is rewritten from scratch | Zero | Results traceable in the spec, but not the method |

## Decision

- **Recommended:** A. With no official best practice, simplicity decides, and the second measurement
  D-093 calls for makes a reusable script simpler than rewriting it.
- **Chosen:** A
- **Reason:** follows the recommendation.

## Sources

- [metrics-server FAQ (metric resolution)](https://github.com/kubernetes-sigs/metrics-server/blob/master/FAQ.md)
- [kubectl top pod reference](https://kubernetes.io/docs/reference/kubectl/generated/kubectl_top/)
