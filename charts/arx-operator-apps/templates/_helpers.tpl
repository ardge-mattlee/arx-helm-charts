{{/*
Expand the name of the chart.
*/}}
{{- define "arx-operator-apps.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Create a default fully qualified app name.
We truncate at 63 chars because some Kubernetes name fields are limited to this (by the DNS naming spec).
*/}}
{{- define "arx-operator-apps.fullname" -}}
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
{{- define "arx-operator-apps.chart" -}}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Common labels
*/}}
{{- define "arx-operator-apps.labels" -}}
helm.sh/chart: {{ include "arx-operator-apps.chart" . }}
{{ include "arx-operator-apps.selectorLabels" . }}
{{- if .Chart.AppVersion }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
{{- end }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
app.kubernetes.io/part-of: arx-operator-apps
{{- end }}

{{/*
Selector labels
*/}}
{{- define "arx-operator-apps.selectorLabels" -}}
app.kubernetes.io/name: {{ include "arx-operator-apps.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}

{{/*
Controller manager selector labels
*/}}
{{- define "arx-operator-apps.controllerSelectorLabels" -}}
{{ include "arx-operator-apps.selectorLabels" . }}
control-plane: controller-manager
{{- end }}

{{/*
Controller manager labels
*/}}
{{- define "arx-operator-apps.controllerLabels" -}}
{{ include "arx-operator-apps.labels" . }}
control-plane: controller-manager
{{- end }}

{{/*
Service account name
*/}}
{{- define "arx-operator-apps.serviceAccountName" -}}
{{- printf "%s-controller-manager" (include "arx-operator-apps.fullname" .) }}
{{- end }}

{{/*
Namespace name
*/}}
{{- define "arx-operator-apps.namespace" -}}
{{- .Release.Namespace }}
{{- end }}
