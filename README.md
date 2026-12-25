What This Project Is & Real-Time Use Cases
What it does: Removes push-based CI deployment tools (Jenkins) entirely from the cluster deployment path. Git is the single source of truth: Terraform bootstraps ArgoCD and namespaces, argocd/app-project.yaml enforces least-privilege repository/namespace boundaries, and argocd/applicationset.yaml reconciles k8s/overlays/{dev,qa,perf,uat,pre-prod,prod} with automated drift remediation (prune: true, selfHeal: true).

Real-Time Use Cases:

Zero-touch multi-environment bootstrapping on AWS EKS or local KinD clusters.

Automated drift remediation when someone runs an unauthorized manual kubectl edit or kubectl scale.

Strict RBAC isolation using ArgoCD AppProject so applications can only deploy into cap07-* namespaces from your approved Git repository.

Instant, auditable rollbacks via git revert with zero cluster-admin credentials stored in CI.


Local (feature branch -> main) ──▶ GitHub (srinutechguru/cap07-pure-gitops-argocd-platform)
                                            │
                                            │ (NO Jenkins — Pure Pull-Based GitOps)
                                            ▼
                              ArgoCD Controller (argocd namespace)
                              AppProject: srinutechguru-cap07
                              ApplicationSet: cap07-pure-gitops-envs
                              syncPolicy: automated (prune: true, selfHeal: true)
                                            │
        ┌───────────────┬───────────────────┼───────────────────┬───────────────────┐
        ▼               ▼                   ▼                   ▼                   ▼
   cap07-dev       cap07-qa            cap07-perf          cap07-uat          cap07-pre-prod / prod
  (1 replica)     (1 replica)       (2 replicas + HPA)    (2 replicas)       (2–3 replicas + HPA + PDB)
        │                                                                           │
        └───────────────────────────────────┬───────────────────────────────────────┘
                                            ▼
        Method 1: Local Mac mini (OrbStack + KinD CKA)            Method 2: AWS Cloud (Terraform IaC)
          ├── Terraform (Helm: argo-cd 7.6.8 + 6 namespaces)        ├── Terraform (Helm: argo-cd 7.6.8 on EKS)
          └── Port-forward (:8089) / Traefik Ingress                └── AWS ALB Ingress (Public Subnets)




Complete Folder Structure:

cap07-pure-gitops-argocd-platform/
├── terraform/
│   ├── method1-local-kind/
│   │   ├── versions.tf
│   │   ├── main.tf
|   |   ├── variables.tf    
│   │   └── outputs.tf
│   └── method2-aws-eks/
│       ├── versions.tf
│       ├── variables.tf
│       ├── argocd-eks.tf
│       └── outputs.tf
├── k8s/
│   ├── base/
│   │   ├── kustomization.yaml
│   │   ├── configmap.yaml
│   │   ├── deployment.yaml
│   │   └── service.yaml
│   └── overlays/
│       ├── dev/kustomization.yaml
│       ├── qa/kustomization.yaml
│       ├── perf/
│       │   ├── kustomization.yaml
│       │   └── hpa.yaml
│       ├── uat/kustomization.yaml
│       ├── pre-prod/
│       │   ├── kustomization.yaml
│       │   └── pdb.yaml
│       └── prod/
│           ├── kustomization.yaml
│           ├── hpa.yaml
│           ├── pdb.yaml
│           └── ingress-alb.yaml
├── argocd/
│   ├── app-project.yaml
│   └── applicationset.yaml
├── scripts/
│   ├── autofix.sh
│   ├── promote.sh
│   └── validate.sh
├── docs/
│   ├── local_instructions_execution_validation.txt
│   ├── aws_terraform_execution_validation.txt
│   └── argocd_drift_and_rollback_runbook.txt
├── .env.example
├── .gitignore
├── .gitignore.example
└── README.md


# cap07-pure-gitops-argocd-platform

Pure declarative **pull-based GitOps platform (`GitHub → ArgoCD → Kubernetes`, zero Jenkins)** where **Terraform** bootstraps **ArgoCD (`argo-cd` Helm chart `7.6.8`)** and cluster namespaces across **Method 1 (Local KinD `cka`)** and **Method 2 (AWS EKS)**, and an **ArgoCD `ApplicationSet`** scoped to `AppProject/srinutechguru-cap07` continuously reconciles all **6 environments (`dev` → `prod`)** with automated drift detection and self-healing.

## Quick Start (Method 1: Local KinD + ArgoCD)
```bash
cp .env.example .env
chmod +x scripts/*.sh
./scripts/autofix.sh
./scripts/validate.sh
cd terraform/method1-local-kind && terraform init && terraform apply -auto-approve && cd ../..
kubectl apply -f argocd/app-project.yaml
kubectl apply -f argocd/applicationset.yaml
kubectl get applications -n argocd | grep cap07
