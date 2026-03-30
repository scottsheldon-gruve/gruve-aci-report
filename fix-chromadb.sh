#!/bin/bash
set -e

TARGET=~/gruve-aci-report/templates/chromadb.yaml

cat > "$TARGET" << 'ENDOFFILE'
{{- if .Values.chromadb.enabled }}
apiVersion: apps/v1
kind: Deployment
metadata:
  name: chromadb
  namespace: {{ .Values.global.namespace }}
  labels:
    app: chromadb
spec:
  replicas: 1
  selector:
    matchLabels:
      app: chromadb
  template:
    metadata:
      labels:
        app: chromadb
    spec:
      {{- include "gruve.nodeSelector" . | nindent 6 }}
      securityContext:
        runAsNonRoot: true
        runAsUser: 1000
        fsGroup: 1000
        seccompProfile:
          type: RuntimeDefault
      containers:
        - name: chromadb
          image: "{{ .Values.chromadb.image.repository }}:{{ .Values.chromadb.image.tag }}"
          imagePullPolicy: {{ .Values.global.imagePullPolicy }}
          ports:
            - containerPort: {{ .Values.chromadb.port }}
          env:
            - name: IS_PERSISTENT
              value: "TRUE"
            - name: PERSIST_DIRECTORY
              value: /chroma/data
            - name: ANONYMIZED_TELEMETRY
              value: "FALSE"
          securityContext:
            allowPrivilegeEscalation: false
            capabilities:
              drop:
                - ALL
            seccompProfile:
              type: RuntimeDefault
          resources: {{- toYaml .Values.chromadb.resources | nindent 12 }}
          volumeMounts:
            - name: data
              mountPath: /chroma/data
          readinessProbe:
            httpGet:
              path: /api/v1/heartbeat
              port: {{ .Values.chromadb.port }}
            initialDelaySeconds: 10
            periodSeconds: 10
      volumes:
        - name: data
          persistentVolumeClaim:
            claimName: chromadb-data
---
apiVersion: v1
kind: Service
metadata:
  name: chromadb
  namespace: {{ .Values.global.namespace }}
spec:
  selector:
    app: chromadb
  ports:
    - port: {{ .Values.chromadb.port }}
      targetPort: {{ .Values.chromadb.port }}
{{- end }}
ENDOFFILE

COUNT=$(grep -c "seccompProfile\|drop" "$TARGET")
if [ "$COUNT" -eq 4 ]; then
  echo "OK — chromadb.yaml written correctly ($COUNT seccompProfile/drop entries found)"
else
  echo "ERROR — expected 4 entries, got $COUNT — something went wrong"
  exit 1
fi
