output "argocd_namespace" {
  description = "Namespace where ArgoCD is deployed on EKS"
  value       = kubernetes_namespace.argocd.metadata[0].name
}

output "argocd_release_status" {
  description = "Helm release status for ArgoCD"
  value       = helm_release.argocd.status
}
