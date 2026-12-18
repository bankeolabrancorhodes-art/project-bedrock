# Project Bedrock: InnovateMart Production Deployment on Amazon EKS

## Architecture

![Project Bedrock Architecture](architecture.png)

The solution deploys Google Online Boutique v0.10.7 on Amazon EKS in us-east-1.

Core components:
- Amazon VPC with public and private subnets across two Availability Zones.
- Amazon EKS with managed worker nodes.
- Amazon ECR for the 11 application service images.
- Amazon ElastiCache Redis for cart persistence.
- AWS Secrets Manager for the Redis connection string.
- AWS Load Balancer Controller and Application Load Balancer for ingress.
- Prometheus and Grafana monitoring through kube-prometheus-stack.
- GitHub Actions using AWS OIDC for CI/CD.

## Prerequisites

- AWS CLI configured with an authorised AWS account.
- Terraform 1.9 or later.
- Docker Desktop with Linux containers and Buildx.
- kubectl.
- Helm.
- Git.
- Access to the GitHub repository and AWS resources.

## Rehearsal on AWS Emulator

The local AWS emulator is used to rehearse Terraform infrastructure configuration before deployment to real AWS.

1. Start Docker Desktop.
2. Start the assessment AWS emulator on port 9297.
3. Use the emulator-specific Terraform variables and local state configuration.
4. Run Terraform formatting, initialization, validation and planning.
5. Apply the configuration twice and capture the required evidence.
6. Do not use emulator results as proof of real AWS workload deployment.

Evidence:
- `evidence/emulator-apply.txt`
- `evidence/emulator-replan.txt`

## Deploy

1. Create the encrypted S3 Terraform state bucket.
2. Initialise the Terraform S3 backend.
3. Review and apply the infrastructure configuration.
4. Build and push all 11 AMD64 application images to ECR using the pinned source commit SHA.
5. Configure the AWS Load Balancer Controller using EKS Pod Identity.
6. Deploy Online Boutique with Helm and the external Redis connection.
7. Apply the application ingress configuration.
8. Install kube-prometheus-stack and verify the Grafana dashboard.

## Pipeline

GitHub Actions provides:
- Terraform formatting, validation and planning.
- AWS authentication through GitHub OIDC.
- AMD64 image builds and pushes to Amazon ECR.
- Helm deployment to Amazon EKS.

Configure the repository variable `AWS_ROLE_ARN` with the Terraform-created GitHub Actions role ARN before running the workflows.

## Teardown

For each work session:

1. Delete the application ingress and wait for the Application Load Balancer to be removed.
2. Uninstall the `kps`, `onlineboutique` and AWS Load Balancer Controller Helm releases.
3. Run Terraform destroy when the infrastructure is no longer needed.

After grading has been published:

4. Delete the developer access key, then empty and delete the Terraform state bucket.
