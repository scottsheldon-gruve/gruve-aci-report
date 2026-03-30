{{- define "gruve.labels" -}}
app.kubernetes.io/name: gruve-aci-report
app.kubernetes.io/instance: {{ .Release.Name }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end }}

{{- define "gruve.selectorLabels" -}}
app.kubernetes.io/name: gruve-aci-report
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}

{{- define "gruve.nodeSelector" -}}
{{- if .Values.nodeSelector }}
nodeSelector:
  {{- toYaml .Values.nodeSelector | nindent 2 }}
{{- end }}
{{- end }}
