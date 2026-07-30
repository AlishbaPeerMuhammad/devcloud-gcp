# DevCloud — Google Cloud Platform implementation

This Terraform root is the GCP version of the multi-cloud DevCloud platform.
A single `plan_tier` variable (`startup_growth` or `sme_production`) decides
which features are provisioned; individual `enable_*` variables can override
any feature on regardless of tier. The same logic exists, resource-for-resource,
in the AWS and Azure roots.

## Plan tiers

| Feature | startup_growth | sme_production |
|---|---|---|
| Managed Kubernetes (GKE) | Yes | Yes |
| Multi-environment (dev/staging/production) | No | Yes |
| CI/CD (Cloud Build + Artifact Registry) | No | Yes |
| Managed database (Cloud SQL) | No | Yes |
| API hosting (API Gateway) | No | Yes |
| Observability (Monitoring + Logging) | No | Yes |
| Backup snapshots | No | Yes |
| Secrets vault (Secret Manager) | No | Yes |
| Extended DR zone | No | Yes |
| Autoscaling | No | Yes |
| Team collaboration / IAM RBAC | No | Yes |
| GPU instance | Off by default in both tiers — toggle explicitly with `enable_gpu_instance` |

Any `enable_*` variable set to `true` turns its feature on even if the chosen
plan tier does not include it (manual override always wins).

## Standalone vs. embedded architecture

By default, most add-on workloads run **embedded** as containers inside the
multi-environment app instance(s) (`env_stack_userdata.sh`), keeping the
resource count low. Six toggles let you pull a workload out into its own
dedicated resource instead:

| Variable | Default | When `true` |
|---|---|---|
| `enable_standalone_web_tier` | `false` | Dedicated Web-Server MIG behind the load balancer, instead of the LB targeting the embedded app stack |
| `enable_standalone_redis` | `false` | Dedicated Redis cache VM, instead of an embedded Redis container |
| `enable_standalone_gpu_worker` | `false` | Dedicated GPU worker MIG, instead of an embedded GPU container |
| `enable_standalone_runtime_server` | `false` | Dedicated all-in-one runtime server (Filestore-backed), instead of the runtime stack embedded in the app instance(s) |
| `enable_standalone_autoscaling_app_tier` | `false` | Separate autoscaling app-tier MIG, instead of autoscaling applied directly to the embedded app stack |
| `enable_standalone_new_services` | `false` | Each enabled emerging-tech service gets its own dedicated MIG, instead of running embedded as a container |

When `enable_standalone_web_tier=false` (the default), the load balancer's
backend service attaches to the embedded multi-env app MIG (the `production`
environment, or `dev` if multi-environment is off) instead of a dedicated web
MIG, so the embedded deployment path actually receives traffic.

## GCP-specific step: API enablement

Unlike AWS/Azure, GCP requires each API to be explicitly enabled on the
project before its resources can be created. This root does that first, via
`google_project_service`, for Compute, GKE, Cloud SQL, Secret Manager, IAM,
Storage, Logging, Monitoring, Artifact Registry, Cloud Build, API Gateway,
Filestore, and Firestore.

## GCP-specific step: `google-beta` provider

`google_api_gateway_api` (used when `enable_api_gateway`/`plan_tier` turns on
API hosting) is only available through the `hashicorp/google-beta` provider,
not the standard `hashicorp/google` provider. This root declares both
providers and points that resource at `google-beta` explicitly. Run
`terraform init -upgrade` after pulling changes so the `google-beta` provider
plugin gets downloaded alongside `google`.

## Layout

```text
GCP Project
+-- VPC (google_compute_network)
    +-- Regional subnetwork(s)
        +-- Per-environment MIGs (dev / staging / production, when multi_env)
        +-- Standalone web / GPU / autoscaling / runtime MIGs (opt-in)
        +-- Cloud NAT + Cloud Router (outbound internet for private instances)

Shared GCP resources
+-- Regional external load balancer (forwarding rule + backend service,
|   attached to the standalone web MIG or the embedded app MIG)
+-- Firewall rules
+-- GKE cluster + node pool (when k8s enabled)
+-- Cloud SQL (PostgreSQL) — per environment (when dbaas + multi_env)
+-- Secret Manager secrets — per environment (when secrets enabled)
+-- Storage buckets: compliance logs, DR backup, pipeline artifacts
+-- Artifact Registry + Cloud Build triggers (when cicd enabled)
+-- Monitoring dashboard, alert policy, notification channel, logging sink
+-- Service accounts + IAM custom role (when team_collab enabled)
```

## AWS/Azure-to-GCP resource mapping

| Concept | AWS | Azure | GCP |
|---|---|---|---|
| Compute scaling group | EC2 + Auto Scaling Group | VM Scale Set | Instance Template + Regional MIG + Regional Autoscaler |
| Kubernetes | EKS | AKS | GKE (`google_container_cluster`) |
| Managed database | RDS | PostgreSQL Flexible Server | Cloud SQL (`google_sql_database_instance`) |
| Secrets vault | Secrets Manager | Key Vault | Secret Manager |
| CI/CD | CodePipeline / CodeBuild | Storage-backed pipeline artifacts | Cloud Build + Artifact Registry |
| Load balancer | ALB | Azure LB | Regional backend service + forwarding rule |
| Outbound NAT | NAT Gateway | NAT Gateway | Cloud Router + Cloud NAT |
| Observability | CloudWatch | Azure Monitor / diagnostic settings | Cloud Monitoring + Cloud Logging |
| API hosting | API Gateway | API Management | API Gateway (requires `google-beta`) |
| IAM / RBAC | IAM role + policy | Role Assignment + custom role | IAM member + custom role |
| Persistent runtime storage | EFS | Azure Files (NFS) | Filestore |

## Emerging-tech add-ons

Thirteen optional services (Blockchain, IoT, Chatbot, AR, VR, Metaverse, AI,
RPA, API Management, BaaS, Data Management, VaaS, FaaS) are each controlled
by their own `enable_*` flag. When `enable_standalone_new_services=true`
each enabled service gets its own dedicated MIG; otherwise they run embedded
as containers inside the multi-env app stack. These are independent of
`plan_tier`.

## Service inventory

Containers are started by three `templatefile()`-driven shell scripts
(`app_userdata.sh`, `env_stack_userdata.sh`, `userdata.sh`) — the same logic
across all three cloud roots, aside from the SSH login user (`gcpuser` on
GCP, `ubuntu` on AWS, `azureuser` on Azure) and the persistent storage
backend used by the standalone runtime server (Filestore on GCP, EFS on AWS,
Azure Files on Azure).

**Always embedded in each environment instance** (`env_stack_userdata.sh`):

| Service | Purpose | Port |
|---|---|---|
| Portainer | Docker administration UI | 9000 |
| Web (Tier 1) | Front-end/web container | 8080 |
| App (Tier 2) | Application-tier container | 9090 |
| Redis | In-memory cache/data store | 6379 |

**Runtime stack** — embedded when `enable_runtime_server=true` (via
`env_stack_userdata.sh`'s `runtime_enabled` block), or run on its own
Filestore-backed instance when `enable_standalone_runtime_server=true`
(via `userdata.sh`):

| Service | Purpose | Port (embedded / standalone) |
|---|---|---|
| Python | Python 3.12 runtime workspace | shell only |
| Node.js | Node.js 22 runtime workspace | shell only |
| Java | Eclipse Temurin 21 runtime | shell only |
| Go | Go 1.22 runtime workspace | shell only |
| Jupyter | Notebook environment | 8888 |
| MySQL | Relational database | 3306 |
| MariaDB | MySQL-compatible relational database | 3307 |
| PostgreSQL | Relational database | 5432 |
| MongoDB | Document database | 27017 |
| Apache HTTPD | Web server | 8180 / 8081 |
| Tomcat | Java servlet server | 8181 / 8082 |
| WildFly | Jakarta EE application server | 8182 / 8083 |
| Nginx | Web server (standalone runtime script only) | 8080 |

The standalone runtime instance mounts its data directories from a network
file share so database volumes survive instance replacement; the embedded
version keeps volumes on local Docker storage instead.

**GPU workload** — embedded when `enable_gpu_instance=true` and
`env_stack_userdata.sh`'s `gpu_enabled` is set, or standalone when
`enable_standalone_gpu_worker=true` (via `app_userdata.sh`, one container per
instance, using `ai_container_image` on port `gpu_container_port`, default
8600).

**Emerging-tech add-ons (up to 13)** — embedded per-environment via
`env_stack_userdata.sh`'s `enabled_services` loop, or deployed as their own
instance when `enable_standalone_new_services=true` (via `app_userdata.sh`):

| Service | Port |
|---|---|
| AI | 8501 |
| RPA | 5678 |
| API Management | 8000 |
| BaaS | 8090 |
| Data Management | 8443 |
| VaaS | 8889 |
| FaaS | 8585 |
| Blockchain, IoT, Chatbot, AR, VR, Metaverse | own dedicated port per service |

Only services actually toggled on (`enable_*` variable) are embedded or
deployed — nothing above runs unless its flag is set or its plan tier
includes it.

## Smoke tests

Replace `INSTANCE_IP` with a value from the load-balancer / instance IP
output for the environment being tested:

```bash
curl http://INSTANCE_IP:9000/                  # Portainer
curl http://INSTANCE_IP:8080/                  # Web tier
curl http://INSTANCE_IP:9090/                  # App tier
curl http://INSTANCE_IP:8888/                  # Jupyter (needs ?token=...)
curl http://INSTANCE_IP:8501/v1/models         # AI/TensorFlow-style service, if enabled
```

Database and cache ports (3306, 3307, 5432, 27017, 6379) are intentionally
not exposed for public curl testing — connect from inside the VPC, or via
an SSH tunnel, instead.

## State safety

Use a distinct backend/state file per cloud root (e.g. `gcp.tfstate`) so that
AWS and Azure resource addresses are never mixed into the GCP state.

```bash
terraform init -reconfigure
```

## GCP authentication

Authenticate without putting credentials in Terraform files:

```bash
gcloud auth application-default login
gcloud config set project YOUR_PROJECT_ID
```

`project_id` has no default in this configuration — set it via
`terraform.tfvars` (recommended: copy from `terraform.tfvars.example` if one
is provided) or `-var`.

## Validate without deploying

```bash
terraform init -upgrade
terraform fmt -recursive -check
terraform validate
terraform plan
```

Use `-upgrade` at least once after pulling changes, so the `google-beta`
provider plugin is installed alongside `google`. `terraform plan` previews
changes and does not create billable resources. Stop here unless a real
deployment has been approved.

## Billing warning

Do not run `terraform apply` or `terraform apply -auto-approve` unless a real,
billable deployment has been approved. Depending on `plan_tier` and the
`enable_*` overrides selected, an apply can create a GKE cluster, multiple
Cloud SQL instances, multiple MIG-backed compute pools, load balancers, NAT
gateways, storage buckets, and Secret Manager secrets. Confirm project quota
before an approved deployment.

## Network access

Public access is disabled by default in the firewall rules; only open the
ports actually needed, and prefer trusted CIDR ranges over `0.0.0.0/0`.

## Outputs

Key outputs after an approved deployment:

```bash
terraform output vpc_id
terraform output web_lb_public_ip
terraform output web_server_mig_name
terraform output additional_gke_cluster_name
terraform output redis_vm_name
terraform output gpu_worker_mig_name
terraform output autoscaling_app_mig_name
terraform output runtime_server_mig_name
terraform output managed_db_connection_names
terraform output secrets_vault_ids
terraform output backup_vault_names
terraform output compliance_logs_buckets
terraform output dr_backup_buckets
terraform output pipeline_artifacts_bucket
terraform output developer_custom_role_id
terraform output codepipeline_service_account_emails
terraform output codebuild_service_account_emails
terraform output new_services_enabled
```

`web_server_mig_name`, `redis_vm_name`, `gpu_worker_mig_name`,
`autoscaling_app_mig_name`, and `runtime_server_mig_name` return `null`
unless the corresponding standalone toggle is enabled — by default those
workloads run embedded in the per-environment app stack.

## Sensitive local files

Never share or commit `terraform.tfvars`, `terraform.tfstate*`, `tfplan`,
`*.json` service-account keys, or the SSH public key path referenced by
`ssh_public_key_path`.

## Before production use

- Move state to a locked, encrypted GCS backend.
- Passwords (`db_password` and the `runtime_*_password` / `runtime_jupyter_token`
  variables) auto-generate via `random_password` when left blank in
  `terraform.tfvars` — for production, move the generated values into Secret
  Manager instead of leaving them only in state.
- Restrict the default firewall rules to specific trusted CIDRs before any
  public exposure.
- Pin container image tags used in `custom_data`/startup scripts instead of
  `latest`.
