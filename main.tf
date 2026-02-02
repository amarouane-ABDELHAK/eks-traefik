module "eks" {
  source  = "terraform-aws-modules/eks/aws"
  version = "~> 21.0"

  name               = var.cluster_name
  kubernetes_version = var.kubernetes_version

  addons = {
    coredns                = {}
    eks-pod-identity-agent = {
      before_compute = true
    }
    kube-proxy             = {}
    vpc-cni                = {
      before_compute = true
    }
  }

  # Optional
  endpoint_public_access = true

  # Optional: Adds the current caller identity as an administrator via cluster access entry
  enable_cluster_creator_admin_permissions = true

  vpc_id                   = var.vpc_id
  subnet_ids               = var.subnet_ids
  control_plane_subnet_ids = var.subnet_ids

  # EKS Managed Node Group(s)
  eks_managed_node_groups = {
    general_workers = {
      # Starting on 1.30, AL2023 is the default AMI type for EKS managed node groups
      ami_type       = "AL2023_x86_64_STANDARD"
      instance_types = ["m5.xlarge"]

      min_size     = 1
      max_size     = 10
      desired_size = 1
    }
    # Your GPU group
    gpu_workers = {
      ami_type       = "AL2023_x86_64_NVIDIA"
      instance_types = ["g5.xlarge"]
      min_size       = 1
      max_size       = 3
      desired_size   = 1
    }
  }

  # Allow unrestricted egress from nodes (required for pod networking)
  node_security_group_enable_recommended_rules = true

  # Additional node security group rules to allow pod-to-pod communication
  node_security_group_additional_rules = {
    # Allow nodes to communicate with each other on all ports
    ingress_self_all = {
      description = "Node to node all ports/protocols"
      protocol    = "-1"
      from_port   = 0
      to_port     = 0
      type        = "ingress"
      self        = true
    }
    # Allow pods to communicate across nodes
    ingress_cluster_all = {
      description                   = "Cluster to node all ports/protocols"
      protocol                      = "-1"
      from_port                     = 0
      to_port                       = 0
      type                          = "ingress"
      source_cluster_security_group = true
    }
  }


  tags = {
    Environment = "dev"
    Terraform   = "true"
  }
}


resource "null_resource" "apply_vnidia_plugin" {
    triggers = {
    plugin_key_hash = sha256(file("${path.module}/nvidia-device-plugin.yml"))
  }
  provisioner "local-exec" {
    command     = <<-EOT
    kubectl apply -f "${path.module}/nvidia-device-plugin.yml"
    EOT
    interpreter = ["/bin/bash", "-c"]
  }

}
