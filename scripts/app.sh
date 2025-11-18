#!/bin/bash

COLOR1="blue"
COLOR2="green"

IMAGE="$2"
KUBECONFIG="/var/lib/jenkins/kubeconfig.yml"

if [ "$1" == "deploy" ]; then
    if [ -z "$IMAGE" ]; then
        echo "Usage: ./app.sh deploy <image>"
        exit 1
    fi

    ACTIVE=$(kubectl --kubeconfig=$KUBECONFIG get svc yamaha -n sak_yamaha -o jsonpath='{.spec.selector.color}' 2>/dev/null)

    if [ "$ACTIVE" == "blue" ]; then
        TARGET="green"
    else
        TARGET="blue"
    fi

    echo "Active: $ACTIVE"
    echo "Deploying new version to: $TARGET"
    echo "Using image: $IMAGE"

    # Replace image dynamically
    sed "s|sak/yamaha:latest|$IMAGE|g" k8s/app/deployment-$TARGET.yml | kubectl --kubeconfig=$KUBECONFIG apply -f -

    # Wait rollout
    kubectl --kubeconfig=$KUBECONFIG rollout status deployment/yamaha-$TARGET -n sak_yamaha

    # Swap service selector
    kubectl --kubeconfig=$KUBECONFIG patch svc yamaha -n sak_yamaha \
      -p "{\"spec\":{\"selector\":{\"app\":\"yamaha\",\"color\":\"$TARGET\"}}}"

    echo "Blue-Green switch complete!"

elif [ "$1" == "destroy" ]; then
    if [ -z "$2" ]; then
        echo "Usage: ./app.sh destroy <blue|green>"
        exit 1
    fi

    kubectl --kubeconfig=$KUBECONFIG delete deployment yamaha-$2 -n sak_yamaha --ignore-not-found
    echo "Destroyed application color: $2"

else
    echo "Usage:"
    echo "./app.sh deploy <image>"
    echo "./app.sh destroy <blue|green>"
fi
