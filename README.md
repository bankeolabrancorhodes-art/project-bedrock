# Project Bedrock: InnovateMart Production Deployment on Amazon EKS

## Architecture

![Project Bedrock Architecture](architecture.png)

The solution deploys Google Online Boutique v0.10.7 on Amazon EKS in us-east-1.

Core components:
- Amazon VPC (10.0.0.0/16) with two public and two private subnets across two Availability Zones.
- Amazon EKS managed node group using private subnets.
- Amazon ECR with 11 application service repositories.
- Amazon ElastiCache Redis for cart persistence.
- AWS Secrets Manager for the Redis connection string.
- AWS Load Balancer Controller using EKS Pod Identity.
- Application Load Balancer for internet-facing ingress.
- Prometheus and Grafana through kube-prometheus-stack.
- GitHub Actions using AWS OIDC for CI/CD.

All AWS resources use the Project tag `barakat-2026-capstone`.

## Prerequisites

- AWS CLI configured with an authorised AWS account.
- Terraform 1.9 or later.
- Docker Desktop with Linux containers and Buildx.
- kubectl.
- Helm.
- Git.
- Access to the GitHub repository and AWS resources.
- An AWS account with sufficient permissions and available service quotas.

## Rehearsal on AWS Emulator

The local AWS emulator is used to rehearse Terraform infrastructure configuration before deployment to real AWS.

1. Start Docker Desktop.
2. Build and start the assessment AWS emulator on port 9297 using `emulator/Dockerfile`.
3. Configure the emulator credentials and certificate supplied by the emulator.
4. Use `terraform/emulator.tfvars` and the local emulator backend override.
5. Run Terraform formatting, initialization, validation and planning.
6. Apply the configuration twice and capture the resulting evidence.
7. Do not use emulator results as proof of real AWS workload deployment.

Evidence:
- `evidence/emulator-apply.txt`
- `evidence/emulator-reapply.txt`
- `evidence/emulator-replan.txt`

The emulator may replace generated service endpoints between applies. Its state is local and is not the production S3 backend state.

## Deploy

1. Create the encrypted S3 Terraform state bucket and enable versioning.
2. Initialise the S3 backend from the `terraform` directory:

   `terraform init -reconfigure`

3. Format and validate the Terraform configuration:

   `terraform fmt -check -recursive`

   `terraform validate`

4. Review the infrastructure plan:

   `terraform plan`

5. Apply the reviewed configuration:

   `terraform apply`

6. Build and push all 11 AMD64 application images to ECR using the pinned source commit SHA. Run `build-images.ps1` from the repository root after the ECR repositories exist.
7. Configure kubectl for `project-bedrock-cluster`.
8. Deploy the AWS Load Balancer Controller using its Helm chart and EKS Pod Identity.
9. Deploy Online Boutique using the Helm chart, external Redis connection and ECR images.
10. Apply `k8s/ingress.yaml` and wait for the Application Load Balancer to become available.
11. Install kube-prometheus-stack using `monitoring/kps-values.yaml`.
12. Verify the application, monitoring stack and all 11 application pods.

## Pipeline

GitHub Actions provides:
- Terraform formatting, validation and planning.
- AWS authentication through GitHub OIDC.
- AMD64 image builds and pushes to Amazon ECR.
- Helm deployment to Amazon EKS.

Configure the repository variable `AWS_ROLE_ARN` with the Terraform-created GitHub Actions role ARN before running the workflows.

The Terraform workflow runs for Terraform changes. The deployment workflow runs for application, Helm, Kubernetes and monitoring changes, or through manual dispatch.

## Teardown

For each work session:

1. Delete the application ingress and wait for the Application Load Balancer to be removed.
2. Uninstall the `kps`, `onlineboutique` and AWS Load Balancer Controller Helm releases.
3. Run Terraform destroy when the infrastructure is no longer needed.

After grading has been published:

4. Delete the developer access key, then empty and delete the Terraform state bucket.
