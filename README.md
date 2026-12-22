# kube-eng-charts

Helm charts for the platform of a [kube-eng](https://github.com/MrMatAP/kube-eng) cluster, versioned and released one
by one. Each chart wraps an upstream chart (Cilium, Istio, cert-manager, Grafana, Loki, ...) and adds what a cluster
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
helm upgrade --install edge oci://ghcr.io/mrmatap/kube-eng-charts/kube-eng-edge --version 0.1.0 --namespace edge --values values.yaml
```

## Release

The version of a chart is the `version` in its `Chart.yaml`. To release one, raise it and tag the commit
`<chart>-v<version>`, for example `kube-eng-edge-v0.2.0`. The `release` workflow checks that the tag matches the
`Chart.yaml`, builds the dependencies, packages the chart and pushes it. Every push and pull request lints and renders
every chart (`helm lint`, `helm template`, `kubeconform`).

## Develop

```bash
helm dependency build charts/base/kube-eng-edge
helm lint charts/base/kube-eng-edge
helm template test charts/base/kube-eng-edge | kubeconform -ignore-missing-schemas -summary
```

The upstream chart of each dependency is pinned in its `Chart.yaml`. The history of the charts up to the move is the
history of `src/kube_eng/helm` in `kube-eng`.
