#!/usr/bin/env bash
set -euo pipefail

NAMESPACE=${1:-sak}
TARGET=${2:-}

if [[ -z "$TARGET" ]]; then
  echo "Usage: $0 <namespace> <blue|green>"
  exit 2
fi

if [[ "$TARGET" != "blue" && "$TARGET" != "green" ]]; then
  echo "Target must be 'blue' or 'green'"
  exit 2
fi

echo "Patching service sak-app in namespace $NAMESPACE to point to version=$TARGET"
kubectl -n "$NAMESPACE" patch service sak-app --type='json' -p="[{\"op\":\"replace\",\"path\":\"/spec/selector/version\",\"value\":\"$TARGET\"}]"

echo "Waiting for endpoints to update..."
kubectl -n "$NAMESPACE" get endpoints sak-app -o yaml
echo "Done. Service now points to version=$TARGET"
