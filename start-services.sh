#!/usr/bin/env bash
# Quick start script for Docker Compose
# Run from WSL: bash start-services.sh

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" &> /dev/null && pwd)"
cd "$SCRIPT_DIR"

echo "════════════════════════════════════════════════════════════"
echo "  Docker Compose Quick Start"
echo "════════════════════════════════════════════════════════════"
echo ""

# Check if docker is available
if ! command -v docker &> /dev/null; then
    echo "❌ Docker is not installed or not in PATH"
    echo "Please install Docker first. See DOCKER_SETUP.md for instructions."
    exit 1
fi

# Check if docker daemon is running
if ! docker info &> /dev/null; then
    echo "❌ Docker daemon is not running"
    echo "Start Docker: sudo service docker start"
    exit 1
fi

echo "✓ Docker is ready"
echo ""

# Start services
echo "🚀 Starting services..."
docker compose up -d

echo ""
echo "⏳ Waiting for services to be healthy..."
sleep 5

# Check status
echo ""
echo "════════════════════════════════════════════════════════════"
echo "  Service Status"
echo "════════════════════════════════════════════════════════════"
docker compose ps

echo ""
echo "📊 Service Health:"
echo "  • Zookeeper:  localhost:2181"
echo "  • Kafka:      localhost:9092 (host.docker.internal:9092 from Windows)"
echo "  • Redis:      localhost:6379"
echo ""
echo "📋 Useful commands:"
echo "  • View logs:     docker compose logs -f kafka"
echo "  • Stop services: docker compose down"
echo "  • Restart:       docker compose restart"
echo "  • Check health:  docker compose ps"
echo ""
echo "✅ All services started! Check the logs above for any errors."
echo ""

