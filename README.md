# DevCloud — Google Cloud Platform implementation

This Terraform root is the GCP version of the multi-cloud DevCloud platform.
A single `plan_tier` variable (`startup_growth` or `sme_production`) decides
which features are provisioned; individual `enable_*` variables can override
any feature on regardless of tier. The same logic exists, resource-for-resource,
in the AWS and Azure roots.

## Plan tiers

| Feature | startup_growth | sme_production |
|---|---|---|
| Managed Kubernetes (GKE) | ✅ | ✅ |
| Multi-environment (dev/staging/production) | ❌ | ✅ |
| CI/CD (Cloud Build + Artifact Registry) | ❌ | ✅ |
| Managed database (Cloud SQL) | ❌ | ✅ |
| API hosting (API Gateway) | ❌ | ✅ |
| Observability (Monitoring + Logging) | ❌ | ✅ |
| Backup snapshots | ❌ | ✅ |
| Secrets vault (Secret Manager) | ❌ | ✅ |
| Extended DR zone | ❌ | ✅ |
| Autoscaling | ❌ | ✅ |
| Team collaboration / IAM RBAC | ❌ | ✅ |
| GPU instance | Off by default in both tiers — toggle explicitly with `enable_gpu_instance` |

Any `enable_*` variable set to `true` turns its feature on even if the chosen
plan tier does not include it (manual override always wins).

## GCP-specific step: API enablement

Unlike AWS/Azure, GCP requires each API to be explicitly enabled on the
project before its resources can be created. This root does that first, via
`google_project_service`, for Compute, GKE, Cloud SQL, Secret Manager, IAM,
Storage, Logging, Monitoring, Artifact Registry, Cloud Build, API Gateway,
Filestore, and Firestore.

## Layout

```text
GCP Project
+-- VPC (google_compute_network)
    +-- Regional subnetwork(s)
        +-- Per-environment MIGs (dev / staging / production, when multi_env)
        +-- Standalone web / GPU / autoscaling / runtime MIGs (opt-in)
        +-- Cloud NAT + Cloud Router (outbound internet for private instances)

Shared GCP resources
+-- Regional external load balancer (forwarding rule + backend service)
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
| API hosting | API Gateway | API Management | API Gateway |
| IAM / RBAC | IAM role + policy | Role Assignment + custom role | IAM member + custom role |

## Emerging-tech add-ons

Thirteen optional standalone services (Blockchain, IoT, Chatbot, AR, VR,
Metaverse, AI, RPA, API Management, BaaS, Data Management, VaaS, FaaS) are
each controlled by their own `enable_*` flag and, when `enable_standalone_new_services`
is on, deployed as their own MIG. These are independent of `plan_tier`.

## Service inventory

Containers are started by three `templatefile()`-driven shell scripts
(`app_userdata.sh`, `env_stack_userdata.sh`, `userdata.sh`) — the same scripts
across all three cloud roots, aside from OS-user naming.

**Always embedded in each environment instance** (`env_stack_userdata.sh`):

| Service | Purpose | Port |
|---|---|---|
| Portainer | Docker administration UI | 9000 |
| Web (Tier 1) | Front-end/web container | 8080 |
| App (Tier 2) | Application-tier container | 9090 |
| Redis | In-memory cache/data store | 6379 |

**Runtime stack** — embedded when `enable_runtime_server=true` (via
`env_stack_userdata.sh`'s `runtime_enabled` block), or run on its own
NFS/Filestore-backed instance when `enable_standalone_runtime_server=true`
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
instance).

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
not exposed for public curl testing — connect from inside the VPC/VNet, or
via an SSH tunnel, instead.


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

## Validate without deploying

```bash
terraform init -reconfigure
terraform fmt -recursive -check
terraform validate
terraform plan
```

`terraform plan` previews changes and does not create billable resources.
Stop here unless a real deployment has been approved.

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
terraform output additional_gke_cluster_name
terraform output managed_db_connection_names
terraform output secrets_vault_ids
terraform output pipeline_artifacts_bucket
terraform output new_services_enabled
```

## Sensitive local files

Never share or commit `terraform.tfvars`, `terraform.tfstate*`, `*.json`
service-account keys, or the SSH public key path referenced by
`ssh_public_key_path`.

## Before production use

- Move state to a locked, encrypted GCS backend.
- Put all generated passwords (`random_password` resources for the DB and
  runtime services) into Secret Manager rather than leaving them in state.
- Restrict the default firewall rules to specific trusted CIDRs before any
  public exposure.
- Pin container image tags used in `custom_data`/startup scripts instead of
  `latest`.
