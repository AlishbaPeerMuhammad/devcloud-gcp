# DevCloud GCP — State Bootstrap

This is a small, separate Terraform project. Its only job is to create the
GCS bucket that the **main** DevCloud GCP project (`main_gcp.tf`) will use as
its remote state backend.

You only need to run this **once**. After that, this folder can sit untouched.

## Why this exists (the chicken-and-egg problem)

Terraform's `backend "gcs"` block tells Terraform *where* to store state —
but that GCS bucket has to already exist before Terraform can use it. You
can't have the main project create its own state bucket, because Terraform
needs a backend before it can run at all.

The fix: a tiny, throwaway Terraform config (this one) that creates just the
bucket, using ordinary local state for itself. Once the bucket exists, the
main project points its backend block at it.

## Files in this folder

| File | Purpose |
|---|---|
| `main.tf` | Creates the GCS bucket (versioned, uniform access control) |
| `variables.tf` | Inputs: `project_id`, `region`, `bucket_name` |
| `outputs.tf` | Prints the bucket name/region to copy into the main project |
| `.gitignore` | Keeps this bootstrap's own local state out of git |

## Step 1 — Install prerequisites

You need Terraform and `gcloud` authenticated:

```bash
gcloud auth application-default login
gcloud config set project YOUR_PROJECT_ID
```

## Step 2 — Pick a bucket name

GCS bucket names must be **globally unique across all of GCP**, lowercase,
no spaces. Example:

```
devcloud-gcp-tfstate-alishba-2026
```

## Step 3 — Run the bootstrap

From inside this `bootstrap` folder:

```bash
terraform init
terraform plan -var="project_id=YOUR_PROJECT_ID" -var="bucket_name=devcloud-gcp-tfstate-alishba-2026"
terraform apply -var="project_id=YOUR_PROJECT_ID" -var="bucket_name=devcloud-gcp-tfstate-alishba-2026"
```

Type `yes` when prompted. This creates one GCS bucket — negligible ongoing
cost for a few KB of state file.

## Step 4 — Copy the output

```bash
terraform output bucket_name
terraform output region
```

Copy these values.

## Step 5 — Wire it into the main project

Open your main project's `main_gcp.tf` and fill in the backend block at the
very top of the file:

```hcl
terraform {
  backend "gcs" {
    bucket = "devcloud-gcp-tfstate-alishba-2026"   # <- from Step 4
    prefix = "devcloud/gcp/state"
  }
  ...
```

## Step 6 — Migrate the main project to use it

Go back to your main project folder (not this bootstrap folder):

```bash
cd "path/to/startup &sem GCP"
terraform init -upgrade -migrate-state
```

(`-upgrade` is included since this project also needs the `google-beta`
provider — it doesn't hurt to include it here even if already installed.)

Terraform will ask to confirm copying your existing local state into the new
GCS backend — type `yes`. From now on, `terraform.tfstate` will live in GCS,
not on your local disk.

## Verifying it worked

```bash
gcloud storage ls gs://devcloud-gcp-tfstate-alishba-2026/devcloud/gcp/state/
```

You should see a state file listed there.

## What NOT to do

- Do not run `terraform destroy` in this bootstrap folder while the main
  project still depends on this bucket — that would delete your state.
  `prevent_destroy = true` on the bucket resource blocks accidental deletion.
- Do not commit this bootstrap folder's own `terraform.tfstate` to git (the
  `.gitignore` here already prevents that).
- Do not hardcode `project_id`/`bucket_name` as defaults in `variables.tf` if
  you plan to share this folder — pass them explicitly with `-var` each
  time, or use a `terraform.tfvars` file (also gitignored) with:
  ```hcl
  project_id  = "your-actual-gcp-project-id"
  bucket_name = "devcloud-gcp-tfstate-alishba-2026"
  ```

## Keeping this bootstrap folder as a subfolder of the main repo

If this bootstrap folder lives inside your main project folder (e.g.
`startup &sem GCP/bootstrap/`), do not run a separate `git init` inside it —
that creates a nested repo that confuses the parent repo. Just add it
straight from the parent project folder:

```powershell
cd "path\to\startup &sem GCP"
git add bootstrap/
git commit -m "chore: add bootstrap subfolder for GCP state-bucket creation"
git push
```
