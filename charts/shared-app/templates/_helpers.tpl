{{/* Resource name: nameOverride, or the release (HelmRelease) name. */}}
{{- define "shared-app.name" -}}
{{- default .Release.Name .Values.nameOverride | trunc 63 | trimSuffix "-" -}}
{{- end -}}

{{/* Labels used to select pods. Never change these after first deploy. */}}
{{- define "shared-app.selectorLabels" -}}
app.kubernetes.io/name: {{ include "shared-app.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end -}}

{{- define "shared-app.labels" -}}
{{ include "shared-app.selectorLabels" . }}
app.kubernetes.io/version: {{ .Values.image.tag | quote }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
helm.sh/chart: {{ .Chart.Name }}-{{ .Chart.Version }}
{{- end -}}
