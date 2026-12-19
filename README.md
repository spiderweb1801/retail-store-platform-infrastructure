# retail-store-platform-infrastructure
Contains Terraform, AWS EKS infrastructure, Kubernetes manifests, individual Helm charts, ArgoCD configuration, security, observability and documentation.

## Nightly Terraform cleanup

The `Nightly Terraform Destroy` workflow destroys the `eks` and `ec2` Terraform states every day at 10:00 PM India Standard Time (16:30 UTC). It intentionally leaves the `vpc` state and `s3_remote_backend` untouched so networking and Terraform state storage remain available. AWS credentials are assumed through the existing `AWS_ROLE_ARN` GitHub Actions secret.


We are going to work sequentially on the below:
1. Terraform code to deploy:
    a. VPC
    b. Security groups
    c. Public subnet
    d. Private subnet
    e. Database subnet
    f. route tables
    g. IGW and NAT
    h. EKS
    i. S3 backend
    j. RDS instances (later, not at the start)
    k. EBS (later, not at the start)
    l. need to have OIDC in place for the deployment from githubaction

2. Start and destroy feature in a script that deploys and destroys the entire infrastructure in one go everytime we need to either create or destroy.

3. Github action pipeline to deploy the infrastructure