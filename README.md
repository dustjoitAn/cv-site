# cv-site

Personal CV hosted on AWS at very low cost:

`Route 53 → CloudFront → private S3 → cv.pdf`

## Repository layout

```text
assets/                         # Content you upload (put cv.pdf here)
infrastructure/
  modules/                      # Shared Terraform modules (add later as needed)
  live/
    website/                    # Live stack: the public CV website
```

Add new live stacks under `infrastructure/live/` (for example `blog/`, `redirects/`).
Put reusable building blocks under `infrastructure/modules/`.

## What you need before starting

1. AWS credentials configured on your machine (`aws configure` or env vars).
2. Your domain already in Route 53 (hosted zone for your root domain must exist).
3. Your CV PDF ready as `assets/cv.pdf`.

## Deploy (do this)

### 1. Put your CV in the repo

Copy your PDF here:

```text
assets/cv.pdf
```

### 2. Create your local Terraform settings

From the repo root:

```powershell
Copy-Item infrastructure\live\website\terraform.tfvars.example infrastructure\live\website\terraform.tfvars
```

Open `infrastructure/live/website/terraform.tfvars` and change values only if needed
(`aws_region`, `bucket_name`). Keep `domain_name` as your real domain.

### 3. Check existing DNS at the root domain

In Route 53, open the hosted zone for your domain.

- If there is already an **A** or **AAAA** record for the root domain,
  Terraform will fail unless you remove/change that record first.
- Leave other records (MX, TXT, etc.) alone.

### 4. Create the AWS resources

```powershell
cd infrastructure\live\website
terraform init
terraform plan
terraform apply
```

| Command | What it does |
|---------|----------------|
| `terraform init` | Downloads the AWS provider (one-time / when providers change) |
| `terraform plan` | Shows what will be created (safe, no changes) |
| `terraform apply` | Creates the real AWS resources (type `yes` when prompted) |

First apply can take **5–15 minutes** (ACM validation + CloudFront).

### 5. Open your CV

After apply succeeds, open the URL from Terraform output `website_url`
(for example `https://your-domain.com`).

Your PDF should open in the browser.

## Update your CV later

1. Replace `assets/cv.pdf` with the new file.
2. Run:

```powershell
cd infrastructure\live\website
terraform apply
```

Terraform uploads the new PDF because `filemd5()` detects the change.
CloudFront may serve the old cached file briefly; wait or create an invalidation if needed.

## Cost note

This stack uses only S3 + CloudFront + Route 53 records + ACM (free cert).
No servers, no load balancers, no Lambda. For personal traffic, cost is usually pennies.
