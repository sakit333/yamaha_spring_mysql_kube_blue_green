Here is a **clean, short, professional, and useful `README.md`** that matches your full setup, folder structure, Jenkins pipeline, Docker, and K8s blue-green process.

You can place this directly in your project root.

---

# 🏍️ Yamaha Spring App — CI/CD with Docker, Jenkins & Kubernetes

This project provides a **Spring Boot application with MySQL**, fully automated using:

* **Docker & Docker-Compose** (Dev environment)
* **DockerHub image publishing** (Pre-Production)
* **Kubernetes Blue-Green Deployment** (Production)
* **Jenkins Pipeline (Multistage CI/CD)**
* **Kubeadm Cluster Deployment**

---

## 📁 Project Structure

```
project-root/
│   Dockerfile
│   docker-compose.yml
│   Jenkinsfile
│   pom.xml
│   README.md
│
├── scripts/
│     app.sh               # Blue/Green app deploy & destroy
│     mysql.sh             # MySQL deploy & destroy
│
└── k8s/
      namespace.yaml
      ├── app/
      │     deployment-blue.yml
      │     deployment-green.yml
      │     service.yml
      └── mysql/
            mysql-statefulset.yml
            mysql-service.yml
```

---

## 🚀 Environments & Deployment Flow

### **1️⃣ Development (Docker Compose)**

Used for local testing or lightweight DEV deployment.

* Runs `docker-compose up -d`
* Uses local Docker images
* Database + Spring app run in containers
* Destroy removes containers, volumes, and images

---

### **2️⃣ Pre-Production (DockerHub Build & Push)**

Jenkins will:

* Build the Spring Boot image
* Tag with:

  * `latest`
  * Build version (e.g., `v10`)
* Push to DockerHub
* Cleanup local Docker images

> No K8s deployment happens in pre-prod.

---

### **3️⃣ Production (Kubernetes Blue-Green)**

Deployed on a kubeadm cluster using the Jenkins CI/CD pipeline.

### Production steps:

#### ✔ Deploy MySQL

* Created via StatefulSet
* ClusterIP service for internal access

#### ✔ Blue-Green Application Deployment

* Images pulled from DockerHub
* Deploys new version as **blue** or **green**
* Traffic switch handled via `swap-service.sh`
* Previous version remains available for rollback

#### ✔ Destroy

* Remove MySQL or specific blue/green release

---

## 🔧 Jenkins Pipeline Overview

The pipeline supports the following parameters:

| Parameter   | Description               |
| ----------- | ------------------------- |
| **ENV**     | `dev`, `pre_prod`, `prod` |
| **ACTION**  | `deploy`, `destroy`       |
| **VERSION** | Image tag / blue or green |

---

### ✔ Dev Pipeline Stages

* Check Docker & Docker-Compose
* Deploy or destroy using docker-compose

---

### ✔ Pre-Prod Pipeline Stages

* Build image
* Tag & push to DockerHub
* Cleanup local images

---

### ✔ Prod Pipeline Stages

* Deploy/destroy MySQL
* Blue-Green deploy using `scripts/app.sh`
* Blue-Green destroy using version name

---

## 🐙 Docker Compose (DEV)

```
docker-compose up -d --build
docker-compose down -v
```

---

## ☸ Kubernetes Deployment (PROD)

Apply namespace:

```
kubectl apply -f k8s/namespace.yaml
```

Deploy MySQL:

```
./scripts/mysql.sh deploy
```

Deploy application:

```
./scripts/app.sh deploy sak/yamaha:v10
```

Switch traffic:

```
./k8s/swap-service.sh blue green
```

Destroy release:

```
./scripts/app.sh destroy blue
```

---

## 🔑 Jenkins Prerequisites

* Jenkins must contain:

  * **DockerHub credentials** (`dockerhub-credentials`)
  * **kubeconfig.yml** stored in Jenkins server
* Jenkins must allow:

  * Docker build
  * kubectl execution

---

## 🎯 Summary

This project provides:

* Full CI/CD using Jenkins
* Docker-based local environment
* DockerHub publishing
* Kubernetes Blue-Green deployment
* Easy rollback
* MySQL StatefulSet with persistent storage

This setup ensures **safe, repeatable, and scalable deployments** for your Spring Boot application.

---
