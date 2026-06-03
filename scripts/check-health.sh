#!/bin/bash

# T.RH SIRH - Health Check Script
# Quick status check of all services

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo "╔════════════════════════════════════════════════════╗"
echo "║  💚 T.RH SIRH - Health Check Dashboard            ║"
echo "╚════════════════════════════════════════════════════╝"
echo ""

check_service() {
    local name=$1
    local url=$2
    local port=$3
    
    if curl -s "$url" > /dev/null 2>&1; then
        echo -e "${GREEN}✅${NC} $name (port $port) - ${GREEN}RUNNING${NC}"
        return 0
    else
        echo -e "${RED}❌${NC} $name (port $port) - ${RED}DOWN${NC}"
        return 1
    fi
}

echo -e "${BLUE}🔧 Microservices Status:${NC}"
echo ""
check_service "API Gateway" "http://localhost:3001/health" "3001"
check_service "Core HR Service" "http://localhost:3010/health" "3010"
check_service "Identity Service" "http://localhost:3020/health" "3020"
check_service "Notification Service" "http://localhost:3030/health" "3030"

echo ""
echo -e "${BLUE}📦 Data Services Status:${NC}"
echo ""

if docker-compose ps postgres | grep -q "Up"; then
    echo -e "${GREEN}✅${NC} PostgreSQL (5432) - ${GREEN}RUNNING${NC}"
else
    echo -e "${RED}❌${NC} PostgreSQL (5432) - ${RED}DOWN${NC}"
fi

if docker-compose ps redis | grep -q "Up"; then
    echo -e "${GREEN}✅${NC} Redis (6379) - ${GREEN}RUNNING${NC}"
else
    echo -e "${RED}❌${NC} Redis (6379) - ${RED}DOWN${NC}"
fi

if docker-compose ps elasticsearch | grep -q "Up"; then
    echo -e "${GREEN}✅${NC} Elasticsearch (9200) - ${GREEN}RUNNING${NC}"
else
    echo -e "${RED}❌${NC} Elasticsearch (9200) - ${RED}DOWN${NC}"
fi

echo ""
echo -e "${BLUE}📊 Monitoring & Analytics:${NC}"
echo ""
check_service "Grafana" "http://localhost:3000" "3000"
check_service "Prometheus" "http://localhost:9090" "9090"
check_service "Kibana" "http://localhost:5601" "5601"

echo ""
echo -e "${BLUE}🌐 Frontend:${NC}"
echo ""
check_service "React SPA" "http://localhost:5173" "5173"

echo ""
echo -e "${BLUE}📋 Docker Containers:${NC}"
echo ""
docker-compose ps

echo ""
echo -e "${YELLOW}═════════════════════════════════════════════════════${NC}"
echo -e "${YELLOW}Quick Links:${NC}"
echo -e "${YELLOW}═════════════════════════════════════════════════════${NC}"
echo ""
echo "Frontend:        http://localhost:5173"
echo "API Gateway:     http://localhost:3001"
echo "Grafana:         http://localhost:3000 (admin/admin123)"
echo "Prometheus:      http://localhost:9090"
echo "Kibana:          http://localhost:5601"
echo ""
