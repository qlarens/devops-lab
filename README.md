# 🧪 DevOps Lab

[![Vagrant](https://img.shields.io/badge/Vagrant-1868F2?logo=vagrant&logoColor=white&style=for-the-badge)](https://www.vagrantup.com/)
[![Ansible](https://img.shields.io/badge/Ansible-EE0000?logo=ansible&logoColor=white&style=for-the-badge)](https://www.ansible.com/)
[![Jenkins](https://img.shields.io/badge/Jenkins-D24939?logo=jenkins&logoColor=white&style=for-the-badge)](https://www.jenkins.io/)
[![Kubernetes](https://img.shields.io/badge/k3s-326CE5?logo=kubernetes&logoColor=white&style=for-the-badge)](https://k3s.io/)
[![Docker](https://img.shields.io/badge/Docker-2496ED?logo=docker&logoColor=white&style=for-the-badge)](https://www.docker.com/)
[![Python](https://img.shields.io/badge/Python-3776AB?logo=python&logoColor=white&style=for-the-badge)](https://www.python.org/)

[![Lint](https://github.com/qlarens/devops-lab/actions/workflows/lint.yml/badge.svg)](https://github.com/qlarens/devops-lab/actions/workflows/lint.yml)

An end-to-end CI/CD lab built from scratch: two VMs are provisioned with Vagrant and configured with Ansible, Jenkins builds a Flask app into a Docker image, pushes it to GHCR, and deploys it to a k3s cluster with NGINX Ingress and monitoring.

## Architecture

```mermaid
flowchart LR
    dev[git push] --> gh[GitHub]
    gh -- webhook via Smee --> jenkins

    subgraph jn[jenkins-node VM]
        jenkins[Jenkins<br/>JCasC + Job DSL]
    end

    subgraph an[app-node VM]
        k3s[k3s cluster] --> ingress[NGINX Ingress]
        k3s --> mon[Monitoring stack]
        k3s --> app[app Deployment<br/>3 replicas]
    end

    jenkins -- docker build & push --> ghcr[(GHCR)]
    jenkins -- kubectl apply --> k3s
    ghcr -- image pull --> app
```

## Repository layout

| Path | What's inside |
|---|---|
| [`infra/`](infra) | Vagrant VMs, Ansible roles (Jenkins, k3s, RBAC, Helm, Ingress, monitoring, Smee), helper scripts — [details](infra/README.md) |
| [`app/`](app) | Flask service, Dockerfile, Docker Compose, Kubernetes manifests, `Jenkinsfile` — [details](app/README.md) |

## Quick start

```bash
git clone https://github.com/qlarens/devops-lab.git
cd devops-lab/infra
cp ansible/inventory/group_vars/all/secrets.yml.example ansible/inventory/group_vars/all/secrets.yml
# edit secrets.yml: GHCR token, admin passwords, Smee URL
./start.sh
```

`start.sh` boots both VMs and runs the Ansible playbooks. Jenkins is configured as code and creates the `lab-app-pipeline` job, which builds and deploys `app/` on every push.

Run only the app locally:

```bash
cd app
docker compose up --build
```

## What this project demonstrates

- Infrastructure as Code: Vagrant + idempotent Ansible roles
- Jenkins Configuration as Code (JCasC) and Job DSL — no manual UI setup
- Container build and publishing to GitHub Container Registry
- Kubernetes deployment with RBAC-scoped service account, Ingress and health checks
- Monitoring stack installed via Helm
- Secrets kept out of git, linting in GitHub Actions (yamllint, ansible-lint, hadolint)

## License

[MIT](LICENSE)
