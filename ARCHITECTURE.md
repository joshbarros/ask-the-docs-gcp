# Architecture

```mermaid
flowchart LR
    U[Internet] -->|HTTPS| W[Cloud Run: ask-the-docs-web<br/>:3000]
    W -->|API_URL| A[Cloud Run: ask-the-docs-api<br/>:8000]
    A -->|chat + embeddings| OR[(OpenRouter)]
    subgraph AR[Artifact Registry]
        I1[api image]
        I2[web image]
    end
    I1 -.pull.-> A
    I2 -.pull.-> W
    GHCR[(GHCR public)] -->|crane copy| AR
```

## Resources
| resource | purpose |
|---|---|
| `google_cloud_run_v2_service.api` | FastAPI RAG api, public, port 8000 |
| `google_cloud_run_v2_service.web` | Next.js web, public, port 3000, `API_URL`→api |
| `google_cloud_run_v2_service_iam_member.*` | `run.invoker` for `allUsers` (public) |
| `google_artifact_registry_repository.repo` | Docker images (mirrored from GHCR) |
| `google_project_service.apis` | enable run/artifactregistry/crm/iam/serviceusage |

## Key decisions
- **Mirror GHCR → Artifact Registry**: Cloud Run doesn't pull GHCR directly; `crane copy` needs no Docker daemon.
- **Two services, not one**: web calls api over its public URL via `API_URL` (Cloud Run to Cloud Run).
- **`deletion_protection = false`**: so `terraform destroy` (and image-changing replacements) actually work.
- **Public invoker**: demo/portfolio; for prod, put IAP/auth in front.
- **Scale-to-zero**: cost ≈ 0 when idle; ideal for a proof-of-deploy.
