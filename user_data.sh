#!/bin/bash
set -euxo pipefail

# Update OS
dnf update -y

# Install Docker
dnf install -y docker

systemctl enable docker
systemctl start docker

# Wait for Docker
until docker info >/dev/null 2>&1; do
  sleep 5
done

# Allow users to use Docker
usermod -aG docker ec2-user
usermod -aG docker ssm-user

# Create directories
mkdir -p /opt/strapi
chown -R 1000:1000 /opt/strapi

# Create Dockerfile
cat << 'EOF' > /opt/strapi/Dockerfile
FROM node:18-alpine

WORKDIR /srv/app

RUN apk add --no-cache python3 make g++

RUN npx create-strapi-app@latest app \
  --quickstart \
  --no-run

WORKDIR /srv/app/app

ENV NODE_ENV=production

RUN npm install
RUN npm run build

EXPOSE 1337

CMD ["npm", "run", "start"]
EOF

# Build Strapi image locally
docker build -t strapi-local /opt/strapi

# Run Strapi
docker run -d \
  --name strapi \
  -p 1337:1337 \
  -e NODE_ENV=production \
  -e APP_KEYS="key1,key2,key3,key4" \
  -e API_TOKEN_SALT="randomtokensalt123" \
  -e ADMIN_JWT_SECRET="adminjwtsecret123" \
  -e JWT_SECRET="jwtsecret123" \
  -v /opt/strapi/data:/srv/app/app \
  --restart unless-stopped \
  strapi-local