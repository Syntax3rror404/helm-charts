{{/*
Expand the name of the chart.
*/}}
{{- define "snipeit.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Create a default fully qualified app name.
We truncate at 63 chars because some Kubernetes name fields are limited to this (by the DNS naming spec).
If release name contains chart name it will be used as a full name.
*/}}
{{- define "snipeit.fullname" -}}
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
{{- define "snipeit.chart" -}}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Common labels
*/}}
{{- define "snipeit.labels" -}}
helm.sh/chart: {{ include "snipeit.chart" . }}
{{ include "snipeit.selectorLabels" . }}
{{- if .Chart.AppVersion }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
{{- end }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end }}

{{/*
Selector labels
*/}}
{{- define "snipeit.selectorLabels" -}}
app.kubernetes.io/name: {{ include "snipeit.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}

{{/*
Create the name of the service account to use
*/}}
{{- define "snipeit.serviceAccountName" -}}
{{- if .Values.serviceAccount.create }}
{{- default (include "snipeit.fullname" .) .Values.serviceAccount.name }}
{{- else }}
{{- default "default" .Values.serviceAccount.name }}
{{- end }}
{{- end }}

{{/*
Render a probe. Snipe-IT >= 8.8.4 enables Laravel's TrustHosts globally, which
rejects requests whose Host header doesn't match APP_URL with 400 — including
kubelet probes, which send the pod IP. httpGet probes without explicit
httpHeaders therefore get a Host header derived from snipeit.config.url.
*/}}
{{- define "snipeit.probe" -}}
{{- $probe := deepCopy .probe -}}
{{- if and $probe.httpGet (not $probe.httpGet.httpHeaders) -}}
{{- $host := (urlParse .root.Values.snipeit.config.url).host -}}
{{- $_ := set $probe.httpGet "httpHeaders" (list (dict "name" "Host" "value" $host)) -}}
{{- end -}}
{{- toYaml $probe -}}
{{- end }}
