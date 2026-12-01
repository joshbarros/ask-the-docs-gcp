# ask-the-docs-gcp

**End-to-end deployment of the Ask the Docs RAG stack on GCP Cloud Run, via Terraform.** Two services (Next.js web + FastAPI api), public HTTPS URLs, scale-to-zero — and a clean `terraform destroy`.

> I actually deployed this, verified `/api/chat` returned a grounded, cited answer, then **destroyed it** to prove cost discipline. `terraform destroy` → `services: []`.

## What it creates
- **Cloud Run v2** service `ask-the-docs-api` (container port 8000) — public
- **Cloud Run v2** service `ask-the-docs-web` (container port 3000) — public, `API_URL` → the api URL
- **Artifact Registry** Docker repo `ask-the-docs` (images live here)
- Enables `run`, `artifactregistry`, `cloudresourcemanager`, `iam`, `serviceusage` APIs
- All public (`roles/run.invoker` for `allUsers`); **`deletion_protection = false`** so teardown works

## Why Artifact Registry (and the gotcha)
Cloud Run **cannot pull directly from GHCR** — it rewrites the image to an Artifact Registry cache and fails with "does not have permission to pull". Fix: mirror the public GHCR images into Artifact Registry, then deploy from AR.

```bash
# one-time mirror (no Docker daemon; crane)
crane auth login us-central1-docker.pkg.dev -u oauth2accesstoken \
  -p "$(gcloud auth application-default print-access-token)"
crane copy ghcr.io/joshbarros/ask-the-docs-api:latest \
  us-central1-docker.pkg.dev/<project>/ask-the-docs/api:latest
crane copy ghcr.io/joshbarros/ask-the-docs-web:latest \
  us-central1-docker.pkg.dev/<project>/ask-the-docs/web:latest
```

## Deploy
```bash
gcloud auth application-default login          # ADC for Terraform
terraform init
terraform apply -var "openrouter_api_key=sk-or-..."
terraform output web_url                        # public URL
```

## Verified (before destroy)
```
GET  <web>/            -> 200
GET  <api>/health      -> {"ok":true,"llm":true,...}
POST <web>/api/chat    -> 200 · mode=llm · sources: rag.md, ask-the-docs.md, ...
```

## Tear down (cost discipline)
```bash
terraform destroy -var "openrouter_api_key=sk-or-..."
```
Cost of the test: Cloud Run scale-to-zero + a few requests = **cents**.

## CI
`terraform fmt -check` → `terraform init -backend=false` → `terraform validate`.

MIT.
