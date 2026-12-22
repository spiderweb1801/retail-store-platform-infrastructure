# Catalog service on Kubernetes (EKS)

A catalog application backed by MySQL, with database credentials from AWS Secrets Manager.

## Architecture

Solid arrows are runtime traffic. Dotted arrows are configuration references.

```mermaid
flowchart TB
  client([In-cluster client])
  subgraph cluster["EKS cluster, default namespace"]
    svc["Service<br/>catalog-service :8080"]
    app["Deployment<br/>catalog"]
    hsvc["Headless Service<br/>catalog-mysql"]
    db["StatefulSet<br/>catalog-mysql"]
    cm["ConfigMap<br/>catalog"]
    sa["ServiceAccount<br/>catalog-mysql-sa"]
    spc["SecretProviderClass<br/>catalog-db-secrets"]
  end
  subgraph aws["AWS"]
    sm[("Secrets Manager<br/>catalog-db-secret")]
    iam["IAM role<br/>(not in these manifests)"]
  end

  client -->|HTTP 8080| svc --> app
  app -->|MySQL 3306| db
  hsvc -.->|DNS name for pod| db
  cm -.->|envFrom| app
  sa -.->|identity| app
  sa -.->|identity| db
  spc -.->|CSI volume| app
  spc -.->|CSI volume| db
  spc -.->|reads| sm
  iam -.->|Pod Identity| sa
```

## Field-level links

These values must match. If you change one, change the other.

| From | Field | Must match | In |
|---|---|---|---|
| `svc.yaml` | `spec.selector` (4 labels) | pod template labels | `deploy.yaml` |
| `svc.yaml` | `targetPort: 8080` | `containerPort: 8080` | `deploy.yaml` |
| `headless_svc.yaml` | `spec.selector` (4 labels) | pod template labels | `statefull_set.yaml` |
| `headless_svc.yaml` | `targetPort: mysql` | port `name: mysql` | `statefull_set.yaml` |
| `statefull_set.yaml` | `serviceName: catalog-mysql` | `metadata.name` | `headless_svc.yaml` |
| `cng_map.yaml` | endpoint `catalog-mysql-0.catalog-mysql.default...` | StatefulSet and Service names, namespace | `statefull_set.yaml`, `headless_svc.yaml` |
| `cng_map.yaml` | `DB_NAME: catalogdb` | `MYSQL_DATABASE: catalogdb` | `statefull_set.yaml` |
| `deploy.yaml` | `configMapRef.name: catalog` | `metadata.name` | `cng_map.yaml` |
| `deploy.yaml`, `statefull_set.yaml` | `serviceAccount: catalog-mysql-sa` | `metadata.name` | `sa.yaml` |
| `deploy.yaml`, `statefull_set.yaml` | `secretProviderClass: catalog-db-secrets` | `metadata.name` | `svc_provider_class.yaml` |
| `deploy.yaml`, `statefull_set.yaml` | files `MYSQL_USER`, `MYSQL_PASSWORD` | `objectAlias` values | `svc_provider_class.yaml` |

## How credentials reach the containers

```mermaid
sequenceDiagram
  participant K as Kubelet
  participant C as CSI driver + AWS provider
  participant S as Secrets Manager
  participant P as Container
  K->>C: Mount volume for pod
  C->>S: Read catalog-db-secret (Pod Identity)
  S-->>C: username, password
  C-->>P: Files MYSQL_USER, MYSQL_PASSWORD
  P->>P: Export as env vars, start process
```

## Prerequisites

- Secrets Store CSI driver and the AWS provider
- EKS Pod Identity Agent
- A secret named `catalog-db-secret` with `username` and `password` keys
- A Pod Identity association between `catalog-mysql-sa` and an IAM role allowed `secretsmanager:GetSecretValue` and `secretsmanager:DescribeSecret` on that secret

## Deploy

```bash
kubectl apply -f sa.yaml -f svc_provider_class.yaml -f cng_map.yaml
kubectl apply -f headless_svc.yaml -f statefull_set.yaml
kubectl rollout status statefulset/catalog-mysql
kubectl apply -f deploy.yaml -f svc.yaml
kubectl rollout status deployment/catalog
```

## Verify

```bash
kubectl get pods,svc,endpoints
kubectl logs deployment/catalog
kubectl port-forward svc/catalog-service 8080:8080
# in another terminal
curl http://localhost:8080/health
```

## Known limitations

- MySQL data is in an `emptyDir` and is lost if the pod is deleted or rescheduled. Use `volumeClaimTemplates` for persistence.
- `MYSQL_ROOT_PASSWORD` is hardcoded in `statefull_set.yaml`.
- The app and database share one ServiceAccount.
- `serviceAccount` is deprecated; use `serviceAccountName`.