# D-098 — Where the StorageClass Is Created

Status: Accepted
Date: 2026-11-30
Phase: specs/05-lab-state-persistence

## Context

On 2026-11-30 the first bring-up with a backup to restore stopped at the restore: Velero 1.18.2
ended it `PartiallyFailed` with `storageclasses.storage.k8s.io "auto-ebs-sc" not found` on the five
database volumes, and `up.sh` stopped before Argo CD. The `auto-ebs-sc` StorageClass (D-006) lived
in `platform/aws`, so only Argo CD created it, and Argo CD runs after the restore
([D-078](078-velero-installation-and-restore-order.md)). Check 11 of step 05.05 passed on a cluster
that still had the StorageClass from an earlier Argo CD sync (inferred from that check's text, not
verified). The teardown had the same problem: the `platform` cascade deletes the StorageClass, so
`down.sh` re-applied it before the backup.

## Alternatives

| Alternative | Best Practices | Simplicity | Cost | Consistency with the Whole |
|---|---|---|---|---|
| A. `up.sh` also applies `platform/aws/storageclass.yaml` before Velero | No official best practice (not verified online) | +1 line in `up.sh`; the file applied in three places (Argo CD, `up.sh`, `down.sh`) | Zero | Keeps D-032; repeats the `down.sh` workaround |
| B. Move it to `infra/aws/cluster/storageclass.yaml`, applied by `up.sh` with the NodePool; Argo CD no longer manages it | No official best practice (not verified online) | One owner; +1 line in `up.sh`; the `down.sh` re-apply removed | Zero | Same pattern as the NodePool ([D-096](096-nodepool-location.md)); one place for the file (principle 8) |
| C. Velero chart `extraObjects`, like the VolumeSnapshotClass ([D-085](085-volumesnapshotclass-location.md)) | No official best practice (not verified online) | No `up.sh` change; a StorageClass in Velero's values, unrelated to Velero | Zero | Deleted with the `backup` root |

## Decision

- **Recommended:** B. With no official best practice, simplicity decides (principle 2): one file in
  one place exists before the restore and the backup, and the `down.sh` workaround goes.
- **Chosen:** B
- **Reason:** follows the recommendation.

## Sources

- Velero restore `lab-20261128222810-20261130085044` (`velero restore describe`), 2026-11-30
- `scripts/down.sh` and spec 05.05 check 8 (the backup needs the StorageClass)
