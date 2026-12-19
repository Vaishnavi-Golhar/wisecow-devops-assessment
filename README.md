# Wisecow Application – Docker, Kubernetes & CI/CD

## Project Overview

This project demonstrates the containerization and Kubernetes deployment of the Wisecow application.

The application generates random cow wisdom using `fortune` and `cowsay` and serves it through a web interface.

The project includes:
- Docker containerization
- Kubernetes Deployment and Service
- HTTPS communication using TLS
- NGINX reverse proxy
- GitHub Actions CI pipeline
- Docker image publishing to GitHub Container Registry (GHCR)

## Technologies Used

- Docker
- Kubernetes
- Kind (Kubernetes in Docker)
- GitHub Actions
- GitHub Container Registry (GHCR)
- NGINX
- OpenSSL
- Ubuntu Linux
- Bash

## Project Structure

```text
wisecow/
├── .github/
│   └── workflows/
│       └── docker-build.yml
├── k8s/
│   ├── configmap.yaml
│   ├── deployment.yaml
│   ├── nginx.conf
│   └── service.yaml
├── tls/
├── Dockerfile
├── .dockerignore
├── .gitignore
├── wisecow.sh
└── README.md
```

## 1. Dockerization

A Dockerfile was created using Ubuntu 24.04 as the base image.

It installs the required application dependencies:
- fortune-mod
- fortunes-min
- cowsay
- netcat-openbsd

Build the Docker image:

```bash
docker build -t wisecow:1.0 .
```

Run the container:

```bash
docker run -d --name wisecow-test -p 4499:4499 wisecow:1.0
```

Test the application:

```bash
curl http://localhost:4499
```

## 2. Kubernetes Deployment

The application is deployed on a local Kubernetes cluster using Kind.

Create the cluster:

```bash
kind create cluster --name wisecow
```

Load the Docker image into Kind:

```bash
kind load docker-image wisecow:1.0 --name wisecow
```

Create the TLS certificate and Kubernetes Secret:

```bash
mkdir -p tls

openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
-keyout tls/tls.key \
-out tls/tls.crt \
-subj "/CN=wisecow.local/O=Wisecow" \
-addext "subjectAltName=DNS:wisecow.local,DNS:localhost,IP:127.0.0.1"

kubectl create secret tls wisecow-tls \
--cert=tls/tls.crt --key=tls/tls.key
```

Apply the Kubernetes configuration:

```bash
kubectl apply -f k8s/configmap.yaml
kubectl apply -f k8s/deployment.yaml
kubectl apply -f k8s/service.yaml
```

Check deployment status:

```bash
kubectl get pods
kubectl get deployments
kubectl get services
```

## 3. TLS Configuration

NGINX is configured as a reverse proxy to provide HTTPS communication.

- NGINX listens on port 8443 using SSL/TLS.
- TLS certificate and private key are stored in a Kubernetes Secret.
- NGINX forwards requests to the Wisecow application on port 4499.

Access the application using port forwarding:

```bash
kubectl port-forward svc/wisecow 8443:443
```

In another terminal, test HTTPS:

```bash
curl -k https://localhost:8443
```

Note: The `-k` option allows testing with the self-signed certificate without certificate-authority verification.

## 4. GitHub Actions – Continuous Integration

A GitHub Actions workflow is configured at:

`.github/workflows/docker-build.yml`

The workflow:
1. Runs when changes are pushed to the main branch.
2. Checks out the source code.
3. Sets up Docker Buildx.
4. Authenticates with GitHub Container Registry.
5. Builds the Docker image.
6. Pushes the image to GHCR.

Docker image:

```text
ghcr.io/vaishnavi-golhar/wisecow:latest
```

The workflow also publishes an image tagged with the Git commit SHA.

GitHub repository:

https://github.com/Vaishnavi-Golhar/wisecow-devops-assessment

## 5. Continuous Deployment

Automatic deployment to Kubernetes is a challenge goal and is not yet implemented.

The current Kubernetes deployment has been tested locally using Kind.

## 6. Security

- TLS communication is configured through NGINX.
- TLS certificates and private keys are excluded from Git using `.gitignore`.
- Sensitive TLS files are excluded from the Docker build context using `.dockerignore`.
- Kubernetes TLS credentials are stored in a Kubernetes Secret.

## 7. Verification

The following components have been tested:

- Docker image builds successfully.
- Wisecow container responds over HTTP.
- Kubernetes pods run successfully.
- Kubernetes Service exposes the application.
- HTTPS access works through NGINX.
- GitHub Actions successfully builds and pushes the Docker image.

## Author

Vaishnavi Golhar

DevOps Trainee Practical Assessment
