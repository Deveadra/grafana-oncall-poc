
# values.yaml.tpl

redis:
  enabled: false  # N/A - we are using AWS Elasticache

externalRedis:
  host: "${redis_endpoint}" # AWS Elasticache endpoint
  port: 6379 # Default
  password: "${redis_password}"

externalMysql:
  host: "${db_endpoint}"  # Use the dynamically fetched RDS endpoint
  port: 3306
  database: "${db_name}"  # The RDS database
  user: "${db_username}"  # The RDS username
  password: "${db_password}"  # The RDS password


mariadb:
  enabled: false  # N/A - we are using AWS RDS

datasource:
    url: "http://${db_endpoint}:3306"  # AWS RDS endpoint (dynamically fetched)
    database: "${db_name}"  # The RDS database
    user: "${db_username}"  # The RDS username
    password: "${db_password}"  # The RDS password (is HashiCorp our secrets manager?)

commonLabels:
  app: grafana-oncall
