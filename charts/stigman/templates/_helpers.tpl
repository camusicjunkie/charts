{{/*
Expand the name of the chart.
*/}}
{{- define "stigman.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Create a default fully qualified app name.
We truncate at 63 chars because some Kubernetes name fields are limited to this (by the DNS naming spec).
If release name contains chart name it will be used as a full name.
*/}}
{{- define "stigman.fullname" -}}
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
Chart name and version, as used by the helm.sh/chart label.
*/}}
{{- define "stigman.chart" -}}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Common labels — applied as metadata labels on all resources.
Includes version/chart, which CHANGE on upgrade; never use these in a selector.
*/}}
{{- define "stigman.labels" -}}
helm.sh/chart: {{ include "stigman.chart" . }}
{{ include "stigman.selectorLabels" . }}
{{- if .Chart.AppVersion }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
{{- end }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end }}

{{/*
Selector labels — the immutable subset used in spec.selector.matchLabels.
Name + instance only; never version or chart (selectors are immutable after create).
The "component" arg distinguishes stigman-api pods from mysql pods within one release.
Usage: {{ include "stigman.selectorLabels" . }} for release-wide, or set via partials below.
*/}}
{{- define "stigman.selectorLabels" -}}
app.kubernetes.io/name: {{ include "stigman.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}

{{/*
Component selector labels — selectorLabels plus a component discriminator so the
stigman-api Service/Deployment and the mysql Service/StatefulSet select disjoint pods.
Usage: {{ include "stigman.componentSelectorLabels" (dict "ctx" . "component" "stigman-api") }}
*/}}
{{- define "stigman.componentSelectorLabels" -}}
{{ include "stigman.selectorLabels" .ctx }}
app.kubernetes.io/component: {{ .component }}
{{- end }}

{{/*
Component labels — full common labels plus the component discriminator.
Usage: {{ include "stigman.componentLabels" (dict "ctx" . "component" "mysql") }}
*/}}
{{- define "stigman.componentLabels" -}}
{{ include "stigman.labels" .ctx }}
app.kubernetes.io/component: {{ .component }}
{{- end }}

{{/*
Name of the stigman-api Service, which the HTTPRoute also targets.
*/}}
{{- define "stigman.api.serviceName" -}}
{{- printf "%s-api" (include "stigman.fullname" .) | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Resolve and validate the API DB secret name. Fails rendering with a clear message
if no existing secret is supplied — the chart never templates Secret objects.
*/}}
{{- define "stigman.api.dbSecretName" -}}
{{- $name := .Values.api.db.existingSecret -}}
{{- if not $name -}}
{{- fail "api.db.existingSecret is required: the chart references an existing Secret and never templates one. Set api.db.existingSecret to the Secret holding the stigman DB password." -}}
{{- end -}}
{{- $name -}}
{{- end }}

{{/*
Resolve and validate the MySQL secret name (only meaningful when mysql.enabled).
*/}}
{{- define "stigman.mysql.secretName" -}}
{{- $name := .Values.mysql.existingSecret -}}
{{- if not $name -}}
{{- fail "mysql.existingSecret is required when mysql.enabled=true: the chart references an existing Secret (root + stigman passwords) and never templates one. Set mysql.existingSecret, or set mysql.enabled=false to use an external database." -}}
{{- end -}}
{{- $name -}}
{{- end }}

{{/*
Resolve api.db.host. An explicit value always wins. Otherwise, when mysql.enabled,
derive the bundled MySQL Service's DNS name in this release's namespace — the
Service name is fixed literal "mysql" (see templates/mysql/service.yaml). Fails
rendering if neither an explicit host nor the bundled MySQL is available.
*/}}
{{- define "stigman.api.dbHost" -}}
{{- if .Values.api.db.host -}}
{{- .Values.api.db.host -}}
{{- else if .Values.mysql.enabled -}}
{{- printf "mysql.%s.svc.cluster.local" .Release.Namespace -}}
{{- else -}}
{{- fail "api.db.host is required when mysql.enabled=false: the chart has no external database to point at. Set api.db.host to your external database host." -}}
{{- end -}}
{{- end }}
