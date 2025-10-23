#!/bin/bash
# scripts/init-repositories.sh

set -e

echo "🚀 Initializing EduPath platform repository..."

# Проверяем необходимые инструменты
command -v git >/dev/null 2>&1 || { echo "Git is required but not installed. Aborting."; exit 1; }
command -v java >/dev/null 2>&1 || { echo "Java is recommended but not installed. Continuing..."; }

# Создаем структуру директорий для Java сервисов
create_java_service() {
    local service_name=$1
    local package_name=$2
    
    echo "Creating Java service: $service_name"
    
    mkdir -p "services/$service_name/src/main/java/com/edupath/$package_name"
    mkdir -p "services/$service_name/src/test/java/com/edupath/$package_name"
    mkdir -p "services/$service_name/src/main/resources"
    mkdir -p "services/$service_name/src/main/docker"
    mkdir -p "services/$service_name/charts/templates"
    
    # Базовый Dockerfile для Java сервиса
    cat > "services/$service_name/Dockerfile" << EOF
FROM eclipse-temurin:17-jre-jammy as runtime
WORKDIR /app
COPY target/*.jar app.jar
USER 1000
EXPOSE 8080
ENTRYPOINT ["java", "-jar", "app.jar"]
EOF

    # Базовый pom.xml
    cat > "services/$service_name/pom.xml" << EOF
<?xml version="1.0" encoding="UTF-8"?>
<project xmlns="http://maven.apache.org/POM/4.0.0"
         xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
         xsi:schemaLocation="http://maven.apache.org/POM/4.0.0 
         http://maven.apache.org/xsd/maven-4.0.0.xsd">
    <modelVersion>4.0.0</modelVersion>
    
    <parent>
        <groupId>com.edupath</groupId>
        <artifactId>edupath-parent</artifactId>
        <version>1.0.0-SNAPSHOT</version>
        <relativePath>../../pom.xml</relativePath>
    </parent>
    
    <artifactId>$service_name</artifactId>
    <name>EduPath :: $service_name</name>
    
    <dependencies>
        <dependency>
            <groupId>com.edupath</groupId>
            <artifactId>java-commons</artifactId>
            <version>\${project.version}</version>
        </dependency>
    </dependencies>
</project>
EOF
}

# Создаем структуру для Python сервисов
create_python_service() {
    local service_name=$1
    
    echo "Creating Python service: $service_name"
    
    mkdir -p "services/$service_name/app"
    mkdir -p "services/$service_name/tests"
    mkdir -p "services/$service_name/charts/templates"
    
    # Базовый Dockerfile для Python сервиса
    cat > "services/$service_name/Dockerfile" << EOF
FROM python:3.11-slim as runtime
WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt
COPY app/ ./app
USER 1000
EXPOSE 8000
CMD ["uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "8000"]
EOF

    # Базовый requirements.txt
    cat > "services/$service_name/requirements.txt" << EOF
fastapi==0.104.1
uvicorn[standard]==0.24.0
pydantic==2.5.0
python-multipart==0.0.6
EOF

    # Базовый pyproject.toml
    cat > "services/$service_name/pyproject.toml" << EOF
[project]
name = "$service_name"
version = "0.1.0"
description = "EduPath $service_name"

[build-system]
requires = ["setuptools", "wheel"]
EOF
}

# Создаем основную структуру
echo "📁 Creating directory structure..."

# Services
create_java_service "user-profile-service" "users"
create_java_service "learning-path-service" "learning" 
create_java_service "content-management-service" "content"
create_java_service "ai-tutor-gateway-service" "ai"
create_java_service "code-practice-service" "code"
create_python_service "nlp-tutor-service"
create_python_service "ml-recommendation-service"

# Frontend apps
mkdir -p frontend/flutter-app/lib/{models,services,views,widgets}
mkdir -p frontend/flutter-app/{android,ios,test}
mkdir -p frontend/react-admin/src/{components,pages,services,utils}

# Shared libraries
mkdir -p libs/java-commons/src/main/java/com/edupath/common
mkdir -p libs/python-commons/src
mkdir -p libs/proto

# Infrastructure
mkdir -p infrastructure/terraform/{modules,environments/{dev,staging,prod}}
mkdir -p infrastructure/kubernetes/{base,overlays/{dev,staging,prod}}
mkdir -p infrastructure/scripts/{setup,monitoring,backup}

# Documentation
mkdir -p docs/{architecture,api,development,deployment}

# Configuration
mkdir -p config/{prometheus,grafana,nginx,certificates}

echo "📄 Creating configuration files..."

# Root pom.xml для Maven multi-module
cat > pom.xml << EOF
<?xml version="1.0" encoding="UTF-8"?>
<project xmlns="http://maven.apache.org/POM/4.0.0"
         xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
         xsi:schemaLocation="http://maven.apache.org/POM/4.0.0 
         http://maven.apache.org/xsd/maven-4.0.0.xsd">
    <modelVersion>4.0.0</modelVersion>
    
    <groupId>com.edupath</groupId>
    <artifactId>edupath-platform</artifactId>
    <version>1.0.0-SNAPSHOT</version>
    <packaging>pom</packaging>
    <name>EduPath Platform</name>
    
    <properties>
        <maven.compiler.source>17</maven.compiler.source>
        <maven.compiler.target>17</maven.compiler.target>
        <project.build.sourceEncoding>UTF-8</project.build.sourceEncoding>
        <spring-boot.version>3.1.0</spring-boot.version>
    </properties>
    
    <modules>
        <module>libs/java-commons</module>
        <module>services/user-profile-service</module>
        <module>services/learning-path-service</module>
        <module>services/content-management-service</module>
        <module>services/ai-tutor-gateway-service</module>
        <module>services/code-practice-service</module>
    </modules>
    
    <dependencyManagement>
        <dependencies>
            <dependency>
                <groupId>org.springframework.boot</groupId>
                <artifactId>spring-boot-dependencies</artifactId>
                <version>\${spring-boot.version}</version>
                <type>pom</type>
                <scope>import</scope>
            </dependency>
        </dependencies>
    </dependencyManagement>
</project>
EOF

# Улучшенный .gitignore
cat > .gitignore << 'EOF'
# Java
**/target/
**/.classpath
**/.project
**/.settings/
**/*.jar
**/*.war

# Python
**/__pycache__/
**/*.pyc
**/*.pyo
**/*.pyd
**/.Python
**/pip-log.txt
**/pip-delete-this-directory.txt
**/htmlcov/
**/.coverage
**/.cache
**/nosetests.xml
**/coverage.xml
**/*.cover
**/.hypothesis/

# Node.js
**/node_modules/
**/npm-debug.log*
**/yarn-debug.log*
**/yarn-error.log*
**/lerna-debug.log*
**/.pnpm-debug.log*

# IDEs
.vscode/
.idea/
*.swp
*.swo

# OS
.DS_Store
.DS_Store?
._*
.Spotlight-V100
.Trashes
ehthumbs.db
Thumbs.db

# Logs
*.log
logs/

# Environment files
.env
.env.local
.env.development.local
.env.test.local
.env.production.local

# Kubernetes
!**/charts/**/values.yaml
!**/charts/**/templates/**/*.yaml
**/charts/**/charts/

# Terraform
**/.terraform/
**/*.tfstate
**/*.tfstate.*
**/.terraform.lock.hcl

# Build outputs
dist/
build/
out/

# Flutter
.flutter-plugins
.flutter-plugins-dependencies
.packages
.pub-cache/
.pub/
build/
EOF

# README.md
cat > README.md << 'EOF'
# EduPath Platform

Персональная Адаптивная Образовательная Экосистема

## Архитектура

Платформа построена на микросервисной архитектуре с использованием:
- **Backend**: Java 17+, Spring Boot 3+
- **AI/ML**: Python, FastAPI
- **Frontend**: Flutter, React
- **Infrastructure**: Kubernetes, Terraform, Docker

## Структура проекта

```
edupath-platform/
├── services/          # Микросервисы backend
├── frontend/          # Клиентские приложения  
├── libs/             # Общие библиотеки
├── infrastructure/   # Infrastructure as Code
└── docs/            # Документация
```

## Быстрый старт

```bash
# Клонирование и настройка
git clone <repository-url>
cd edupath-platform
./scripts/setup-dev.sh

# Запуск в режиме разработки
./scripts/dev.sh start
```

## Документация

- [Архитектура](docs/architecture/README.md)
- [Разработка](docs/development/README.md) 
- [API](docs/api/README.md)
EOF

# Создаем базовые документационные файлы
cat > docs/development/README.md << 'EOF'
# Руководство по разработке

## Требования

- Java 17+
- Python 3.11+
- Docker & Docker Compose
- Maven 3.9+
- Git

## Настройка окружения

1. Клонируйте репозиторий
2. Запустите скрипт настройки: `./scripts/setup-dev.sh`
3. Запустите сервисы: `./scripts/dev.sh start`

## Структура разработки

- `services/` - Микросервисы backend
- `frontend/` - Клиентские приложения
- `libs/` - Общие библиотеки
- `infrastructure/` - Конфигурации инфраструктуры
EOF

echo "✅ Repository structure created successfully!"
echo ""
echo "📝 Next steps:"
echo "1. Review the created structure"
echo "2. Run: git add ."
echo "3. Run: git commit -m 'Initial project structure'"
echo "4. Create remote repository and push"

