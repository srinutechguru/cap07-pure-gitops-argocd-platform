resource "kubernetes_namespace" "argocd" {
  metadata {
    name = "argocd"
    labels = {
      project    = "cap07-pure-gitops"
      managed-by = "terraform"
      owner      = "srinutechguru"
    }
  }
}

resource "helm_release" "argocd" {
  name       = "argocd"
  repository = "https://argoproj.github.io/argo-helm"
  chart      = "argo-cd"
  namespace  = kubernetes_namespace.argocd.metadata[0].name
  version    = var.argocd_chart_version
  timeout    = 600

  set {
    name  = "configs.params.server\\.insecure"
    value = "true"
  }

  depends_on = [kubernetes_namespace.argocd]
}
