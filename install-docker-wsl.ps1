# Docker + WSL2 Installation Script for Windows
# Run this as Administrator: Right-click PowerShell → "Run as Administrator"
# Then: Set-ExecutionPolicy -ExecutionPolicy Bypass -Scope Process
# Then: .\install-docker-wsl.ps1

Write-Host "Starting WSL2 + Docker installation..." -ForegroundColor Green

# Step 1: Install WSL2 with Ubuntu
Write-Host "`n[Step 1/4] Installing WSL2 with Ubuntu..." -ForegroundColor Cyan
wsl --install -d Ubuntu

Write-Host "`nWSL2 installation in progress. If prompted, restart Windows when done." -ForegroundColor Yellow
Write-Host "After restart, run the next steps from this script." -ForegroundColor Yellow

# Step 2: Set default to WSL2
Write-Host "`n[Step 2/4] Setting WSL2 as default..." -ForegroundColor Cyan
wsl --set-default-version 2

# Step 3: Verify WSL installation
Write-Host "`n[Step 3/4] Verifying WSL installation..." -ForegroundColor Cyan
wsl -l -v

Write-Host "`n[Step 4/4] WSL setup complete. Now installing Docker inside WSL..." -ForegroundColor Cyan
Write-Host "Running Docker installation commands in Ubuntu..." -ForegroundColor Cyan

# Step 4: Install Docker inside WSL (run these commands in Ubuntu)
$dockerInstallScript = @"
#!/bin/bash
set -e

echo "Installing Docker inside Ubuntu..."

# Update package lists
sudo apt update

# Install prerequisites
sudo apt install -y ca-certificates curl gnupg lsb-release

# Add Docker GPG key
sudo mkdir -p /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/ubuntu/gpg | sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg

# Add Docker repository
echo "deb [arch=\$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/ubuntu \
\$(lsb_release -cs) stable" | sudo tee /etc/apt/sources.list.d/docker.list > /dev/null

# Install Docker
sudo apt update
sudo apt install -y docker-ce docker-ce-cli containerd.io docker-compose-plugin

# Start Docker
sudo service docker start

# Allow non-root docker access (optional but recommended)
sudo usermod -aG docker \$USER

echo "✓ Docker installed successfully!"
docker --version
docker compose version

echo ""
echo "Docker is ready. You can now run 'docker compose up -d' from your project."
"@

# Save the install script and run it in WSL
$tempScript = "$env:TEMP\docker-install.sh"
$dockerInstallScript | Out-File -FilePath $tempScript -Encoding UTF8

Write-Host "`nEntering WSL to install Docker..." -ForegroundColor Cyan
wsl bash -c "bash /mnt/c/Users/$env:USERNAME/AppData/Local/Temp/docker-install.sh"

Write-Host "`n[COMPLETE] WSL2 and Docker are now installed!" -ForegroundColor Green
Write-Host "`nNext steps:" -ForegroundColor Cyan
Write-Host "1. Open a new WSL terminal (type 'wsl' in PowerShell)"
Write-Host "2. Navigate to project: cd /mnt/c/projects/poc/7-day-prep/day1/demo"
Write-Host "3. Run: docker compose up -d"
Write-Host "4. Check status: docker compose ps"
Write-Host "5. View logs: docker compose logs -f kafka"

