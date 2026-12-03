# charts

Helm charts, published as OCI artifacts to `oci://ghcr.io/camusicjunkie/charts/<chart>`.

| Chart | Description |
| --- | --- |
| [stigman](charts/stigman) | STIG Manager API and an optional, non-production MySQL |

```sh
helm install stigman oci://ghcr.io/camusicjunkie/charts/stigman --version 0.6.0 -n stigman
```

## Releasing

CI lints and renders every chart on pull requests and pushes to `main`, once
with the defaults and once per `charts/<chart>/ci/*-values.yaml`.

To publish, bump `version` in the chart's `Chart.yaml`, merge, and push a tag
named `<chart>-v<version>`:

```sh
git tag stigman-v0.6.0
git push origin stigman-v0.6.0
```

The publish job fails if the tag does not match `Chart.yaml`.
