# order-service — end-to-end CI/CD demo

Spring Boot microservice with a fully automated deploy pipeline:

```
git push
  -> GitHub Actions (build + test + package)
  -> versioned artifact in S3
  -> S3 ObjectCreated event
  -> Lambda (Java)
  -> CodeDeploy deployment
  -> EC2 instance running order-service
  -> CloudWatch (logs + deployment monitoring)
```

## Stack

Java 21 · Spring Boot · Maven · GitHub Actions · AWS S3 · AWS Lambda · AWS IAM ·
AWS CloudWatch · AWS CodeDeploy · AWS EC2 · Terraform (infra as code)

## Repo layout

| Path | Purpose |
|---|---|
| `order-service/` | The Spring Boot app (Phase 1) |
| `.github/workflows/ci-cd.yml` | Build, test, package, upload to S3 (Phases 2–3) |
| `codedeploy/` | `appspec.yml` + lifecycle scripts CodeDeploy runs on the EC2 instance (Phase 5) |
| `lambda-deploy-trigger/` | Java Lambda that reacts to the S3 event and starts the CodeDeploy deployment (Phase 4) |
| `infra/` | Terraform for every AWS resource: S3, Lambda, IAM, EC2, CodeDeploy, CloudWatch (Phase 6) |

## How the pieces connect

1. **Build** — `mvn clean package` produces `order-service.jar` (Spring Boot fat jar).
2. **Bundle** — the workflow zips `order-service.jar` + `codedeploy/appspec.yml` + `codedeploy/scripts/` into `order-service.zip`.
3. **Upload** — the zip is uploaded to `s3://<bucket>/deployments/order-service.zip`. S3 versioning keeps every past build addressable by version ID.
4. **Trigger** — the S3 `ObjectCreated` event on that key invokes the `deploy-trigger` Lambda.
5. **Deploy** — the Lambda calls `codedeploy:CreateDeployment` with the new S3 object as the revision. CodeDeploy pushes it to the EC2 instance tagged `order-service-demo-target`, running `BeforeInstall` → `ApplicationStop` → install → `ApplicationStart` → `ValidateService` from `appspec.yml`.
6. **Observe** — Lambda logs, CodeDeploy deployment status, and the app's own logs all land in CloudWatch; `infra/cloudwatch.tf` also creates a small dashboard and an alarm on Lambda errors.

## One-time setup

### 1. Provision AWS infrastructure

```bash
cd infra
cp terraform.tfvars.example terraform.tfvars   # fill in github_org/github_repo
terraform init
terraform apply
```

This creates the S3 bucket, the GitHub OIDC role, the Lambda function (from a pre-built jar —
build `lambda-deploy-trigger` with `mvn -f lambda-deploy-trigger/pom.xml package` first), the
CodeDeploy application/deployment group, the EC2 instance, and the CloudWatch resources.

Note the outputs: `artifact_bucket_name` and `github_actions_role_arn`.

### 2. Configure the GitHub repo

Repo → Settings → Secrets and variables → Actions → **Variables**:

- `AWS_REGION` = value of `var.aws_region`
- `ARTIFACT_BUCKET` = `artifact_bucket_name` output
- `AWS_DEPLOY_ROLE_ARN` = `github_actions_role_arn` output

No AWS access keys are stored in GitHub — the workflow authenticates via OIDC.

### 3. Ship it

```bash
git push origin main
```

GitHub Actions builds, tests, packages, and uploads the artifact. Within a few seconds the
Lambda fires, CodeDeploy runs, and the EC2 instance is serving the new version at
`http://<ec2_public_ip>:8080/api/orders`.

## Local development

```bash
cd order-service
mvn spring-boot:run
curl localhost:8080/api/orders
```

## Why this is a good interview walkthrough

It exercises event-driven architecture (S3 → Lambda), least-privilege IAM (OIDC for CI, scoped
roles per component), immutable versioned artifacts, and a real deployment orchestrator
(CodeDeploy with automatic rollback on failure) instead of a hand-rolled `scp && systemctl
restart`. Every hop between phases is a real AWS event, not a polling loop.
