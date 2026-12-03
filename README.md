# AWS Terraform Projects

Two ready-to-run Terraform projects:

| Folder | What it builds | Time | Cost (approx.) |
|---|---|---|---|
| [`infra/`](infra) | VPC + ALB + EC2 (Flask app) + RDS MySQL | ~10–15 min | ~$1–1.5/day (more with NAT) |
| [`s3-static-website/`](s3-static-website) | Public static website on S3 | ~1 min | pennies |

```
.
├── app/                  Flask app deployed to EC2 (+ tests)
├── infra/                Main 3-tier AWS setup
├── s3-static-website/    Simple S3 website
├── buildspec.yml         AWS CodeBuild: test + package the app
├── Makefile              Short commands (make apply, make destroy, ...)
└── .github/workflows/    CI: runs tests + terraform validate on every push
```

## Architecture (`infra/`)

```
Internet ──► ALB :80 ──► EC2 :5000 (Flask + gunicorn) ──► RDS MySQL :3306
             public        public subnet by default,       private subnets
             subnets       private if enable_nat_gateway
```

- Only the ALB can reach the EC2; only the EC2 can reach the database.
- No SSH port open. Connect via **SSM Session Manager** (EC2 console → Connect).
- The DB password is generated automatically.
- Ubuntu 24.04 AMI is looked up automatically, so any region works.

---

## Quick start

### 1. One-time setup
- Install [Terraform](https://developer.hashicorp.com/terraform/install) (v1.5+) and the [AWS CLI](https://aws.amazon.com/cli/)
- Log in: `aws configure` (or `aws sso login`)
- Check it works: `aws sts get-caller-identity`

### 2. Deploy
```bash
cd infra
cp terraform.tfvars.example terraform.tfvars   # optional: edit settings
terraform init
terraform apply                                # type "yes"
```

When it finishes, it prints `app_url`. Wait 3–5 minutes for the EC2 to install the app, then open it:

| URL | Shows |
|---|---|
| `/` | Hello page |
| `/health` | `{"status": "healthy"}` (ALB health check) |
| `/db-check` | Whether the app can reach RDS |

### 3. Tear down (do this when you're done, so you stop paying)
```bash
terraform destroy
```

### With `make` (Linux/Mac/WSL)
```bash
make help                          # list commands
make apply                         # deploy infra/
make destroy
make apply DIR=s3-static-website   # deploy the S3 site
make test                          # run app tests
make run                           # run app locally on :5000
```

---

## Settings (`infra/terraform.tfvars`)

| Variable | Default | Meaning |
|---|---|---|
| `aws_region` | `us-east-1` | Any region |
| `project_name` / `environment` | `flaskapp` / `dev` | Name prefix for everything. Change these to deploy a second copy |
| `instance_type` | `t3.micro` | EC2 size |
| `enable_nat_gateway` | `false` | `true` puts EC2 in a private subnet (best practice, ~$32/month extra) |
| `enable_rds` | `true` | `false` skips the database (faster, cheaper) |
| `key_pair` | none | Existing key pair name, only if you want SSH |
| `db_password` | auto | Leave unset to auto-generate. See it with `terraform output -raw db_password` |

## Changing the app
Edit `app/app.py` and run `terraform apply`. Terraform sees the code changed and replaces the EC2 with the new version.

## Running the app locally
```bash
cd app
python3 -m venv venv && source venv/bin/activate
pip install -r requirements-dev.txt
python -m pytest -q      # tests
python app.py            # http://localhost:5000
```

## Troubleshooting

| Problem | Fix |
|---|---|
| `502 Bad Gateway` right after apply | The app is still installing. Wait a few minutes |
| Still 502 after 10 min | EC2 console → Connect → Session Manager, then `sudo tail -100 /var/log/user-data.log` and `sudo systemctl status app` |
| `already exists` errors | Another copy is deployed with the same names. Change `project_name` or `environment` |
| `No valid credential sources` | Run `aws configure` |
| Apply is slow | RDS takes ~10 min. Set `enable_rds = false` while testing |

## Notes for production use
- Store state remotely: uncomment the `backend "s3"` block in `infra/versions.tf`.
- The DB password is passed to the EC2 through user data, which anyone with EC2 console access can read. For production, use AWS Secrets Manager instead.
- Add HTTPS: an ACM certificate plus a port-443 listener on the ALB.
- In `rds.tf`, set `deletion_protection = true` and `skip_final_snapshot = false`.
