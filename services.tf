resource "google_cloud_run_v2_service" "api" {
  name                = "ask-the-docs-api"
  location            = var.region
  ingress             = "INGRESS_TRAFFIC_ALL"
  deletion_protection = false

  template {
    containers {
      image = var.image_api
      ports {
        container_port = 8000
      }
      env {
        name  = "OPENROUTER_API_KEY"
        value = var.openrouter_api_key
      }
      env {
        name  = "OPENROUTER_MODEL"
        value = var.openrouter_model
      }
      env {
        name  = "CHUNKING"
        value = "fixed"
      }
      env {
        name  = "CHUNK_SIZE"
        value = "600"
      }
      env {
        name  = "RERANK_ENABLED"
        value = "0"
      }
      resources {
        limits = {
          cpu    = "1"
          memory = "512Mi"
        }
      }
    }
  }

  depends_on = [google_project_service.apis]
}

resource "google_cloud_run_v2_service_iam_member" "api_public" {
  location = var.region
  name     = google_cloud_run_v2_service.api.name
  role     = "roles/run.invoker"
  member   = "allUsers"
}

resource "google_cloud_run_v2_service" "web" {
  name                = "ask-the-docs-web"
  location            = var.region
  ingress             = "INGRESS_TRAFFIC_ALL"
  deletion_protection = false

  template {
    containers {
      image = var.image_web
      ports {
        container_port = 3000
      }
      env {
        name  = "API_URL"
        value = google_cloud_run_v2_service.api.uri
      }
      env {
        name  = "NODE_ENV"
        value = "production"
      }
      resources {
        limits = {
          cpu    = "1"
          memory = "512Mi"
        }
      }
    }
  }

  depends_on = [google_cloud_run_v2_service_iam_member.api_public]
}

resource "google_cloud_run_v2_service_iam_member" "web_public" {
  location = var.region
  name     = google_cloud_run_v2_service.web.name
  role     = "roles/run.invoker"
  member   = "allUsers"
}
