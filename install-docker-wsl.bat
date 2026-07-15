@echo off
REM Docker + WSL2 Installation Batch Script
REM Run this as Administrator: Right-click Command Prompt → "Run as Administrator"

echo.
echo ===================================
echo  Docker + WSL2 Installation Script
echo ===================================
echo.

echo [Step 1/4] Installing WSL2 with Ubuntu...
wsl --install -d Ubuntu

echo.
echo [RESTART REQUIRED]
echo If you see a restart prompt, please restart Windows now.
echo After restart, open Command Prompt as Administrator and run this script again.
echo.
pause

echo [Step 2/4] Setting WSL2 as default...
wsl --set-default-version 2

echo [Step 3/4] Listing installed WSL distributions...
wsl -l -v

echo.
echo [Step 4/4] Installing Docker inside Ubuntu...
echo Running Docker installation in WSL. This may take 5-10 minutes...
echo.

wsl bash -c "sudo apt update && sudo apt install -y ca-certificates curl gnupg lsb-release && sudo mkdir -p /etc/apt/keyrings && curl -fsSL https://download.docker.com/linux/ubuntu/gpg | sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg && echo 'deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/ubuntu $(lsb_release -cs) stable' | sudo tee /etc/apt/sources.list.d/docker.list > /dev/null && sudo apt update && sudo apt install -y docker-ce docker-ce-cli containerd.io docker-compose-plugin && sudo service docker start && echo 'Docker installed successfully!' && docker --version && docker compose version"

echo.
echo ===================================
echo [COMPLETE] WSL2 and Docker installed!
echo ===================================
echo.
echo Next steps:
echo 1. Open WSL: Type "wsl" in PowerShell or Command Prompt
echo 2. Navigate: cd /mnt/c/projects/poc/7-day-prep/day1/demo
echo 3. Start services: docker compose up -d
echo 4. Check status: docker compose ps
echo 5. View logs: docker compose logs -f kafka
echo.
pause

