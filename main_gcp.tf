
terraform {
  backend "gcs" {
    bucket = "REPLACE-WITH-YOUR-UNIQUE-GCS-BUCKET-NAME"
    prefix = "devcloud/gcp/state"
  }

  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 6.0"
    }
    google-beta = {
      source  = "hashicorp/google-beta"
      version = "~> 6.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
  }
}

provider "google" {
  project = var.project_id
  region  = var.region
}

provider "google-beta" {
  project = var.project_id
  region  = var.region
}

variable "plan_tier" {
  description = "Which plan to deploy: 'startup_growth' or 'sme_production'"
  type        = string
  default     = "startup_growth"
}

variable "project_id" {
  description = "GCP project ID to deploy into"
  type        = string
}

variable "region" {
  type    = string
  default = "us-central1"
}

variable "zone" {
  type    = string
  default = "us-central1-a"
}

variable "enable_gpu_instance" {
  type    = bool
  default = false
}

variable "enable_additional_k8s_cluster" {
  type    = bool
  default = false
}

variable "enable_extended_dr_zone" {
  type    = bool
  default = false
}

variable "enable_compliance_logging" {
  type    = bool
  default = true
}

variable "enable_autoscaling" {
  type    = bool
  default = false
}

variable "enable_managed_database" {
  type    = bool
  default = false
}

variable "enable_secrets_vault" {
  type    = bool
  default = false
}

variable "enable_observability" {
  description = "Manual override — leave false and let plan_tier control this (on for sme_production, off for startup_growth)"
  type        = bool
  default     = false
}

variable "enable_api_gateway" {
  type    = bool
  default = false
}

variable "enable_backup_plan" {
  type    = bool
  default = false
}

variable "enable_multi_environment" {
  type    = bool
  default = false
}

variable "enable_cicd_pipeline" {
  type    = bool
  default = false
}

variable "enable_runtime_server" {
  type    = bool
  default = false
}

variable "db_password" {
  description = "Leave empty to auto-generate via random_password."
  type      = string
  default   = ""
  sensitive = true
}

variable "github_repo" {
  type    = string
  default = "your-org/your-repo"
}

variable "github_branch" {
  type    = string
  default = "main"
}

variable "github_pat_token" {
  description = "GitHub PAT used by Cloud Build trigger for CI/CD (leave empty to skip trigger creation)"
  type        = string
  default     = ""
  sensitive   = true
}

variable "ssh_public_key_path" {
  description = "Local path to the SSH public key file used for compute instance access"
  type        = string
  default     = "~/.ssh/id_rsa.pub"
}

variable "environment" {
  type    = string
  default = "dev"
}

variable "app_container_image" {
  description = "Docker image run by web_server / gpu_worker / env_app_server instances (cattle pattern: instance is disposable, app logic lives in the container)"
  type        = string
  default     = "nginx:latest"
}

variable "web_container_image" {
  description = "Docker image run by the standalone web tier / load-balanced web instances"
  type        = string
  default     = "nginx:latest"
}

variable "runtime_instance_type" {
  type    = string
  default = "e2-medium"
}

variable "runtime_root_volume_size" {
  type    = number
  default = 30
}

variable "runtime_allowed_admin_cidr" {
  description = "IP range allowed to reach database ports on the runtime server (don't use 0.0.0.0/0 in production)"
  type        = string
  default     = "127.0.0.1/32"
}

variable "gpu_container_port" {
  description = "Host/container port exposed by the GPU worker container"
  type        = number
  default     = 8600
}

variable "runtime_mysql_root_password" {
  description = "Leave empty to auto-generate via random_password."
  type      = string
  default   = ""
  sensitive = true
}

variable "runtime_mysql_user_password" {
  description = "Leave empty to auto-generate via random_password."
  type      = string
  default   = ""
  sensitive = true
}

variable "runtime_mariadb_root_password" {
  description = "Leave empty to auto-generate via random_password."
  type      = string
  default   = ""
  sensitive = true
}

variable "runtime_mariadb_user_password" {
  description = "Leave empty to auto-generate via random_password."
  type      = string
  default   = ""
  sensitive = true
}

variable "runtime_postgres_password" {
  description = "Leave empty to auto-generate via random_password."
  type      = string
  default   = ""
  sensitive = true
}

variable "runtime_mongodb_password" {
  description = "Leave empty to auto-generate via random_password."
  type      = string
  default   = ""
  sensitive = true
}

variable "runtime_jupyter_token" {
  description = "Leave empty to auto-generate via random_password."
  type      = string
  default   = ""
  sensitive = true
}

variable "dr_region" {
  description = "GCP region used for disaster-recovery / backup replication"
  type        = string
  default     = "us-west1"
}

variable "developers_group_email" {
  description = "Google Group email granted developer IAM access (leave empty to skip binding)"
  type        = string
  default     = ""
}

variable "enable_standalone_web_tier" {
  type    = bool
  default = false
}

variable "enable_standalone_runtime_server" {
  type    = bool
  default = false
}

variable "enable_standalone_gpu_worker" {
  type    = bool
  default = false
}

variable "enable_standalone_autoscaling_app_tier" {
  type    = bool
  default = false
}

variable "enable_standalone_redis" {
  type    = bool
  default = false
}

variable "enable_standalone_new_services" {
  type    = bool
  default = false
}

variable "enable_blockchain" {
  type    = bool
  default = false
}

variable "enable_iot" {
  type    = bool
  default = false
}

variable "enable_chatbot" {
  type    = bool
  default = false
}

variable "enable_ar" {
  type    = bool
  default = false
}

variable "enable_vr" {
  type    = bool
  default = false
}

variable "enable_metaverse" {
  type    = bool
  default = false
}

variable "enable_ai" {
  type    = bool
  default = false
}

variable "enable_rpa" {
  type    = bool
  default = false
}

variable "enable_api_management" {
  type    = bool
  default = false
}

variable "enable_baas" {
  type    = bool
  default = false
}

variable "enable_data_management" {
  type    = bool
  default = false
}

variable "enable_vaas" {
  type    = bool
  default = false
}

variable "enable_faas" {
  type    = bool
  default = false
}

variable "blockchain_container_image" {
  description = "Blockchain node (Hyperledger Fabric peer)"
  type        = string
  default     = "hyperledger/fabric-peer:latest"
}

variable "iot_container_image" {
  description = "IoT message broker (Eclipse Mosquitto / MQTT)"
  type        = string
  default     = "eclipse-mosquitto:latest"
}

variable "chatbot_container_image" {
  description = "Chatbot / conversational AI engine (Rasa)"
  type        = string
  default     = "rasa/rasa:latest"
}

variable "ar_container_image" {
  description = "AR content/asset delivery server"
  type        = string
  default     = "nginx:latest"
}

variable "vr_container_image" {
  description = "VR content/asset delivery server"
  type        = string
  default     = "nginx:latest"
}

variable "metaverse_container_image" {
  description = "Metaverse world/session server"
  type        = string
  default     = "nginx:latest"
}

variable "ai_container_image" {
  description = "AI model serving (TensorFlow Serving)"
  type        = string
  default     = "tensorflow/serving:latest"
}

variable "rpa_container_image" {
  description = "RPA / workflow automation engine (n8n)"
  type        = string
  default     = "n8nio/n8n:latest"
}

variable "api_management_container_image" {
  description = "API Management gateway (Kong)"
  type        = string
  default     = "kong:latest"
}

variable "baas_container_image" {
  description = "Backend-as-a-Service platform (Appwrite)"
  type        = string
  default     = "appwrite/appwrite:latest"
}

variable "data_management_container_image" {
  description = "Data Management / ETL platform (Apache NiFi)"
  type        = string
  default     = "apache/nifi:latest"
}

variable "vaas_container_image" {
  description = "Video-as-a-Service streaming server (MediaMTX)"
  type        = string
  default     = "bluenviron/mediamtx:latest"
}

variable "faas_container_image" {
  description = "Function-as-a-Service gateway (OpenFaaS)"
  type        = string
  default     = "openfaas/faas-netes:latest"
}

locals {
  required_apis = [
    "compute.googleapis.com",
    "container.googleapis.com",
    "sqladmin.googleapis.com",
    "servicenetworking.googleapis.com",
    "secretmanager.googleapis.com",
    "iam.googleapis.com",
    "cloudresourcemanager.googleapis.com",
    "storage.googleapis.com",
    "logging.googleapis.com",
    "monitoring.googleapis.com",
    "artifactregistry.googleapis.com",
    "cloudbuild.googleapis.com",
    "apigateway.googleapis.com",
    "servicemanagement.googleapis.com",
    "servicecontrol.googleapis.com",
    "file.googleapis.com",
    "firestore.googleapis.com",
  ]
}

resource "google_project_service" "required" {
  for_each                  = toset(local.required_apis)
  project                   = var.project_id
  service                   = each.value
  disable_dependent_services = false
  disable_on_destroy        = false
}

locals {
  plan_features = {
    startup_growth = {
      k8s              = true
      multi_env        = false
      cicd             = false
      dbaas            = false
      api              = false
      observability    = false
      gpu              = false
      backup           = false
      secrets          = false
      dr               = false
      autoscaling      = false
      team_collab      = false
    }
    sme_production = {
      k8s              = true
      multi_env        = true
      cicd             = true
      dbaas            = true
      api              = true
      observability    = true
      gpu              = false
      backup           = true
      secrets          = true
      dr               = true
      autoscaling      = true
      team_collab      = true
    }
  }

  k8s_effective            = var.enable_additional_k8s_cluster || local.plan_features[var.plan_tier].k8s
  multi_environment_effective = var.enable_multi_environment || local.plan_features[var.plan_tier].multi_env
  cicd_effective           = var.enable_cicd_pipeline || local.plan_features[var.plan_tier].cicd
  dbaas_effective          = var.enable_managed_database || local.plan_features[var.plan_tier].dbaas
  api_gateway_effective    = var.enable_api_gateway || local.plan_features[var.plan_tier].api
  observability_effective  = var.enable_observability || local.plan_features[var.plan_tier].observability
  gpu_effective            = var.enable_gpu_instance || local.plan_features[var.plan_tier].gpu
  backup_effective         = var.enable_backup_plan || local.plan_features[var.plan_tier].backup
  secrets_effective        = var.enable_secrets_vault || local.plan_features[var.plan_tier].secrets
  dr_effective             = var.enable_extended_dr_zone || local.plan_features[var.plan_tier].dr
  autoscaling_effective    = var.enable_autoscaling || local.plan_features[var.plan_tier].autoscaling
  team_collab_effective    = local.plan_features[var.plan_tier].team_collab
}

resource "random_password" "db_password" {
  length           = 24
  special          = true
  min_upper        = 2
  min_lower        = 2
  min_numeric      = 2
  min_special      = 2
  override_special = "!#$%"
}

resource "random_string" "storage_suffix" {
  length  = 5
  special = false
  upper   = false
}

locals {
  db_password_effective = var.db_password != "" ? var.db_password : random_password.db_password.result

  ssh_public_key_content = file(pathexpand(var.ssh_public_key_path))
}

resource "random_password" "runtime_mysql_root" {
  length           = 20
  special          = true
  override_special = "!#$%"
}
resource "random_password" "runtime_mysql_user" {
  length           = 20
  special          = true
  override_special = "!#$%"
}
resource "random_password" "runtime_mariadb_root" {
  length           = 20
  special          = true
  override_special = "!#$%"
}
resource "random_password" "runtime_mariadb_user" {
  length           = 20
  special          = true
  override_special = "!#$%"
}
resource "random_password" "runtime_postgres" {
  length           = 20
  special          = true
  override_special = "!#$%"
}
resource "random_password" "runtime_mongodb" {
  length           = 20
  special          = true
  override_special = "!#$%"
}
resource "random_password" "runtime_jupyter_token" {
  length  = 24
  special = false
}

locals {
  runtime_mysql_root_password_effective   = var.runtime_mysql_root_password != "" ? var.runtime_mysql_root_password : random_password.runtime_mysql_root.result
  runtime_mysql_user_password_effective    = var.runtime_mysql_user_password != "" ? var.runtime_mysql_user_password : random_password.runtime_mysql_user.result
  runtime_mariadb_root_password_effective  = var.runtime_mariadb_root_password != "" ? var.runtime_mariadb_root_password : random_password.runtime_mariadb_root.result
  runtime_mariadb_user_password_effective  = var.runtime_mariadb_user_password != "" ? var.runtime_mariadb_user_password : random_password.runtime_mariadb_user.result
  runtime_postgres_password_effective      = var.runtime_postgres_password != "" ? var.runtime_postgres_password : random_password.runtime_postgres.result
  runtime_mongodb_password_effective       = var.runtime_mongodb_password != "" ? var.runtime_mongodb_password : random_password.runtime_mongodb.result
  runtime_jupyter_token_effective          = var.runtime_jupyter_token != "" ? var.runtime_jupyter_token : random_password.runtime_jupyter_token.result
}

resource "google_compute_network" "main_vpc" {
  name                    = "production-vpc"
  auto_create_subnetworks = false

  depends_on = [google_project_service.required]
}

resource "google_compute_subnetwork" "main_subnet" {
  name          = "production-subnet"
  ip_cidr_range = "10.0.1.0/24"
  region        = var.region
  network       = google_compute_network.main_vpc.id
}

resource "google_compute_subnetwork" "main_subnet_2" {
  name          = "main-subnet-2"
  ip_cidr_range = "10.0.2.0/24"
  region        = var.region
  network       = google_compute_network.main_vpc.id
}

resource "google_compute_global_address" "private_db_range" {
  count         = local.dbaas_effective ? 1 : 0
  name          = "db-private-services-range"
  purpose       = "VPC_PEERING"
  address_type  = "INTERNAL"
  prefix_length = 16
  network       = google_compute_network.main_vpc.id
}

resource "google_service_networking_connection" "private_db_connection" {
  count                   = local.dbaas_effective ? 1 : 0
  network                 = google_compute_network.main_vpc.id
  service                 = "servicenetworking.googleapis.com"
  reserved_peering_ranges = [google_compute_global_address.private_db_range[0].name]
}

resource "google_compute_router" "main_router" {
  name    = "production-nat-router"
  region  = var.region
  network = google_compute_network.main_vpc.id
}

resource "google_compute_router_nat" "main_nat" {
  name                               = "production-nat-gateway"
  router                             = google_compute_router.main_router.name
  region                             = var.region
  nat_ip_allocate_option             = "AUTO_ONLY"
  source_subnetwork_ip_ranges_to_nat = "ALL_SUBNETWORKS_ALL_IP_RANGES"
}

resource "google_compute_firewall" "web_fw" {
  name    = "web-server-fw"
  network = google_compute_network.main_vpc.id

  allow {
    protocol = "tcp"
    ports    = ["80", "443"]
  }

  source_ranges = ["0.0.0.0/0"]
  target_tags   = ["web-server"]
}

resource "google_compute_firewall" "allow_ssh" {
  name    = "allow-ssh"
  network = google_compute_network.main_vpc.id

  allow {
    protocol = "tcp"
    ports    = ["22"]
  }

  source_ranges = ["0.0.0.0/0"]
}

resource "google_compute_address" "web_lb_ip" {
  name         = "web-lb-public-ip"
  region       = var.region
  address_type = "EXTERNAL"
}

resource "google_compute_region_health_check" "web_lb_probe" {
  name                = "web-http-probe"
  region              = var.region
  check_interval_sec  = 15
  healthy_threshold   = 2
  unhealthy_threshold = 2

  tcp_health_check {
    port = 8080
  }
}

resource "google_compute_region_backend_service" "web_lb_pool" {
  name                  = "web-backend-pool"
  region                = var.region
  protocol              = "TCP"
  load_balancing_scheme = "EXTERNAL"
  health_checks         = [google_compute_region_health_check.web_lb_probe.id]

  dynamic "backend" {
    for_each = var.enable_standalone_web_tier ? [1] : []
    content {
      group = google_compute_region_instance_group_manager.web_mig[0].instance_group
    }
  }

  dynamic "backend" {
    for_each = var.enable_standalone_web_tier ? toset([]) : (local.multi_environment_effective ? toset(["production"]) : toset(["dev"]))
    content {
      group = google_compute_region_instance_group_manager.env_app_mig[backend.value].instance_group
    }
  }
}

resource "google_compute_forwarding_rule" "web_lb_rule_http" {
  name                  = "web-http-rule"
  region                = var.region
  ip_address            = google_compute_address.web_lb_ip.id
  ip_protocol           = "TCP"
  port_range            = "80"
  load_balancing_scheme = "EXTERNAL"
  backend_service       = google_compute_region_backend_service.web_lb_pool.id
}

resource "google_compute_instance_template" "web_template" {
  count        = var.enable_standalone_web_tier ? 1 : 0
  name_prefix  = "web-server-tmpl-"
  machine_type = "e2-small"
  tags         = ["web-server"]

  disk {
    source_image = "ubuntu-os-cloud/ubuntu-2204-lts"
    auto_delete  = true
    boot         = true
    disk_size_gb = var.plan_tier == "sme_production" ? 500 : 250
    disk_type    = "pd-ssd"
  }

  network_interface {
    subnetwork = google_compute_subnetwork.main_subnet.id
    access_config {}
  }

  metadata = {
    ssh-keys       = "gcpuser:${local.ssh_public_key_content}"
    startup-script = templatefile("${path.module}/app_userdata.sh", {
      container_name  = "production-web-app"
      container_image = var.app_container_image
      host_port        = 8080
      container_port   = 80
    })
  }

  lifecycle {
    create_before_destroy = true
  }
}

resource "google_compute_region_instance_group_manager" "web_mig" {
  count              = var.enable_standalone_web_tier ? 1 : 0
  name               = "web-server-mig"
  region             = var.region
  base_instance_name = "web-server"
  target_size        = 1

  version {
    instance_template = google_compute_instance_template.web_template[0].id
  }

  named_port {
    name = "http"
    port = 8080
  }
}

resource "google_compute_firewall" "redis_fw" {
  count   = var.enable_standalone_redis ? 1 : 0
  name    = "redis-fw"
  network = google_compute_network.main_vpc.id

  allow {
    protocol = "tcp"
    ports    = ["6379"]
  }

  source_ranges = ["10.0.0.0/16"]
  target_tags   = ["redis-server"]
}

resource "google_compute_instance" "redis_vm" {
  count        = var.enable_standalone_redis ? 1 : 0
  name         = "redis-server"
  machine_type = "e2-small"
  zone         = var.zone
  tags         = ["redis-server"]

  boot_disk {
    initialize_params {
      image = "ubuntu-os-cloud/ubuntu-2204-lts"
      size  = 30
      type  = "pd-ssd"
    }
  }

  network_interface {
    subnetwork = google_compute_subnetwork.main_subnet.id
    access_config {}
  }

  metadata = {
    ssh-keys       = "gcpuser:${local.ssh_public_key_content}"
    startup-script = templatefile("${path.module}/app_userdata.sh", {
      container_name  = "redis"
      container_image = "redis:latest"
      host_port        = 6379
      container_port   = 6379
    })
  }
}

resource "google_compute_subnetwork" "gke_subnet" {
  count                    = local.k8s_effective ? 1 : 0
  name                     = "gke-subnet"
  ip_cidr_range            = "10.0.4.0/24"
  region                   = var.region
  network                  = google_compute_network.main_vpc.id
  private_ip_google_access = true

  secondary_ip_range {
    range_name    = "gke-pods"
    ip_cidr_range = "10.4.0.0/16"
  }
  secondary_ip_range {
    range_name    = "gke-services"
    ip_cidr_range = "10.5.0.0/20"
  }
}

resource "google_container_cluster" "additional_gke" {
  count    = local.k8s_effective ? 1 : 0
  name     = "additional-gke-cluster"
  location = var.region

  network    = google_compute_network.main_vpc.id
  subnetwork = google_compute_subnetwork.gke_subnet[0].id

  ip_allocation_policy {
    cluster_secondary_range_name  = "gke-pods"
    services_secondary_range_name = "gke-services"
  }

  remove_default_node_pool = true
  initial_node_count       = 1
}

resource "google_container_node_pool" "additional_gke_nodes" {
  count      = local.k8s_effective ? 1 : 0
  name       = "default-pool"
  location   = var.region
  cluster    = google_container_cluster.additional_gke[0].name
  node_count = 1

  node_config {
    machine_type = "e2-medium"
  }
}

resource "google_compute_instance_template" "gpu_worker_template" {
  count        = local.gpu_effective && var.enable_standalone_gpu_worker ? 1 : 0
  name_prefix  = "gpu-worker-tmpl-"
  machine_type = "n1-standard-4"

  disk {
    source_image = "ubuntu-os-cloud/ubuntu-2204-lts"
    auto_delete  = true
    boot         = true
    disk_size_gb = 50
    disk_type    = "pd-ssd"
  }

  guest_accelerator {
    type  = "nvidia-tesla-t4"
    count = 1
  }

  scheduling {
    on_host_maintenance = "TERMINATE"
    automatic_restart   = true
  }

  network_interface {
    subnetwork = google_compute_subnetwork.main_subnet.id
    access_config {}
  }

  metadata = {
    ssh-keys       = "gcpuser:${local.ssh_public_key_content}"
    startup-script = templatefile("${path.module}/app_userdata.sh", {
      container_name  = "gpu-ai-worker"
      container_image = var.ai_container_image
      host_port        = var.gpu_container_port
      container_port   = var.gpu_container_port
    })
  }

  lifecycle {
    create_before_destroy = true
  }
}

resource "google_compute_region_instance_group_manager" "gpu_worker_mig" {
  count              = local.gpu_effective && var.enable_standalone_gpu_worker ? 1 : 0
  name               = "gpu-worker-mig"
  region             = var.region
  base_instance_name = "gpu-worker"
  target_size        = 1

  version {
    instance_template = google_compute_instance_template.gpu_worker_template[0].id
  }
}

resource "google_storage_bucket" "dr_backup" {
  for_each                    = local.dr_effective ? toset(["dev", "staging", "production"]) : toset([])
  name                        = "drbackupsa-${each.key}-${random_string.storage_suffix.result}"
  depends_on                  = [google_project_service.required]
  location                    = var.dr_region
  storage_class               = "STANDARD"
  uniform_bucket_level_access = true

  versioning {
    enabled = true
  }
}

resource "google_storage_bucket" "compliance_logs" {
  for_each                    = var.enable_compliance_logging ? toset(["dev", "staging", "production"]) : toset([])
  name                        = "compliancesa-${each.key}-${random_string.storage_suffix.result}"
  depends_on                  = [google_project_service.required]
  location                    = var.region
  storage_class               = "STANDARD"
  uniform_bucket_level_access = true

  versioning {
    enabled = true
  }
}

resource "google_logging_project_sink" "compliance_trail" {
  for_each               = var.enable_compliance_logging ? toset(["dev", "staging", "production"]) : toset([])
  name                   = "compliance-trail-${each.key}"
  destination            = "storage.googleapis.com/${google_storage_bucket.compliance_logs[each.key].name}"
  filter                 = "resource.labels.project_id=\"${var.project_id}\""
  unique_writer_identity = true
}

resource "google_storage_bucket_iam_member" "compliance_sink_writer" {
  for_each = var.enable_compliance_logging ? toset(["dev", "staging", "production"]) : toset([])
  bucket   = google_storage_bucket.compliance_logs[each.key].name
  role     = "roles/storage.objectCreator"
  member   = google_logging_project_sink.compliance_trail[each.key].writer_identity
}

resource "google_compute_instance_template" "app_template" {
  count        = local.autoscaling_effective && var.enable_standalone_autoscaling_app_tier ? 1 : 0
  name_prefix  = "app-server-tmpl-"
  machine_type = "e2-small"

  disk {
    source_image = "ubuntu-os-cloud/ubuntu-2204-lts"
    auto_delete  = true
    boot         = true
    disk_size_gb = 100
    disk_type    = "pd-ssd"
  }

  network_interface {
    subnetwork = google_compute_subnetwork.main_subnet.id
    access_config {}
  }

  metadata = {
    ssh-keys       = "gcpuser:${local.ssh_public_key_content}"
    startup-script = templatefile("${path.module}/app_userdata.sh", {
      container_name  = "production-app"
      container_image = var.app_container_image
      host_port        = 8080
      container_port   = 80
    })
  }

  lifecycle {
    create_before_destroy = true
  }
}

resource "google_compute_region_instance_group_manager" "app_mig" {
  count              = local.autoscaling_effective && var.enable_standalone_autoscaling_app_tier ? 1 : 0
  name               = "app-server-mig"
  region             = var.region
  base_instance_name = "app-server"
  target_size        = 1

  version {
    instance_template = google_compute_instance_template.app_template[0].id
  }
}

resource "google_compute_region_autoscaler" "app_autoscale" {
  count  = local.autoscaling_effective && var.enable_standalone_autoscaling_app_tier ? 1 : 0
  name   = "app-autoscale"
  region = var.region
  target = google_compute_region_instance_group_manager.app_mig[0].id

  autoscaling_policy {
    min_replicas = 1
    max_replicas = 5
    cpu_utilization {
      target = 0.6
    }
  }
}

resource "google_compute_region_autoscaler" "env_app_autoscale" {
  for_each = local.autoscaling_effective && !var.enable_standalone_autoscaling_app_tier ? (local.multi_environment_effective ? toset(["dev", "staging", "production"]) : toset(["dev"])) : toset([])
  name     = "env-app-autoscale-${each.key}"
  region   = var.region
  target   = google_compute_region_instance_group_manager.env_app_mig[each.key].id

  autoscaling_policy {
    min_replicas = 1
    max_replicas = 5
    cpu_utilization {
      target = 0.6
    }
  }
}

resource "google_sql_database_instance" "managed_db" {
  for_each            = local.dbaas_effective ? (local.multi_environment_effective ? toset(["dev", "staging", "production"]) : toset(["dev"])) : toset([])
  name                = "managed-db-${each.key}-${random_string.storage_suffix.result}"
  region              = var.region
  database_version    = "POSTGRES_15"
  deletion_protection = false

  depends_on = [google_service_networking_connection.private_db_connection]

  settings {
    tier = "db-f1-micro"
    ip_configuration {
      ipv4_enabled    = false
      private_network = google_compute_network.main_vpc.id
    }
  }
}

resource "google_sql_database" "managed_db_name" {
  for_each = local.dbaas_effective ? (local.multi_environment_effective ? toset(["dev", "staging", "production"]) : toset(["dev"])) : toset([])
  name     = "appdb"
  instance = google_sql_database_instance.managed_db[each.key].name
}

resource "google_sql_user" "managed_db_user" {
  for_each = local.dbaas_effective ? (local.multi_environment_effective ? toset(["dev", "staging", "production"]) : toset(["dev"])) : toset([])
  name     = "appadmin"
  instance = google_sql_database_instance.managed_db[each.key].name
  password = local.db_password_effective
}

resource "google_sql_database_instance" "managed_mysql_db" {
  for_each            = local.dbaas_effective ? (local.multi_environment_effective ? toset(["dev", "staging", "production"]) : toset(["dev"])) : toset([])
  name                = "managed-mysql-${each.key}-${random_string.storage_suffix.result}"
  region              = var.region
  database_version    = "MYSQL_8_0"
  deletion_protection = false

  depends_on = [google_service_networking_connection.private_db_connection]

  settings {
    tier = "db-f1-micro"
    ip_configuration {
      ipv4_enabled    = false
      private_network = google_compute_network.main_vpc.id
    }
  }
}

resource "google_sql_database" "managed_mysql_db_name" {
  for_each = local.dbaas_effective ? (local.multi_environment_effective ? toset(["dev", "staging", "production"]) : toset(["dev"])) : toset([])
  name     = "appdb"
  instance = google_sql_database_instance.managed_mysql_db[each.key].name
}

resource "google_sql_user" "managed_mysql_db_user" {
  for_each = local.dbaas_effective ? (local.multi_environment_effective ? toset(["dev", "staging", "production"]) : toset(["dev"])) : toset([])
  name     = "appadmin"
  instance = google_sql_database_instance.managed_mysql_db[each.key].name
  password = local.db_password_effective
}

resource "google_firestore_database" "managed_mongo_equivalent" {
  for_each    = local.dbaas_effective ? (local.multi_environment_effective ? toset(["dev", "staging", "production"]) : toset(["dev"])) : toset([])
  project     = var.project_id
  name        = "mongo-equivalent-${each.key}"
  location_id = var.region
  type        = "FIRESTORE_NATIVE"
  depends_on  = [google_project_service.required]
}

resource "google_secret_manager_secret" "app_secrets" {
  for_each   = local.secrets_effective ? (local.multi_environment_effective ? toset(["dev", "staging", "production"]) : toset(["dev"])) : toset([])
  secret_id  = "app-secrets-${each.key}"
  depends_on = [google_project_service.required]

  replication {
    auto {}
  }
}

resource "google_secret_manager_secret_version" "app_secrets_version" {
  for_each    = local.secrets_effective ? (local.multi_environment_effective ? toset(["dev", "staging", "production"]) : toset(["dev"])) : toset([])
  secret      = google_secret_manager_secret.app_secrets[each.key].id
  secret_data = local.db_password_effective
}

resource "google_monitoring_notification_channel" "alerts" {
  for_each     = local.observability_effective ? (local.multi_environment_effective ? toset(["dev", "staging", "production"]) : toset(["dev"])) : toset([])
  display_name = "alerts-${each.key}"
  depends_on   = [google_project_service.required]
  type         = "email"

  labels = {
    email_address = "ops@example.com"
  }
}

resource "google_monitoring_alert_policy" "high_cpu" {
  for_each     = local.observability_effective ? (local.multi_environment_effective ? toset(["dev", "staging", "production"]) : toset(["dev"])) : toset([])
  display_name = "high-cpu-${each.key}"
  combiner     = "OR"

  conditions {
    display_name = "CPU above 80%"
    condition_threshold {
      filter          = "resource.type=\"gce_instance\" AND metric.type=\"compute.googleapis.com/instance/cpu/utilization\""
      comparison      = "COMPARISON_GT"
      threshold_value = 0.8
      duration        = "300s"

      aggregations {
        alignment_period   = "60s"
        per_series_aligner = "ALIGN_MEAN"
      }
    }
  }

  notification_channels = [google_monitoring_notification_channel.alerts[each.key].id]
}

resource "google_monitoring_dashboard" "main_dashboard" {
  count          = local.observability_effective ? 1 : 0
  dashboard_json = jsonencode({
    displayName = "Production Overview"
    gridLayout = {
      widgets = [
        {
          title = "CPU Utilization"
          xyChart = {
            dataSets = [{
              timeSeriesQuery = {
                timeSeriesFilter = {
                  filter = "resource.type=\"gce_instance\" AND metric.type=\"compute.googleapis.com/instance/cpu/utilization\""
                }
              }
            }]
          }
        }
      ]
    }
  })
}

resource "google_api_gateway_api" "main_api" {
  provider   = google-beta
  count      = local.api_gateway_effective ? 1 : 0
  api_id     = "main-api"
  depends_on = [google_project_service.required]
}

resource "google_compute_resource_policy" "daily_backup" {
  for_each = local.backup_effective ? (local.multi_environment_effective ? toset(["dev", "staging", "production"]) : toset(["dev"])) : toset([])
  name     = "backup-vault-${each.key}"
  region   = var.region

  snapshot_schedule_policy {
    schedule {
      daily_schedule {
        days_in_cycle = 1
        start_time    = "05:00"
      }
    }
    retention_policy {
      max_retention_days    = 30
      on_source_disk_delete = "KEEP_AUTO_SNAPSHOTS"
    }
  }
}

resource "google_compute_disk_resource_policy_attachment" "redis_vm_backup" {
  count = local.backup_effective && var.enable_standalone_redis ? 1 : 0
  name  = google_compute_resource_policy.daily_backup[local.multi_environment_effective ? "production" : "dev"].name
  disk  = google_compute_instance.redis_vm[0].boot_disk[0].source
  zone  = var.zone
}

resource "google_compute_subnetwork" "env_subnet" {
  for_each      = local.multi_environment_effective ? toset(["dev", "staging", "production"]) : toset(["dev"])
  name          = "subnet-${each.key}"
  region        = var.region
  network       = google_compute_network.main_vpc.id
  ip_cidr_range = each.key == "dev" ? "10.1.1.0/24" : (each.key == "staging" ? "10.2.1.0/24" : "10.3.1.0/24")
}

resource "google_compute_firewall" "env_fw" {
  name    = "env-instance-fw"
  network = google_compute_network.main_vpc.id

  allow {
    protocol = "tcp"
    ports    = ["80", "443", "8080", "6379", "9000"]
  }

  dynamic "allow" {
    for_each = local.enabled_new_services
    content {
      protocol = "tcp"
      ports    = [tostring(allow.value.port)]
    }
  }

  source_ranges = ["0.0.0.0/0"]
  target_tags   = ["env-instance"]
}

resource "google_compute_instance_template" "env_app_template" {
  for_each     = local.multi_environment_effective ? toset(["dev", "staging", "production"]) : toset(["dev"])
  name_prefix  = "app-${each.key}-tmpl-"
  machine_type = local.multi_environment_effective ? "e2-medium" : "e2-standard-8"
  tags         = ["env-instance"]

  disk {
    source_image = "ubuntu-os-cloud/ubuntu-2204-lts"
    auto_delete  = true
    boot         = true
    disk_size_gb = 30
    disk_type    = "pd-ssd"
  }

  network_interface {
    subnetwork = google_compute_subnetwork.env_subnet[each.key].id
    access_config {}
  }

  metadata = {
    ssh-keys       = "gcpuser:${local.ssh_public_key_content}"
    startup-script = templatefile("${path.module}/env_stack_userdata.sh", {
      environment      = each.key
      web_image        = var.web_container_image
      app_image        = var.app_container_image
      enabled_services = [for key, svc in local.new_services : svc if svc.enabled && !var.enable_standalone_new_services]

      gpu_enabled = local.gpu_effective && !var.enable_standalone_gpu_worker
      gpu_image   = var.app_container_image
      gpu_port    = var.gpu_container_port

      runtime_enabled                = var.enable_runtime_server && !var.enable_standalone_runtime_server
      runtime_mysql_root_password    = local.runtime_mysql_root_password_effective
      runtime_mysql_user_password    = local.runtime_mysql_user_password_effective
      runtime_mariadb_root_password  = local.runtime_mariadb_root_password_effective
      runtime_mariadb_user_password  = local.runtime_mariadb_user_password_effective
      runtime_postgres_password      = local.runtime_postgres_password_effective
      runtime_mongodb_password       = local.runtime_mongodb_password_effective
      runtime_jupyter_token          = local.runtime_jupyter_token_effective

      portainer_enabled = true
    })
  }

  lifecycle {
    create_before_destroy = true
  }
}

resource "google_compute_region_instance_group_manager" "env_app_mig" {
  for_each           = local.multi_environment_effective ? toset(["dev", "staging", "production"]) : toset(["dev"])
  name               = "app-${each.key}-mig"
  region             = var.region
  base_instance_name = "app-${each.key}"
  target_size        = 1

  version {
    instance_template = google_compute_instance_template.env_app_template[each.key].id
  }

  named_port {
    name = "http"
    port = 8080
  }
}

resource "google_storage_bucket" "pipeline_artifacts" {
  count                       = local.cicd_effective ? 1 : 0
  name                        = "pipeline-artifacts-${random_string.storage_suffix.result}"
  depends_on                  = [google_project_service.required]
  location                    = var.region
  storage_class               = "STANDARD"
  uniform_bucket_level_access = true
}

resource "google_artifact_registry_repository" "app_build" {
  count      = local.cicd_effective ? 1 : 0
  location   = var.region
  depends_on = [google_project_service.required]
  repository_id = "app-build"
  format        = "DOCKER"
}

resource "google_cloudbuild_trigger" "app_build_task" {
  count       = local.cicd_effective && var.github_pat_token != "" ? 1 : 0
  name        = "app-build-trigger"
  location    = var.region

  github {
    owner = split("/", var.github_repo)[0]
    name  = split("/", var.github_repo)[1]
    push {
      branch = "^${var.github_branch}$"
    }
  }

  build {
    step {
      name = "gcr.io/cloud-builders/docker"
      args = ["build", "-t", "${var.region}-docker.pkg.dev/${var.project_id}/app-build/app:$COMMIT_SHA", "."]
    }
    images = ["${var.region}-docker.pkg.dev/${var.project_id}/app-build/app:$COMMIT_SHA"]
  }
}

resource "google_compute_firewall" "runtime_fw" {
  count   = var.enable_runtime_server ? 1 : 0
  name    = "runtime-server-fw"
  network = google_compute_network.main_vpc.id

  allow {
    protocol = "tcp"
    ports    = ["8888", "3306", "5432", "27017"]
  }

  source_ranges = [var.runtime_allowed_admin_cidr]
  target_tags   = ["runtime-server"]
}

resource "google_filestore_instance" "runtime_data_share" {
  count      = var.enable_runtime_server && var.enable_standalone_runtime_server ? 1 : 0
  name       = "runtime-data-share"
  depends_on = [google_project_service.required]
  location = var.zone
  tier     = "BASIC_HDD"

  file_shares {
    capacity_gb = 1024
    name        = "runtimedata"
  }

  networks {
    network = google_compute_network.main_vpc.name
    modes   = ["MODE_IPV4"]
  }
}

resource "google_compute_instance_template" "runtime_template" {
  count        = var.enable_runtime_server && var.enable_standalone_runtime_server ? 1 : 0
  name_prefix  = "runtime-server-tmpl-"
  machine_type = var.runtime_instance_type
  tags         = ["runtime-server"]

  disk {
    source_image = "ubuntu-os-cloud/ubuntu-2204-lts"
    auto_delete  = true
    boot         = true
    disk_size_gb = var.runtime_root_volume_size
    disk_type    = "pd-ssd"
  }

  network_interface {
    subnetwork = google_compute_subnetwork.main_subnet.id
    access_config {}
  }

  metadata = {
    ssh-keys       = "gcpuser:${local.ssh_public_key_content}"
    startup-script = templatefile("${path.module}/userdata.sh", {
      mysql_root_password   = local.runtime_mysql_root_password_effective
      mysql_user_password   = local.runtime_mysql_user_password_effective
      mariadb_root_password = local.runtime_mariadb_root_password_effective
      mariadb_user_password = local.runtime_mariadb_user_password_effective
      postgres_password     = local.runtime_postgres_password_effective
      mongodb_password      = local.runtime_mongodb_password_effective
      jupyter_token         = local.runtime_jupyter_token_effective
      filestore_ip          = var.enable_standalone_runtime_server ? google_filestore_instance.runtime_data_share[0].networks[0].ip_addresses[0] : ""
      file_share_name       = var.enable_standalone_runtime_server ? google_filestore_instance.runtime_data_share[0].file_shares[0].name : ""
    })
  }

  lifecycle {
    create_before_destroy = true
  }
}

resource "google_compute_region_instance_group_manager" "runtime_mig" {
  count              = var.enable_runtime_server && var.enable_standalone_runtime_server ? 1 : 0
  name               = "runtime-server-mig"
  region             = var.region
  base_instance_name = "runtime-server"
  target_size        = 1

  version {
    instance_template = google_compute_instance_template.runtime_template[0].id
  }
}

locals {
  new_services = {
    blockchain      = { enabled = var.enable_blockchain,      name = "blockchain-service",      image = var.blockchain_container_image,      port = 7051 }
    iot             = { enabled = var.enable_iot,              name = "iot-service",              image = var.iot_container_image,              port = 1883 }
    chatbot         = { enabled = var.enable_chatbot,          name = "chatbot-service",          image = var.chatbot_container_image,          port = 5005 }
    ar              = { enabled = var.enable_ar,                name = "ar-service",                image = var.ar_container_image,                port = 8081 }
    vr              = { enabled = var.enable_vr,                name = "vr-service",                image = var.vr_container_image,                port = 8082 }
    metaverse       = { enabled = var.enable_metaverse,        name = "metaverse-service",        image = var.metaverse_container_image,        port = 8083 }
    ai              = { enabled = var.enable_ai,                name = "ai-service",                image = var.ai_container_image,                port = 8501 }
    rpa             = { enabled = var.enable_rpa,               name = "rpa-service",               image = var.rpa_container_image,               port = 5678 }
    api_management  = { enabled = var.enable_api_management,   name = "api-management-service",   image = var.api_management_container_image,   port = 8000 }
    baas            = { enabled = var.enable_baas,              name = "baas-service",              image = var.baas_container_image,              port = 8090 }
    data_management = { enabled = var.enable_data_management,  name = "data-management-service",  image = var.data_management_container_image,  port = 8443 }
    vaas            = { enabled = var.enable_vaas,              name = "vaas-service",              image = var.vaas_container_image,              port = 8889 }
    faas            = { enabled = var.enable_faas,              name = "faas-service",              image = var.faas_container_image,              port = 8585 }
  }

  enabled_new_services = { for key, svc in local.new_services : key => svc if svc.enabled }
}

resource "google_compute_firewall" "new_services_fw" {
  count   = var.enable_standalone_new_services && length(local.enabled_new_services) > 0 ? 1 : 0
  name    = "new-services-fw"
  network = google_compute_network.main_vpc.id

  dynamic "allow" {
    for_each = local.enabled_new_services
    content {
      protocol = "tcp"
      ports    = [tostring(allow.value.port)]
    }
  }

  source_ranges = ["0.0.0.0/0"]
  target_tags   = ["new-service"]
}

resource "google_compute_instance_template" "new_service_template" {
  for_each     = var.enable_standalone_new_services ? local.enabled_new_services : {}
  name_prefix  = "${each.key}-service-tmpl-"
  machine_type = "e2-medium"
  tags         = ["new-service"]

  disk {
    source_image = "ubuntu-os-cloud/ubuntu-2204-lts"
    auto_delete  = true
    boot         = true
    disk_size_gb = 30
    disk_type    = "pd-ssd"
  }

  network_interface {
    subnetwork = google_compute_subnetwork.main_subnet.id
    access_config {}
  }

  metadata = {
    ssh-keys       = "gcpuser:${local.ssh_public_key_content}"
    startup-script = templatefile("${path.module}/app_userdata.sh", {
      container_name  = each.value.name
      container_image = each.value.image
      host_port        = each.value.port
      container_port   = each.value.port
    })
  }

  lifecycle {
    create_before_destroy = true
  }
}

resource "google_compute_region_instance_group_manager" "new_service_mig" {
  for_each           = var.enable_standalone_new_services ? local.enabled_new_services : {}
  name               = "${each.key}-service-mig"
  region             = var.region
  base_instance_name = each.key
  target_size        = 1

  version {
    instance_template = google_compute_instance_template.new_service_template[each.key].id
  }
}

resource "google_project_iam_custom_role" "developer_custom" {
  count       = var.developers_group_email != "" && local.team_collab_effective ? 1 : 0
  role_id     = "developerAccessPolicy"
  depends_on  = [google_project_service.required]
  title       = "developer-access-policy"
  description = "Custom developer role: read MIG/instance-group state + full storage bucket access, equivalent of the Azure custom role."
  permissions = [
    "compute.instanceGroupManagers.get",
    "compute.instanceGroupManagers.list",
    "storage.buckets.get",
    "storage.buckets.list",
    "storage.objects.create",
    "storage.objects.delete",
    "storage.objects.get",
    "storage.objects.list",
  ]
}

resource "google_project_iam_member" "developer_reader" {
  count   = var.developers_group_email != "" && local.team_collab_effective ? 1 : 0
  project = var.project_id
  role    = "roles/viewer"
  member  = "group:${var.developers_group_email}"
}

resource "google_project_iam_member" "developer_custom_binding" {
  count   = var.developers_group_email != "" && local.team_collab_effective ? 1 : 0
  project = var.project_id
  role    = google_project_iam_custom_role.developer_custom[0].id
  member  = "group:${var.developers_group_email}"
}

resource "google_service_account" "codepipeline_sa" {
  for_each     = local.cicd_effective ? (local.multi_environment_effective ? toset(["dev", "staging", "production"]) : toset(["dev"])) : toset([])
  account_id   = "codepipeline-${each.key}"
  depends_on   = [google_project_service.required]
  display_name = "codepipeline-role-${each.key}"
}

resource "google_storage_bucket_iam_member" "codepipeline_storage_access" {
  for_each = local.cicd_effective ? (local.multi_environment_effective ? toset(["dev", "staging", "production"]) : toset(["dev"])) : toset([])
  bucket   = google_storage_bucket.pipeline_artifacts[0].name
  role     = "roles/storage.objectAdmin"
  member   = "serviceAccount:${google_service_account.codepipeline_sa[each.key].email}"
}

resource "google_service_account" "codebuild_sa" {
  for_each     = local.cicd_effective ? (local.multi_environment_effective ? toset(["dev", "staging", "production"]) : toset(["dev"])) : toset([])
  account_id   = "codebuild-${each.key}"
  depends_on   = [google_project_service.required]
  display_name = "codebuild-role-${each.key}"
}

resource "google_project_iam_member" "codebuild_registry_access" {
  for_each = local.cicd_effective ? (local.multi_environment_effective ? toset(["dev", "staging", "production"]) : toset(["dev"])) : toset([])
  project  = var.project_id
  role     = "roles/artifactregistry.writer"
  member   = "serviceAccount:${google_service_account.codebuild_sa[each.key].email}"
}

output "new_services_enabled" {
  description = "Which of the 13 new services are currently turned on"
  value       = keys(local.enabled_new_services)
}

output "vpc_id" {
  description = "ID of the main production VPC"
  value       = google_compute_network.main_vpc.id
}

output "web_lb_public_ip" {
  description = "Public IP address of the web load balancer"
  value       = google_compute_address.web_lb_ip.address
}

output "web_server_mig_name" {
  description = "MIG name for the standalone web server (null unless enable_standalone_web_tier=true)"
  value       = var.enable_standalone_web_tier ? google_compute_region_instance_group_manager.web_mig[0].name : null
}

output "redis_vm_name" {
  description = "Name of the standalone Redis VM (null unless enable_standalone_redis=true)"
  value       = var.enable_standalone_redis ? google_compute_instance.redis_vm[0].name : null
}

output "gpu_worker_mig_name" {
  description = "MIG name for the standalone GPU worker (null unless enable_gpu_instance and enable_standalone_gpu_worker=true)"
  value       = local.gpu_effective && var.enable_standalone_gpu_worker ? google_compute_region_instance_group_manager.gpu_worker_mig[0].name : null
}

output "autoscaling_app_mig_name" {
  description = "MIG name for the standalone autoscaling pool (null unless enable_autoscaling and enable_standalone_autoscaling_app_tier=true)"
  value       = local.autoscaling_effective && var.enable_standalone_autoscaling_app_tier ? google_compute_region_instance_group_manager.app_mig[0].name : null
}

output "runtime_server_mig_name" {
  description = "MIG name for the standalone runtime server (null unless enable_runtime_server and enable_standalone_runtime_server=true)"
  value       = var.enable_runtime_server && var.enable_standalone_runtime_server ? google_compute_region_instance_group_manager.runtime_mig[0].name : null
}

output "compliance_logs_buckets" {
  description = "Storage bucket names storing per-environment compliance logs (empty map if disabled)"
  value       = { for k, v in google_storage_bucket.compliance_logs : k => v.name }
}

output "dr_backup_buckets" {
  description = "Storage bucket names for the per-environment extended DR zone backups (empty map if not enabled)"
  value       = { for k, v in google_storage_bucket.dr_backup : k => v.name }
}

output "managed_db_connection_names" {
  description = "Connection names for the per-environment managed Cloud SQL PostgreSQL instances (empty map if not enabled)"
  value       = { for k, v in google_sql_database_instance.managed_db : k => v.connection_name }
  sensitive   = true
}

output "secrets_vault_ids" {
  description = "Secret Manager secret IDs, per environment (empty map if not enabled)"
  value       = { for k, v in google_secret_manager_secret.app_secrets : k => v.id }
}

output "backup_vault_names" {
  description = "Names of the per-environment backup snapshot policies (empty map if not enabled)"
  value       = { for k, v in google_compute_resource_policy.daily_backup : k => v.name }
}

output "pipeline_artifacts_bucket" {
  description = "Storage bucket name storing CI/CD pipeline artifacts (null if CI/CD pipeline is disabled)"
  value       = local.cicd_effective ? google_storage_bucket.pipeline_artifacts[0].name : null
}

output "additional_gke_cluster_name" {
  description = "Name of the additional GKE cluster (null if not enabled)"
  value       = local.k8s_effective ? google_container_cluster.additional_gke[0].name : null
}

output "developer_custom_role_id" {
  description = "ID of the custom developer IAM role (null unless developers_group_email is set AND plan_tier=sme_production — Team Collaboration & RBAC is a Tier-2 feature)"
  value       = var.developers_group_email != "" && local.team_collab_effective ? google_project_iam_custom_role.developer_custom[0].id : null
}

output "codepipeline_service_account_emails" {
  description = "Emails of the per-environment CI/CD pipeline service accounts (empty map if CI/CD pipeline is disabled)"
  value       = { for k, v in google_service_account.codepipeline_sa : k => v.email }
}

output "codebuild_service_account_emails" {
  description = "Emails of the per-environment CI/CD build service accounts (empty map if CI/CD pipeline is disabled)"
  value       = { for k, v in google_service_account.codebuild_sa : k => v.email }
}
