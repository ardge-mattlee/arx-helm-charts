{{/*
Expand the name of the chart.
*/}}
{{- define "arx-flux.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Create a default fully qualified app name.
We truncate at 63 chars because some Kubernetes name fields are limited to this (by the DNS naming spec).
*/}}
{{- define "arx-flux.fullname" -}}
{{- if .Values.fullnameOverride }}
{{- .Values.fullnameOverride | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- $name := default .Chart.Name .Values.nameOverride }}
{{- if contains $name .Release.Name }}
{{- .Release.Name | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- printf "%s-%s" .Release.Name $name | trunc 63 | trimSuffix "-" }}
{{- end }}
{{- end }}
{{- end }}

{{/*
Create chart name and version as used by the chart label.
*/}}
{{- define "arx-flux.chart" -}}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Common labels
*/}}
{{- define "arx-flux.labels" -}}
helm.sh/chart: {{ include "arx-flux.chart" . }}
{{ include "arx-flux.selectorLabels" . }}
{{- if .Chart.AppVersion }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
{{- end }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
app.kubernetes.io/part-of: arx-flux
{{- end }}

{{/*
Selector labels
*/}}
{{- define "arx-flux.selectorLabels" -}}
app.kubernetes.io/name: {{ include "arx-flux.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}

{{/*
Git server selector labels
*/}}
{{- define "arx-flux.gitServerSelectorLabels" -}}
{{ include "arx-flux.selectorLabels" . }}
app.kubernetes.io/component: git-server
{{- end }}

{{/*
Git server labels
*/}}
{{- define "arx-flux.gitServerLabels" -}}
{{ include "arx-flux.labels" . }}
app.kubernetes.io/component: git-server
{{- end }}

{{/*
Flux bootstrap selector labels
*/}}
{{- define "arx-flux.fluxBootstrapSelectorLabels" -}}
{{ include "arx-flux.selectorLabels" . }}
app.kubernetes.io/component: flux-bootstrap
{{- end }}

{{/*
Flux bootstrap labels
*/}}
{{- define "arx-flux.fluxBootstrapLabels" -}}
{{ include "arx-flux.labels" . }}
app.kubernetes.io/component: flux-bootstrap
{{- end }}

{{/*
Git repository URL
*/}}
{{- define "arx-flux.gitRepositoryUrl" -}}
{{- printf "ssh://git@%s-git-server.%s.svc.cluster.local/flux-manifests.git" (include "arx-flux.fullname" .) .Release.Namespace }}
{{- end }}

{{/*
HTTP Auth Username - auto-generate if empty
*/}}
{{- define "arx-flux.httpAuthUsername" -}}
{{- .Values.gitServer.http.auth.username | default (randAlphaNum 16) }}
{{- end }}

{{/*
HTTP Auth Password - auto-generate if empty
*/}}
{{- define "arx-flux.httpAuthPassword" -}}
{{- .Values.gitServer.http.auth.password | default (randAlphaNum 32) }}
{{- end }}
