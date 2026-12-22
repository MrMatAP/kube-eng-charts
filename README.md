# kube-eng-charts

Helm charts for the platform of a [kube-eng](https://github.com/MrMatAP/kube-eng) cluster, versioned and released together.
Each chart wraps an upstream chart (Cilium, Istio, cert-manager, Grafana, Loki, ...) and adds what a cluster
needs on top of it. The charts are generic: nothing in a default names a host, a domain or a service of one network.
Everything specific is a value.

## Layout

- `charts/base/`: what every cluster needs, which is `kube-eng-cilium`, `kube-eng-istio`, `kube-eng-pki`,
  `kube-eng-pki-trust` and `kube-eng-edge`.
- `charts/workloads/`: what runs on top, which is `kube-eng-alloy`, `kube-eng-grafana`, `kube-eng-kiali`,
  `kube-eng-loki`, `kube-eng-mimir`, `kube-eng-prometheus` and `kube-eng-tempo`.

## Naming convention

What belongs to a cluster is named `<service>-<hostname>`: the client ids and the groups of the identity provider
(`k8s-covenant`, `grafana-covenant`) and the buckets (`mimir-blocks-covenant`). The charts build such names from the
cluster name they are given, they never fix one.

## Install

The charts are OCI artifacts in `ghcr.io/mrmatap/kube-eng-charts`:

```bash
helm upgrade --install edge oci://ghcr.io/mrmatap/kube-eng-charts/kube-eng-edge --version <version> --namespace edge --values values.yaml
```

## Release

Our version is `MAJOR.MINOR.<run number>`, as in `kube-eng`. `MAJOR` and `MINOR` are the inputs of the versioning step
in `.github/workflows/ci.yml`, and the run number is the third part. Anywhere but on `main` it carries the suffix
`-dev0`.

A chart is published as `<upstream version>-kube-eng.<our version>`, for example `1.20.1-kube-eng.0.1.57`. The upstream
version is the `appVersion` of its `Chart.yaml`, without a leading `v`, which is the version of the upstream
application and not of its Helm chart or its operator (Grafana, not grafana-operator; Prometheus, not the operator
of kube-prometheus-stack; Traefik, not its chart). SemVer compares the upstream version first and our version after it, so a
newer upstream version always sorts higher. It is a pre-release, so pin it exactly: version ranges and `helm search`
skip it unless asked. The `version` in a `Chart.yaml` is a placeholder (`0.0.0`), and `appVersion` is kept up to date by hand
when a dependency changes, because the workflow trusts it.

A push to `main` publishes all charts and creates a release named after our version. Every push and pull request lints
and renders every chart (`helm lint`, `helm template`, `kubeconform`).

## License

The charts of this repository are MIT licensed (`LICENSE`). Every chart embeds the upstream chart it wraps, unmodified,
under that chart's own license. All of them are Apache-2.0. The application that a chart installs can have another
license: Loki, Mimir and Tempo are AGPL-3.0, but the images are not part of the charts, only referenced by them.

`licenses/dependencies.yaml` records the license and the source of every embedded chart, read from the upstream project
and not assumed. CI fails for a dependency that is not in it, so check the license of a new dependency and add it.
`tools/notices.sh` writes `NOTICE.md` and the license texts (`LICENSES/`) into a chart when CI packages it, so every
published chart carries them.

## Labels

Every resource of a chart carries the recommended labels of Kubernetes, from the helper `kube-eng.labels` in
`templates/_helpers.tpl`: `app.kubernetes.io/name` (the application, for example `loki`, the same on every resource of the
chart), `instance` (the release), `version` (the `appVersion`), `part-of` (`kube-eng`), `managed-by` and `helm.sh/chart`.
The legacy labels `app` and `version` stay because Istio and Kiali read them. What a resource is for is in its kind and
name, not in a label. The labels carry versions, so they never go into a selector. The helper file is the same in every
chart and CI checks that, so change it in all of them.

## Develop

```bash
helm dependency build charts/base/kube-eng-edge
helm lint charts/base/kube-eng-edge
helm template test charts/base/kube-eng-edge | kubeconform -ignore-missing-schemas -summary
```

The upstream chart of each dependency is pinned in its `Chart.yaml`. The history of the charts up to the move is the
history of `src/kube_eng/helm` in `kube-eng`.
