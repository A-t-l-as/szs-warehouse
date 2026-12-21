# szs-warehouse
Inventory module (OD3) of the SZS car service management system.


---
### Table of content
- [Deployment](#deploying)
- [Development environment](#running-development-environment)
---

## Deploying

### With Docker Compose
Install [Docker Desktop](https://www.docker.com/products/docker-desktop/) (or, on Linux, [Docker Engine](https://docs.docker.com/engine/install/) with the [Compose plugin](https://docs.docker.com/compose/install/linux/)), then run the following command in the root directory of the project:

```bash
cd build/docker/
docker compose up --build -d
```

## Running development environment

### With Docker Compose
Install [Docker Desktop](https://www.docker.com/products/docker-desktop/) (or, on Linux, [Docker Engine](https://docs.docker.com/engine/install/) with the [Compose plugin](https://docs.docker.com/compose/install/linux/)), then run the following command in the root directory of the project:

```bash
cd build/docker/
docker compose up --build --watch
```
