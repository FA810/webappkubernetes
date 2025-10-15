# ===============================
# setup-kind.ps1
# Setup completo del cluster Kind per Banking Web App
# ===============================

$ErrorActionPreference = "Stop"

# Percorsi
$KindConfig = "C:\k8s\kind-config.yaml"
$ManifestsPath = "C:\k8s"

# ========================================================
# Step 0: Preload delle immagini necessarie
# ========================================================
Write-Host "Caricamento immagini Docker nel cluster Kind..." -ForegroundColor Yellow

docker pull apache/kafka:3.9.1
docker pull confluentinc/cp-zookeeper:7.4.4
docker pull postgres:latest
docker pull tuonomeutente/bankingwebapp:latest  # Sostituisci con il nome corretto della tua immagine

kind load docker-image apache/kafka:3.9.1 --name banking-cluster
kind load docker-image confluentinc/cp-zookeeper:7.4.4 --name banking-cluster
kind load docker-image postgres:latest --name banking-cluster
kind load docker-image tuonomeutente/bankingwebapp:latest --name banking-cluster

# ========================================================
# Step 1: Elimina vecchio cluster
# ========================================================
Write-Host "Eliminazione cluster precedente (se esiste)..." -ForegroundColor Yellow
kind delete cluster --name banking-cluster | Out-Null

# ========================================================
# Step 2: Crea nuovo cluster Kind multi-node
# ========================================================
Write-Host "Creazione nuovo cluster Kind..." -ForegroundColor Yellow
kind create cluster --name banking-cluster --config $KindConfig

if ($LASTEXITCODE -ne 0) {
    Write-Host "Errore nella creazione del cluster!" -ForegroundColor Red
    exit 1
}

Write-Host "Cluster creato con successo!" -ForegroundColor Green

# ========================================================
# Step 3: Verifica connessione Kubernetes
# ========================================================
Write-Host "Verifica connessione a Kubernetes..."
kubectl cluster-info

# ========================================================
# Step 4: Applica manifest YAML (Postgres, Kafka, Zookeeper, Webapp)
# ========================================================
Write-Host "Applicazione dei manifest YAML in $ManifestsPath ..." -ForegroundColor Yellow
kubectl apply -f $ManifestsPath

# ========================================================
# Step 5: Attendere avvio pod
# ========================================================
Write-Host "Attendere l’avvio dei pod..."
Start-Sleep -Seconds 15

Write-Host "Stato dei pod:" -ForegroundColor Cyan
kubectl get pods -o wide

Write-Host "Quando tutti i pod sono Running, apri: http://localhost:30080"
Write-Host "Setup completato!" -ForegroundColor Green
