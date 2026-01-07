# Overview of the infrastructure
- VPC has public and private subnets across 3 availability zone with nat gateway configurable per subnet. You can increase or decrease the subnets as they are configured as arrays.
- 1 Application loadbalancer in 1 public subnet
- ECS cluster is configured for FARGATE
- ECR for Docker images
- Cloudwatch logs with 7 days retention and can be set to a different value.
- IAM for the ECS with least permissions
- Security groups for ALB and ECS
- Dynamodb not configured in Terraform as it is a pre-req for the terraform state management
- Set single_nat_gateway parameter to true for non-prod to save cost. The setup focuses on production environment

# Overview of the Terraform Folder
- network.hcl , provider.hcl and terragrunt.hcl on the root folder is crucial for DRY practices as they are responsible for generating terraform files for network, aws and newrelic providers
- modules folder is just to demostrate the modularity of terraform and could be reference without copying the folders/files again and again. The folder contains the dashboard and alerts creation for new relic
- The environment folder hierarchy should be like this
``` 
environment_name/
├─── network
├─── env.hcl
├─── other folders like ecr, ecs , newrelic
```
- In our example we have
```
production/
├─── network
├─── env.hcl
├─── ecr
├─── ecs
├─── newrelic
```
- To make new environment just as development, create a sibling folder next to production with the network and env.hcl file.
- This helps in reducing accidental changes to a non-targetted environment, and helps teams with different seniority levels to operate on ease.

# How to run the Terraform
- Locally
-- Download the code from the github
-- setup environmental variables
--- AWS_ACCESS_KEY_ID, AWS_SECRET_ACCESS_KEY, NEW_RELIC_ACCOUNT_ID, NEW_RELIC_API_KEY
-- Run command ```terragrunt run-all plan --terragrunt-non-interactive --refresh=true --lock=false
-- If you have apply access, then do it carefully, Local apply is not recommended as it hinders visibilty

- CI
-- Create a Merge Request and verify the plan output
-- Gather Approvals
-- Merge the MR
-- Verify the plan output
-- Click execute/play on the paused apply stage
-- It should be executed

-- Note, for the exercise I have runners locally setuped.

# Prerequisites
- AWS ACCOUNT with editors permissions
- Terragrunt and Terraform installed. I have used tfenv install 1.6.6 version
- New relic account with editors permissions
- Github runners intalled
- Docker, AWS CLI and JVM installed 

## Github SECRETS
### AWS Credentials
- `AWS_ACCESS_KEY_ID`
-- AWS Access Key ID with permissions to ECR and ECS atleast. Usually an `Editor` permission is well-suited for the CI
- `AWS_SECRET_ACCESS_KEY`
-- AWS Secret Access Key corresponding to the Access Key ID

## NewRelic Configuration
- `NEW_RELIC_LICENSE_KEY`
-- New Relic license key for APM monitoring 
- `NEW_RELIC_ACCOUNT_ID` 
-- New Relic account ID
- `NEW_RELIC_API_KEY`
-- New Relic API key 

##  Notification Webhooks
- `SLACK_WEBHOOK_URL`
-- Slack webhook URL for failure notifications

# How to build and deploy the application
- This assumes you have a simple JAVA application with /health endpoint with a container port 8080
- This folder doesn't have any java code.
- Dockerfile contains comments that shares set by set guide on using multi-stage build
- `entrypoint.sh` make starts the application with the newrelic agent if NEW_RELIC_AGENT_ENABLED is set to false


# Architecture Overview
## CI flow
```
Branch Checkout -> code push -> Merge Request creation -> Auto plan creation -> Approvals(optional) -> Merge -> terraform plan creation -> terraform apply creation -> approval -> apply complete
```
## CD flow
```
PR Created
    ↓
[Build and Test] ← Only runs on PR
    ↓
PR Merged → Nothing (main is protected)
    ↓
User Creates Tag in UI
    ↓
Tag Pushed (v*)
    ↓
[Build and Push] ← Uses tag name
    ↓
[Deploy to Production] ← Requires approval
```


## Traffic Flow

```
Internet (User)
    ↓ HTTPS (443)
[Internet Gateway]
    ↓
[Public Subnet: 10.0.10.0/24]
    ↓
[Application Load Balancer]
    • Security Group: ALB-SG
    • Inbound: Port 80, 443 from 0.0.0.0/0
    • HTTPS Listener (443) → Terminates SSL
    • Forwards HTTP to Target Group
    ↓
[Target Group: production-mal_ai-tg]
    • Backend Port: 8080
    • Health Check: /health on port 8080
    • Selects healthy ECS task
    ↓
[Private Subnet: 10.0.1.0/24]
    ↓ HTTP (8080)
    • Source: ALB Security Group
    ↓
[ECS Fargate Task]
    • Security Group: ECS-SG
    • Inbound: Port 8080 from ALB-SG only
    • Container Port: 8080
    • No Public IP
    • Processes request
    ↓
[Response Path (Reverse)]
    ECS → ALB → Internet Gateway → User
```