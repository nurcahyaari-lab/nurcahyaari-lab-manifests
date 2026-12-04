{{/* Resource name: nameOverride, or the release (HelmRelease) name. */}}
{{- define "apps.name" -}}
{{- default .Release.Name .Values.nameOverride | trunc 63 | trimSuffix "-" -}}
{{- end -}}

{{/* Labels used to select pods. Never change these after first deploy. */}}
{{- define "apps.selectorLabels" -}}
app.kubernetes.io/name: {{ include "apps.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end -}}

{{- define "apps.labels" -}}
{{ include "apps.selectorLabels" . }}
app.kubernetes.io/version: {{ .Values.image.revision | trunc 63 | trimSuffix "-" | quote }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- /* Flux appends "+<git-rev>" to the version; "+" is not allowed in label values */}}
helm.sh/chart: {{ printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" }}
{{- end -}}
