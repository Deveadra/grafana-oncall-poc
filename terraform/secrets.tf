
# Store generated secrets in AWS Secrets Manager
resource "aws_secretsmanager_secret" "grafana_oncall_secrets" {
  name = "grafana-oncall-secrets"
  description = "Secrets for Grafana OnCall"
  tags = {
    Environment = "test"
  }
}

resource "aws_secretsmanager_secret_version" "grafana_oncall_secrets_version" {
  secret_id     = aws_secretsmanager_secret.grafana_oncall_secrets.id
  secret_string = jsonencode({
    DB_PASSWORD        = random_password.grafana_db_password.result,
    MARIADB_PASSWORD   = random_password.grafana_mariadb_password.result,
    MIRAGE_SECRET_KEY  = random_password.grafana_mirage_secret_key.result,
    RABBITMQ_PASSWORD  = random_password.grafana_rabbitmq_password.result,
    REDIS_PASSWORD     = random_password.grafana_redis_password.result,
    SECRET_KEY         = random_password.grafana_secret_key.result,
    SMTP_PASSWORD      = random_password.grafana_smtp_password.result
  })

  depends_on = [
    random_password.grafana_secret_key,
    random_password.grafana_mirage_secret_key,
    random_password.grafana_rabbitmq_password,
    random_password.grafana_mariadb_password,
    random_password.grafana_db_password,
    random_password.grafana_redis_password,
    random_password.grafana_smtp_password
  ]
}


resource "random_password" "grafana_secret_key" {
  length           = 32
  special          = true
  override_special = "!@#%&*()_-+=<>?"
}

resource "random_password" "grafana_mirage_secret_key" {
  length           = 32
  special          = true
  override_special = "!@#%&*()_-+=<>?"
}

resource "random_password" "grafana_rabbitmq_password" {
  length           = 32
  special          = true
  override_special = "!@#%&*()_-+=<>?"
}

resource "random_password" "grafana_mariadb_root_password" {
  length           = 32
  special          = true
  override_special = "!#$%^&*()-_=+[]{}:;,.?<>"
}

resource "random_password" "grafana_mariadb_password" {
  length           = 32
  special          = true
  override_special = "!#$%^&*()-_=+[]{}:;,.?<>"
}

resource "random_password" "grafana_db_password" {
  length           = 32
  special          = true
  override_special = "!#$%^&*()-_=+[]{}:;,.?<>"
}

resource "random_password" "grafana_redis_password" {
  length           = 32
  special          = true
  override_special = "!@#%&*()_-+=<>?"
}

resource "random_password" "grafana_smtp_password" {
  length           = 32
  special          = true
  override_special = "!@#%&*()_-+=<>?"
}
