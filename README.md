# retail-store-platform-infrastructure
Contains Terraform, AWS EKS infrastructure, Kubernetes manifests, individual Helm charts, ArgoCD configuration, security, observability and documentation.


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