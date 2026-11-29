# shared-app

Generic chart for my own apps. Renders a Deployment and Service, plus an
optional ConfigMap, Ingress and PVC. All defaults and options are in
[values.yaml](values.yaml).

## Add a new app

```
apps/<app>/
  kustomization.yaml
  helmrelease.yaml
  secret.sops.yaml      # optional
```

`kustomization.yaml`:

```yaml
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
namespace: apps
resources:
  - secret.sops.yaml
  - helmrelease.yaml
```

`helmrelease.yaml`: the release name becomes every resource's name.

```yaml
apiVersion: helm.toolkit.fluxcd.io/v2
kind: HelmRelease
metadata:
  name: <app>
  namespace: apps
spec:
  interval: 30m
  chart:
    spec:
      chart: ./charts/shared-app
      reconcileStrategy: Revision
      sourceRef:
        kind: GitRepository
        name: flux-system
        namespace: flux-system
  values:
    image:
      repository: registry.nurcahyaari.lab.internal/<app>
      tag: <git-sha>
    port: 8080
    config: {}            # non-secret env vars inline (strings); auto-restarts on change
    configMaps: []        # or: names of ConfigMaps in the app folder (e.g. config.yaml)
    secrets: []           # names of Secrets to load as env
    ingress:
      enabled: true
      host: <app>.nurcahyaari.lab.internal
```

Then add `- <app>` to [apps/kustomization.yaml](../../apps/kustomization.yaml).

Secret:

```sh
kubectl create secret generic <app>-secret -n apps \
  --from-literal=KEY=value --dry-run=client -o yaml > apps/<app>/secret.sops.yaml
sops --encrypt --in-place apps/<app>/secret.sops.yaml
```

## Preview what an app renders

```sh
yq '.spec.values' apps/<app>/release.yaml | helm template <app> charts/shared-app -f -
```

Needs `yq` (`brew install yq`).

## Notes

- With `persistence.enabled`, set `strategy: Recreate` and `replicas: 1`
  (a `local-path` volume is ReadWriteOnce). The PVC is kept when the app is removed.
- Changing `config` restarts pods automatically. Changing a Secret doesn't:
  `kubectl -n apps rollout restart deploy/<app>`.
- Don't change the HelmRelease name after the first deploy. It's part of the
  pod selector, and a Deployment's selector can't be changed.
- `reconcileStrategy: Revision` means a chart change in Git rolls out to every app
  on the next reconcile, without a version bump. Preview with `helm template` first.
