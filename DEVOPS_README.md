# Terraform + Puppet layer (INT333)

| Layer | Tool | What it does |
|---|---|---|
| Infrastructure | Terraform (Docker provider) | Creates network `pastebin_network`, 2 volumes, MongoDB + Redis containers with health checks |
| Configuration | Puppet (`puppet apply`, masterless) | Pulls images, runs backend + frontend, manages `deployment-info.txt`, corrects drift |
| Existing | Docker, GitHub Actions | Builds and publishes the images Puppet deploys |

## Prerequisites (Mac)
- Docker Desktop running (`docker ps` works)
- Terraform (`terraform --version`)

## Run
```bash
# 1. Infrastructure
cd terraform
terraform init
terraform validate
terraform plan
terraform apply          # type: yes
cd ..

# 2. Configuration / deployment
chmod +x scripts/*.sh
./scripts/puppet-apply.sh     # first run builds the Puppet image, then deploys

# 3. Open the app
open http://localhost:3000
```

## Demo for the teacher
```bash
./scripts/puppet-apply.sh          # again -> "no changes" (idempotent)
docker stop pastebin_frontend      # simulate drift
./scripts/puppet-apply.sh          # Puppet restores it
docker ps                          # 4 containers running
cat puppet/state/deployment-info.txt
```

## Clean up
```bash
./scripts/teardown.sh
```

## If something fails
- `terraform init`/`apply` says it cannot connect to Docker: run `docker context inspect`, copy the `Host` value and use
  `terraform apply -var 'docker_host=unix:///Users/<you>/.docker/run/docker.sock'`.
- Port 3000 or 5050 already used: stop the old stack (`docker compose down` in the repo root) first.
