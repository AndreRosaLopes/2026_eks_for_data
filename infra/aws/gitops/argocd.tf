# Argo CD from the official chart (D-007)
resource "helm_release" "argocd" {
  name             = "argocd"
  repository       = "https://argoproj.github.io/argo-helm"
  chart            = "argo-cd"
  version          = "10.10.5"
  namespace        = "argocd"
  create_namespace = true

  # Dex only provides SSO, unused in this phase (login with the local admin user)
  # CPU request from idle usage, memory from the startup peak; memory limit = memory request,
  # no CPU limit (D-092, D-100; values in
  # specs/06-workload-resource-sizing/04-requests-and-limits/spec.md#results)
  values = [yamlencode({
    dex = { enabled = false }

    controller     = { resources = { requests = { cpu = "42m", memory = "643Mi" }, limits = { memory = "643Mi" } } }
    repoServer     = { resources = { requests = { cpu = "4m", memory = "162Mi" }, limits = { memory = "162Mi" } } }
    server         = { resources = { requests = { cpu = "3m", memory = "59Mi" }, limits = { memory = "59Mi" } } }
    applicationSet = { resources = { requests = { cpu = "3m", memory = "47Mi" }, limits = { memory = "47Mi" } } }
    notifications  = { resources = { requests = { cpu = "3m", memory = "32Mi" }, limits = { memory = "32Mi" } } }
    redis          = { resources = { requests = { cpu = "3m", memory = "11Mi" }, limits = { memory = "11Mi" } } }
  })]
}

# Root Application (app-of-apps): Argo CD deploys every Application in platform/aws.
# A separate chart, because the Application CRD does not exist until Argo CD is installed.
resource "helm_release" "argocd_apps" {
  name       = "argocd-apps"
  repository = "https://argoproj.github.io/argo-helm"
  chart      = "argocd-apps"
  version    = "2.0.7"
  namespace  = "argocd"

  values = [yamlencode({
    applications = {
      platform = {
        namespace  = "argocd"
        finalizers = ["resources-finalizer.argocd.argoproj.io"]
        project    = "default"
        source = {
          repoURL        = "https://github.com/AndreRosaLopes/2026_eks_for_data.git"
          targetRevision = "main"
          path           = "platform/aws"
        }
        destination = {
          server    = "https://kubernetes.default.svc"
          namespace = "argocd"
        }
        syncPolicy = {
          automated = {
            prune    = true
            selfHeal = true
          }
        }
      }
    }
  })]

  depends_on = [helm_release.argocd]
}
