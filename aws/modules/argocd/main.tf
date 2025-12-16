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
