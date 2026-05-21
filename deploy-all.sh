#!/bin/bash

# Hentikan skrip jika ada salah satu perintah yang eror
set -e

echo "========================================================"
echo "🚀 STARTING AUTOMATED ENTERPRISE INFRASTRUCTURE DEPLOYMENT"
echo "========================================================"

# 1. Masuk ke folder Terraform dan bangun infrastruktur
echo "▶ Step 1: Provisioning Azure Resources via Terraform..."
cd terraform
terraform apply -auto-approve

# 2. Ambil IP publik terbaru dari output Terraform secara otomatis
echo "▶ Step 2: Extracting Load Balancer Public IP..."
LB_PUBLIC_IP=$(terraform output -raw loadbalancer_public_ip)
echo "🔥 New Load Balancer Public IP: $LB_PUBLIC_IP"

# 3. Kembali ke root dan update file hosts.ini di Ansible secara dinamis
cd ..
echo "▶ Step 3: Dynamically updating Ansible inventory..."
# Mengganti IP ProxyCommand dan host loadbalancer di hosts.ini dengan IP baru
sed -i '' "s/ProxyCommand=\"ssh -W %h:%p -q azureuser@[0-9.]*/ProxyCommand=\"ssh -W %h:%p -q azureuser@$LB_PUBLIC_IP/g" ansiory/hosts.ini
sed -i '' "s/lb-node ansible_host=[0-9.]*/lb-node ansible_host=$LB_PUBLIC_IP/g" ansible/inventory/hosts.ini

# 4. Masuk ke folder Ansible dan konfigurasi server
cd ansible
echo "▶ Step 4: Testing SSH connection to all nodes (Ping)..."
sleep 5 # Beri jeda 5 detik agar VM siap menerima koneksi SSH
ansible all -m ping  inventory/hosts.ini

echo "▶ Step 5: Orchestrating Worker Nodes (Docker Containers)..."
ansible-playbook -i inventory/hosts.ini playbooks/workers.yml

echo "▶ Step 6: Configuring HAProxy Load Balancer routing..."
ansible-playbook -i inventory/hosts.ini playbooks/loadbalancer.yml

echo "========================================================"
echo "🎉 DEPLOYMENT SUCCESSFUL! SYSTEM IS LIVE!"
echo "👉 Access your application at: ht_PUBLIC_IP"
echo "========================================================"
