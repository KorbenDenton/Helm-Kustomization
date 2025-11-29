#!/bin/bash

sudo apt-get update && sudo apt-get upgrade
sudo mkdir -p /data/postgres

if [[ $(hostname) == "k3s-master" ]]; then
    # Установка k3s-server
    curl -fL https://raw.githubusercontent.com/k3s-io/k3s/master/install.sh | sh -s - server --disable=traefik --flannel-iface=enp0s8 --node-ip=192.168.33.10
    sudo cat /var/lib/rancher/k3s/server/node-token > /vagrant/node-token
    mkdir -p /home/vagrant/.kube
    sudo cp /etc/rancher/k3s/k3s.yaml /home/vagrant/.kube/config
    sudo chmod 644 /home/vagrant/.kube/config
    echo 'export KUBECONFIG=/home/vagrant/.kube/config' >> /home/vagrant/.bashrc
    source /home/vagrant/.bashrc
    sudo systemctl enable k3s 

    # Установка cert-manager
    kubectl apply -f https://github.com/cert-manager/cert-manager/releases/download/v1.17.1/cert-manager.yaml

    # Установка ingress-nginx
    kubectl apply -f https://raw.githubusercontent.com/kubernetes/ingress-nginx/main/deploy/static/provider/cloud/deploy.yaml
    kubectl wait --for=condition=ready -f https://raw.githubusercontent.com/kubernetes/ingress-nginx/main/deploy/static/provider/cloud/deploy.yaml --timeout=60s

    # Установка Helm
    wget https://get.helm.sh/helm-v3.17.1-linux-amd64.tar.gz
    tar -zxvf helm-v3.17.1-linux-amd64.tar.gz
    sudo mv linux-amd64/helm /usr/local/bin/
    rm -rf helm-v3.17.1-linux-amd64.tar.gz linux-amd64
fi

NODE_TOKEN=$(cat /vagrant/node-token)

if [[ $(hostname) == "k3s-worker1" ]]; then
    # Установка k3s-agent
    while [ ! -f /vagrant/node-token ]; do sleep 1; done
    curl -fL https://raw.githubusercontent.com/k3s-io/k3s/master/install.sh | sh -s - agent --server=https://192.168.33.10:6443 --token=$NODE_TOKEN --flannel-iface=enp0s8 --node-ip=192.168.33.11
    sudo systemctl enable k3s-agent 
fi

if [[ $(hostname) == "k3s-worker2" ]]; then
    # Установка k3s-agent
    while [ ! -f /vagrant/node-token ]; do sleep 1; done
    curl -fL https://raw.githubusercontent.com/k3s-io/k3s/master/install.sh | sh -s - agent --server=https://192.168.33.10:6443 --token=$NODE_TOKEN --flannel-iface=enp0s8 --node-ip=192.168.33.12
    sudo systemctl enable k3s-agent
    sudo rm /vagrant/node-token
fi

