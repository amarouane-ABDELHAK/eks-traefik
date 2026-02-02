resource "helm_release" "traefik" {
  name       = "traefik"
  repository = "https://traefik.github.io/charts"
  chart      = "traefik"
  namespace  = "traefik"
  create_namespace = true

  # Wait for the Load Balancer to be assigned a hostname
  wait = true

  values = [file("${path.module}/values.yaml")]
}
