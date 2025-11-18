#!/bin/bash

KUBECONFIG="/var/lib/jenkins/kubeconfig.yml"

if [ "$1" == "deploy" ]; then
    echo "Deploying MySQL..."
    kubectl --kubeconfig=$KUBECONFIG apply -f k8s/namespace.yml
    kubectl --kubeconfig=$KUBECONFIG apply -f k8s/mysql/mysql-statefulset.yml
    kubectl --kubeconfig=$KUBECONFIG apply -f k8s/mysql/mysql-service.yml
    echo "MySQL deployed."

elif [ "$1" == "destroy" ]; then
    echo "Destroying MySQL..."
    kubectl --kubeconfig=$KUBECONFIG delete -f k8s/mysql/mysql-service.yml --ignore-not-found
    kubectl --kubeconfig=$KUBECONFIG delete -f k8s/mysql/mysql-statefulset.yml --ignore-not-found
    echo "MySQL removed."

else
    echo "Usage: ./mysql.sh deploy | destroy"
fi
