variable "install_argocd" {
  description = "Set true to install a new ArgoCD instance; set false to reuse an existing one"
  type        = bool
  default     = false
}
