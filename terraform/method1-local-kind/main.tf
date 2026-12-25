locals {
  environments = toset(["dev", "qa", "perf", "uat", "pre-prod", "prod"])
}

resource "kubernetes_namespace" "argocd" {
  count = var.install_argocd ? 1 : 0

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
  count = var.install_argocd ? 1 : 0

  name       = "argocd"
  repository = "https://argoproj.github.io/argo-helm"
  chart      = "argo-cd"
  namespace  = kubernetes_namespace.argocd[0].metadata[0].name
  version    = "7.6.8"
  timeout    = 600

  set {
    name  = "configs.params.server\\.insecure"
    value = "true"
  }

  depends_on = [kubernetes_namespace.argocd]
}

resource "kubernetes_namespace" "cap07_envs" {
  for_each = local.environments

  metadata {
    name = "cap07-${each.key}"
    labels = {
      project     = "cap07-pure-gitops"
      environment = each.key
      managed-by  = "terraform"
      owner       = "srinutechguru"
    }
  }
}
