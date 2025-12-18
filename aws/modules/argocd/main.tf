resource "kubernetes_namespace" "argocd" {
  metadata {
    name = "argocd"
  }
}

resource "helm_release" "argocd" {
    name       = "argocd"
    namespace  = "argocd"
    
    repository = "https://argoproj.github.io/argo-helm"
    chart      = "argo-cd"
    version    = "9.1.4"
    
    values = [
        file("${path.module}/values.yaml")
    ]
    
    depends_on = [
        kubernetes_namespace.argocd
    ]
}

resource "kubectl_manifest" "facticle_root_app" {
  yaml_body = <<-YAML
apiVersion: argoproj.io/v1alpha1
kind: Application
metadata:
  name: facticle-root
  namespace: argocd
spec:
  project: default
  source:
    repoURL: https://github.com/ysheep0906/facticle-gitops.git
    targetRevision: main
    path: apps
  destination:
    server: https://kubernetes.default.svc
    namespace: argocd
  syncPolicy:
    automated:
      selfHeal: true
      prune: true
    syncOptions:
      - CreateNamespace=true
YAML

  depends_on = [
    helm_release.argocd
  ]
}

resource "helm_release" "external_secrets" {
  name       = "external-secrets"
  repository = "https://charts.external-secrets.io"
  chart      = "external-secrets"
  version    = "0.10.5"

  namespace  = "external-secrets"
  create_namespace = true

  wait    = true
  timeout = 600

  # 🔥 CRD 관련 핵심 옵션
  set {
    name  = "crds.create"
    value = "true"
  }

  set {
    name  = "crds.keep"
    value = "true"
  }
}

