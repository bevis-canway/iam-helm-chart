{{/* vim: set filetype=mustache: */}}
{{/*
Expand the name of the chart.
*/}}
{{- define "bkiam.name" -}}
{{- include "common.names.name" . -}}
{{- end -}}

{{/*
Create a default fully qualified app name.
We truncate at 63 chars because some Kubernetes name fields are limited to this (by the DNS naming spec).
*/}}
{{- define "bkiam.fullname" -}}
{{- include "common.names.fullname" . -}}
{{- end -}}

{{/*
Create chart name and version as used by the chart label.
*/}}
{{- define "bkiam.chart" -}}
{{- include "common.names.chart" . -}}
{{- end -}}

{{/*
Return the proper bkiam image name
*/}}
{{- define "bkiam.image" -}}
{{ include "common.images.image" (dict "imageRoot" .Values.image "global" .Values.global) }}
{{- end -}}

{{/*
Return the proper Docker Image Registry Secret Names
*/}}
{{- define "bkiam.imagePullSecrets" -}}
{{ include "common.images.pullSecrets" (dict "images" (list .Values.image) "global" .Values.global) }}
{{- end -}}

{{/*
 Create the name of the service account to use
 */}}
{{- define "bkiam.serviceAccountName" -}}
{{- if .Values.serviceAccount.create -}}
    {{ default (include "bkiam.fullname" .) .Values.serviceAccount.name }}
{{- else -}}
    {{ default "default" .Values.serviceAccount.name }}
{{- end -}}
{{- end -}}

{{/*
Return true if cert-manager required annotations for TLS signed certificates are set in the Ingress annotations
Ref: https://cert-manager.io/docs/usage/ingress/#supported-annotations
*/}}
{{- define "bkiam.ingress.certManagerRequest" -}}
{{ if or (hasKey . "cert-manager.io/cluster-issuer") (hasKey . "cert-manager.io/issuer") }}
    {{- true -}}
{{- end -}}
{{- end -}}

{{/*
Create a default fully qualified app name.
We truncate at 63 chars because some Kubernetes name fields are limited to this (by the DNS naming spec).
*/}}
{{- define "bkiam.mariadb.fullname" -}}
{{- if .Values.mariadb.fullnameOverride -}}
  {{- .Values.mariadb.fullnameOverride | trunc 63 | trimSuffix "-" -}}
{{- else -}}
  {{- printf "%s-mariadb" .Release.Name | trunc 63 | trimSuffix "-" -}}
{{- end -}}
{{- end -}}

{{/*
Return the MariaDB Hostname
*/}}
{{- define "bkiam.databaseHost" -}}
{{- if .Values.mariadb.enabled }}
    {{- if eq .Values.mariadb.architecture "replication" }}
        {{- printf "%s-primary" (include "bkiam.mariadb.fullname" .) | trunc 63 | trimSuffix "-" -}}
    {{- else -}}
        {{- printf "%s" (include "bkiam.mariadb.fullname" .) -}}
    {{- end -}}
{{- else -}}
    {{- printf "%s" .Values.externalDatabase.default.host -}}
{{- end -}}
{{- end -}}

{{/*
Return the MariaDB Port
*/}}
{{- define "bkiam.databasePort" -}}
{{- if .Values.mariadb.enabled }}
    {{- printf "3306" -}}
{{- else -}}
    {{- printf "%d" (.Values.externalDatabase.default.port | int ) -}}
{{- end -}}
{{- end -}}

{{/*
Return the MariaDB Database Name
*/}}
{{- define "bkiam.databaseName" -}}
{{- if .Values.mariadb.enabled }}
    {{- printf "%s" .Values.mariadb.auth.database -}}
{{- else -}}
    {{- printf "%s" .Values.externalDatabase.default.database -}}
{{- end -}}
{{- end -}}

{{/*
Return the MariaDB User
*/}}
{{- define "bkiam.databaseUser" -}}
{{- if .Values.mariadb.enabled }}
    {{- printf "%s" .Values.mariadb.auth.username -}}
{{- else -}}
    {{- printf "%s" .Values.externalDatabase.default.user -}}
{{- end -}}
{{- end -}}

{{/*
Return the MariaDB Password
*/}}
{{- define "bkiam.databasePassword" -}}
{{- if .Values.mariadb.enabled }}
  {{- printf "%s" .Values.mariadb.auth.password -}}
{{- else -}}
  {{- printf "%s" .Values.externalDatabase.default.password -}}
{{- end -}}
{{- end -}}

{{/*
Return the External MariaDB TLS Config
*/}}
{{- define "bkiam.databaseTLSConfig" -}}
{{- if and (not .Values.mariadb.enabled) .Values.externalDatabase.default.tls.enabled }}
tls:
  enabled: {{ .Values.externalDatabase.default.tls.enabled }}
  certCaFile: "{{ .Values.externalDatabase.default.tls.mountPath }}/{{ .Values.externalDatabase.default.tls.certCAFilename }}"
{{- if .Values.externalDatabase.default.tls.certFilename }}
  certFile: "{{ .Values.externalDatabase.default.tls.mountPath }}/{{ .Values.externalDatabase.default.tls.certFilename }}"
{{- end }}
{{- if .Values.externalDatabase.default.tls.certKeyFilename }}
  certKeyFile: "{{ .Values.externalDatabase.default.tls.mountPath }}/{{ .Values.externalDatabase.default.tls.certKeyFilename }}"
{{- end }}
  insecureSkipVerify: {{ .Values.externalDatabase.default.tls.insecureSkipVerify }}
{{- end }}
{{- end -}}

{{/*
Create a default fully qualified redis name.
We truncate at 63 chars because some Kubernetes name fields are limited to this (by the DNS naming spec).
*/}}
{{- define "bkiam.redis.fullname" -}}
{{- if .Values.redis.fullnameOverride -}}
  {{- printf "%s-master" .Values.redis.fullnameOverride | trunc 63 | trimSuffix "-" -}}
{{- else -}}
  {{- $name := default "redis" .Values.redis.nameOverride -}}
  {{- printf "%s-%s-master" .Release.Name $name | trunc 63 | trimSuffix "-" -}}
{{- end -}}
{{- end -}}

{{- define "bkiam.redis.default.host" -}}
  {{- if eq .Values.redis.enabled true -}}
    {{- template "bkiam.redis.fullname" . -}}
  {{- else -}}
    {{- .Values.externalRedis.default.host -}}
  {{- end -}}
{{- end -}}

{{- define "bkiam.redis.default.port" -}}
  {{- if eq .Values.redis.enabled true -}}
    {{- printf "%s" "6379" -}}
  {{- else -}}
    {{- .Values.externalRedis.default.port -}}
  {{- end -}}
{{- end -}}

{{- define "bkiam.redis.default.db" -}}
  {{- if eq .Values.redis.enabled true -}}
    {{- printf "%s" "0" -}}
  {{- else -}}
    {{- .Values.externalRedis.default.db -}}
  {{- end -}}
{{- end -}}

{{- define "bkiam.redis.default.poolSize" -}}
  {{- if eq .Values.redis.enabled true -}}
    {{- printf "%s" "300" -}}
  {{- else -}}
    {{- .Values.externalRedis.default.poolSize -}}
  {{- end -}}
{{- end -}}

{{/*
Get the Redis(TM) Password.
*/}}
{{- define "bkiam.redis.default.password" -}}
{{- if .Values.redis.enabled }}
  {{- printf "%s" .Values.redis.auth.password -}}
{{- else -}}
  {{- .Values.externalRedis.default.password -}}
{{- end -}}
{{- end -}}

{{/*
Return the External Redis TLS Config
*/}}
{{- define "bkiam.redis.default.tls" -}}
{{- if and (not .Values.redis.enabled) .Values.externalRedis.default.tls.enabled }}
tls:
  enabled: {{ .Values.externalRedis.default.tls.enabled }}
  certCaFile: "{{ .Values.externalRedis.default.tls.mountPath }}/{{ .Values.externalRedis.default.tls.certCAFilename }}"
{{- if .Values.externalRedis.default.tls.certFilename }}
  certFile: "{{ .Values.externalRedis.default.tls.mountPath }}/{{ .Values.externalRedis.default.tls.certFilename }}"
{{- end }}
{{- if .Values.externalRedis.default.tls.certKeyFilename }}
  certKeyFile: "{{ .Values.externalRedis.default.tls.mountPath }}/{{ .Values.externalRedis.default.tls.certKeyFilename }}"
{{- end }}
  insecureSkipVerify: {{ .Values.externalRedis.default.tls.insecureSkipVerify }}
{{- end }}
{{- end -}}

{{- define "bkiam.redis.mq.host" -}}
  {{- if eq .Values.redis.enabled true -}}
    {{- template "bkiam.redis.fullname" . -}}
  {{- else -}}
    {{- .Values.externalRedis.mq.host -}}
  {{- end -}}
{{- end -}}

{{- define "bkiam.redis.mq.port" -}}
  {{- if eq .Values.redis.enabled true -}}
    {{- printf "%s" "6379" -}}
  {{- else -}}
    {{- .Values.externalRedis.mq.port -}}
  {{- end -}}
{{- end -}}

{{- define "bkiam.redis.mq.db" -}}
  {{- if eq .Values.redis.enabled true -}}
    {{- printf "%s" "1" -}}
  {{- else -}}
    {{- .Values.externalRedis.mq.db -}}
  {{- end -}}
{{- end -}}

{{- define "bkiam.redis.mq.poolSize" -}}
  {{- if eq .Values.redis.enabled true -}}
    {{- printf "%s" "300" -}}
  {{- else -}}
    {{- .Values.externalRedis.mq.poolSize -}}
  {{- end -}}
{{- end -}}

{{/*
Get the Redis(TM) Password.
*/}}
{{- define "bkiam.redis.mq.password" -}}
{{- if .Values.redis.enabled }}
  {{- printf "%s" .Values.redis.auth.password -}}
{{- else -}}
  {{- .Values.externalRedis.mq.password -}}
{{- end -}}
{{- end -}}

{{/*
Return the External Redis TLS Config
*/}}
{{- define "bkiam.redis.mq.tls" -}}
{{- if and (not .Values.redis.enabled) .Values.externalRedis.mq.tls.enabled }}
tls:
  enabled: {{ .Values.externalRedis.mq.tls.enabled }}
  certCaFile: "{{ .Values.externalRedis.mq.tls.mountPath }}/{{ .Values.externalRedis.mq.tls.certCAFilename }}"
{{- if .Values.externalRedis.mq.tls.certFilename }}
  certFile: "{{ .Values.externalRedis.mq.tls.mountPath }}/{{ .Values.externalRedis.mq.tls.certFilename }}"
{{- end }}
{{- if .Values.externalRedis.mq.tls.certKeyFilename }}
  certKeyFile: "{{ .Values.externalRedis.mq.tls.mountPath }}/{{ .Values.externalRedis.mq.tls.certKeyFilename }}"
{{- end }}
  insecureSkipVerify: {{ .Values.externalRedis.mq.tls.insecureSkipVerify }}
{{- end }}
{{- end -}}

{{/*
Return the proper bkiam migration image
{{- include "bkiam.migration.image" (dict "image" .Values.migration.images.busybox "imageRoot" .Values.image) -}}
*/}}
{{- define "bkiam.migration.image" -}}
{{- $registryName := .image.registry -}}
{{- if not .image.registry -}}
  {{- $registryName = .imageRoot.registry -}}
{{- end -}}
{{- $repositoryName := .image.repository -}}
{{- $tag := .image.tag | toString -}}
{{- if $registryName }}
{{- printf "%s/%s:%s" $registryName $repositoryName $tag -}}
{{- else -}}
{{- printf "%s:%s" $repositoryName $tag -}}
{{- end -}}
{{- end -}}

{{/*
Return the proper bkiam migration busybox image name
*/}}
{{- define "bkiam.migration.busybox.image" -}}
{{- if and .Values.global .Values.global.imageRegistry -}}
  {{- include "common.images.image" (dict "imageRoot" .Values.migration.images.busybox "global" .Values.global) -}}
{{- else -}}
  {{- include "bkiam.migration.image" (dict "image" .Values.migration.images.busybox "imageRoot" .Values.image) -}}
{{- end -}}
{{- end -}}

{{/*
Return the proper bkiam migration k8sWaitFor image name
*/}}
{{- define "bkiam.migration.k8sWaitFor.image" -}}
{{- if and .Values.global .Values.global.imageRegistry -}}
  {{- include "common.images.image" (dict "imageRoot" .Values.migration.images.k8sWaitFor "global" .Values.global) -}}
{{- else -}}
  {{- include "bkiam.migration.image" (dict "image" .Values.migration.images.k8sWaitFor "imageRoot" .Values.image) -}}
{{- end -}}
{{- end -}}

{{/*
Return the OpenPaas Hostname
*/}}
{{- define "bkiam.openPaas.databaseHost" -}}
{{- if not .Values.externalDatabase.openPaas.enabled }}
    {{- if eq .Values.mariadb.architecture "replication" }}
        {{- printf "%s-primary" (include "bkiam.mariadb.fullname" .) | trunc 63 | trimSuffix "-" -}}
    {{- else -}}
        {{- printf "%s" (include "bkiam.mariadb.fullname" .) -}}
    {{- end -}}
{{- else -}}
    {{- printf "%s" .Values.externalDatabase.openPaas.host -}}
{{- end -}}
{{- end -}}

{{/*
Return the OpenPaas Port
*/}}
{{- define "bkiam.openPaas.databasePort" -}}
{{- if not .Values.externalDatabase.openPaas.enabled }}
    {{- printf "3306" -}}
{{- else -}}
    {{- printf "%d" (.Values.externalDatabase.openPaas.port | int ) -}}
{{- end -}}
{{- end -}}

{{/*
Return the OpenPaas Database Name
*/}}
{{- define "bkiam.openPaas.databaseName" -}}
{{- if not .Values.externalDatabase.openPaas.enabled }}
    {{- printf "%s" "open_paas" -}}
{{- else -}}
    {{- printf "%s" .Values.externalDatabase.openPaas.database -}}
{{- end -}}
{{- end -}}

{{/*
Return the OpenPaas User
*/}}
{{- define "bkiam.openPaas.databaseUser" -}}
{{- if not .Values.externalDatabase.openPaas.enabled }}
    {{- printf "%s" .Values.mariadb.auth.username -}}
{{- else -}}
    {{- printf "%s" .Values.externalDatabase.openPaas.user -}}
{{- end -}}
{{- end -}}

{{/*
Return the OpenPaas Password
*/}}
{{- define "bkiam.openPaas.databasePassword" -}}
{{- if not .Values.externalDatabase.openPaas.enabled }}
  {{- printf "%s" .Values.mariadb.auth.password -}}
{{- else -}}
  {{- printf "%s" .Values.externalDatabase.openPaas.password -}}
{{- end -}}
{{- end -}}

{{/*
Expand the name of the service.
*/}}
{{- define "bkiam.serviceName" -}}
{{- printf "%s-web" (include "bkiam.fullname" .) -}}
{{- end -}}

{{/*
Pod volumes
*/}}
{{- define "bkiam.volumes" -}}
{{- if and (not .Values.mariadb.enabled) .Values.externalDatabase.default.tls.enabled }}
- name: default-db-certs
  secret:
    secretName: {{ .Values.externalDatabase.default.tls.existingSecret }}
{{- end }}
{{- if and (not .Values.redis.enabled) .Values.externalRedis.default.tls.enabled }}
- name: default-redis-certs
  secret:
    secretName: {{ .Values.externalRedis.default.tls.existingSecret }}
{{- end }}
{{- if and (not .Values.redis.enabled) .Values.externalRedis.mq.tls.enabled }}
- name: mq-redis-certs
  secret:
    secretName: {{ .Values.externalRedis.mq.tls.existingSecret }}
{{- end }}
{{- end -}}

{{/*
Pod volume mounts
*/}}
{{- define "bkiam.volume-mounts" -}}
{{- if and (not .Values.mariadb.enabled) .Values.externalDatabase.default.tls.enabled }}
- name: default-db-certs
  mountPath: {{ .Values.externalDatabase.default.tls.mountPath }}
{{- end }}
{{- if and (not .Values.redis.enabled) .Values.externalRedis.default.tls.enabled }}
- name: default-redis-certs
  mountPath: {{ .Values.externalRedis.default.tls.mountPath }}
{{- end }}
{{- if and (not .Values.redis.enabled) .Values.externalRedis.mq.tls.enabled }}
- name: mq-redis-certs
  mountPath: {{ .Values.externalRedis.mq.tls.mountPath }}
{{- end }}
{{- end }}