output "argocd_namespace" {
  description = "Namespace where ArgoCD is installed"
  value       = var.install_argocd ? kubernetes_namespace.argocd[0].metadata[0].name : "argocd"
}

output "created_namespaces" {
  description = "List of Terraform-managed Kubernetes namespaces for cap07-pure-gitops-argocd-platform"
  value       = [for ns in kubernetes_namespace.cap07_envs : ns.metadata[0].name]
}

output "argocd_admin_password_cmd" {
  description = "Command to retrieve the initial ArgoCD admin password"
  value       = "kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath='{.data.password}' | base64 -d"
}
