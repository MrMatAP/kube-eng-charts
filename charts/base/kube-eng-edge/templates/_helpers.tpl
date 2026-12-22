{{/*
The name of the application the chart installs: the name of the chart without the prefix kube-eng-
*/}}
{{- define "kube-eng.name" -}}
{{ .Chart.Name | trimPrefix "kube-eng-" }}
{{- end }}

{{/*
Labels of every resource of the chart. They follow the recommended labels of Kubernetes, which describe the application
as a whole: the name is the same on every resource, and what a single resource is for is in its kind and its name. The
labels app and version are the legacy ones that Istio and Kiali still read. The labels carry the version of the
application and of the chart, so they never go into a selector. A chart that belongs to a group of the platform, for
example observability, names it in the annotation kube-eng.io/component of its Chart.yaml and gets the label component.

This file is the same in every chart of the repository, CI checks that. Change all of them or none.
*/}}
{{- define "kube-eng.labels" -}}
app.kubernetes.io/name: {{ include "kube-eng.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
app.kubernetes.io/part-of: kube-eng
{{- with index (.Chart.Annotations | default dict) "kube-eng.io/component" }}
app.kubernetes.io/component: {{ . }}
{{- end }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
helm.sh/chart: {{ printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" }}
app: {{ include "kube-eng.name" . }}
version: {{ .Chart.AppVersion | quote }}
{{- end }}
