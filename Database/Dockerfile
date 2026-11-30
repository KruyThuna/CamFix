FROM mysql:8.0

LABEL maintainer="CamFix Team"
LABEL description="CamFix MySQL 8.0 Database with bootstrap schema"

COPY docker-init.sql /docker-entrypoint-initdb.d/01-schema.sql
