data "aws_caller_identity" "current"{}

module "vpc" {
    source = "../../modules/vpc"

    project = "ZenPharma"
    env = "qa"
    region = "us-east-1"
    vpc_cidr = "10.0.0.0/16"
    public_subnet_cidrs = ["10.0.1.0/24" , "10.0.2.0/24"]
    private_subnet_cidrs = ["10.0.3.0/24" , "10.0.4.0/24"]
    database_subnet_cidrs = ["10.0.5.0/24" , "10.0.6.0/24"]

}

module "eks" {
    source = "../../modules/eks"

    project      = "ZenPharma"
    env          = "qa"
    vpc_id       = module.vpc.vpc_id
    subnet_ids   = module.vpc.private_subnets
    kubernetes_version = "1.35"
    instance_types = ["t3.medium"]
    desired_size = 2
    min_size = 1
    max_size = 3
}

module "rds" {
    source = "../../modules/rds"

    project = "ZenPharma"
    env = "qa"
    username                   = "pharmaadmin"
    password                   = var.db_password
    vpc_id = module.vpc.vpc_id
    db_subnet_group_name = module.vpc.database_subnet_group_name
    eks_node_security_group_id = module.eks.node_security_group_id
}

module "ecr"{
    source = "../../modules/ecr"

    project = "ZenPharma"
    env = "qa"
    repositories = [
    "api-gateway",
    "auth-service",
    "drug-catalog-service",
    "inventory-service",
    "manufacturing-service",
    "notification-service",
    "pharma-ui",
    "supplier-service",
    "qc-service",
    ]
}

module "iam" {
    source=  "../../modules/iam"

    project = "ZenPharma"
    env = "qa"
    oidc_provider_arn = module.eks.oidc_provider_arn
    oidc_provider_url = module.eks.cluster_oidc_issuer_url
    aws_account_id = data.aws_caller_identity.current.account_id
    github_org = var.github_org
}

module "secrets-manager" {
    source = "../../modules/secrets-manager"

    project = "ZenPharma"
    env = "qa"
    db_username = "pharmaadmin"
    db_password = var.db_password
    db_host = module.rds.db_instance_address
    jwt_secret = var.jwt_secret
}