# stigman

STIG Manager API, plus a bundled single-instance MySQL for non-production use.
The chart never templates Secrets: it references existing ones.

## Values

| Key | Default | Description |
| --- | --- | --- |
| `imagePullSecrets` | `[]` | Pull secrets for every pod the chart creates. |
| `httpRoute.enabled` | `false` | Render a Gateway API HTTPRoute to the `<fullname>-api` Service. |
| `httpRoute.parentRefs` | `[]` | Gateways (or listeners) the route attaches to. |
| `httpRoute.hostnames` | `[]` | Hostnames the route matches. |
| `httpRoute.path` | `/` | PathPrefix of the route's single rule. |
| `httpRoute.annotations` | `{}` | Annotations on the HTTPRoute. |
| `api.image.repository` | `nuwcdivnpt/stig-manager` | API image. |
| `api.image.tag` | `1.6.20` | API image tag. |
| `api.port` | `54000` | API container and Service port. |
| `api.db.host` | `""` | Database host. Required when `mysql.enabled=false`. |
| `api.db.existingSecret` | `mysql-secret` | Secret holding the stigman DB password. |
| `api.db.passwordKey` | `stigman-db-password` | Key in that Secret. |
| `api.oidc.provider` | in-cluster Keycloak URL | OIDC provider the API validates tokens against. |
| `api.oidc.clientProvider` | `https://keycloak.example.com/realms/midworld` | OIDC provider the browser uses. |
| `api.oidc.clientId` | `stigman` | OIDC client id. |
| `api.hostAliases` | `[]` | Host aliases for the API pod (JWKS hairpin). |
| `api.extraEnv` | log level 3, no STIG import | Extra env vars for the API container. |
| `api.extraVolumes` | `[]` | Extra volumes for the API pod. |
| `api.extraVolumeMounts` | `[]` | Extra mounts for the API container. |
| `mysql.enabled` | `true` | Run the bundled MySQL. |
| `mysql.existingSecret` | `mysql-secret` | Secret holding the root and stigman passwords. |
| `mysql.storageClassName` | `""` | StorageClass for the data volume; empty uses the default. |
| `mysql.storageSize` | `10Gi` | Data volume size. |

See [values.yaml](values.yaml) for the rest.
