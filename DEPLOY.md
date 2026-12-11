# Deployment Guide: Fly.io + Neon + Upstash + Cloudflare R2

This guide walks you through deploying the karair Rails 8 application to production using **Fly.io** (container hosting), **Neon** (serverless PostgreSQL), **Upstash** (serverless Redis), and **Cloudflare R2** (S3-compatible object storage), with **Cloudflare DNS** for your custom domain.

---

## Prerequisites

- Fly.io account (`fly auth login`)
- Neon account (neon.tech)
- Upstash account (upstash.com)
- Cloudflare account with custom domain already configured
- Docker installed locally (for building)

---

## 1. Create External Services

### 1.1 Neon PostgreSQL Database

1. Go to [Neon Console](https://console.neon.tech/)
2. Create a new project → copy the **Connection String** (looks like `postgresql://user:pass@ep-xxx.us-east-1.aws.neon.tech/dbname?sslmode=require`)
3. **Important**: Enable "Allow connections from anywhere" (0.0.0.0/0) in Neon dashboard → Settings → Connection Pooling → IP Allowlist

### 1.2 Upstash Redis

1. Go to [Upstash Console](https://console.upstash.com/)
2. Create a new Redis database → copy the **REST URL** and **REST Token**
2. Format the Redis URL: `rediss://default:<token>@<host>:6379` (use `rediss://` for TLS)
3. Note: Upstash Redis supports both Redis and REST API — we use the Redis protocol for Rails

### 1.3 Cloudflare R2 Bucket

1. Go to [Cloudflare Dashboard](https://dash.cloudflare.com/) → R2
2. Create a bucket (e.g., `karair-production`)
3. Go to **R2 → Manage R2 API Tokens** → Create API Token
   - Permissions: **Object Read & Write** for the bucket
4. Copy **Access Key ID** and **Secret Access Key**
5. Note your **Account ID** (right sidebar in R2 dashboard)
6. Your R2 endpoint: `https://<account-id>.r2.cloudflarestorage.com`

---

## 2. Generate Rails Master Key

```bash
# If you don't have one already
rails credentials:edit  # creates config/master.key and config/credentials.yml.enc
cat config/master.key   # copy this value
```

**Save this key** — you'll need it for Fly.io secrets.

---

## 3. Launch Fly.io App

```bash
# From project root
fly launch --name karair --region ord --no-deploy
```

This creates `fly.toml` (already exists — it'll ask to overwrite, say **yes**).

**Choose region close to your Neon/Upstash** (e.g., `ord` for US East, `iad` for US East, `lax` for US West).

---

## 4. Set Fly.io Secrets

```bash
# Required secrets
fly secrets set RAILS_MASTER_KEY=<your-master-key>
fly secrets set DATABASE_URL="postgresql://user:pass@ep-xxx.us-east-1.aws.neon.tech/dbname?sslmode=require"
fly secrets set REDIS_URL="rediss://default:<token>@<host>:6379"
fly secrets set ALLOWED_HOSTS="karair.fly.dev,yourdomain.com,www.yourdomain.com"

# Cloudflare R2 secrets
fly secrets set R2_ACCESS_KEY_ID=<your-r2-access-key>
fly secrets set R2_SECRET_ACCESS_KEY=<your-r2-secret-key>
fly secrets set R2_BUCKET=karair-production
fly secrets set R2_ENDPOINT=https://<account-id>.r2.cloudflarestorage.com
fly secrets set R2_REGION=auto
```

> **Tip**: Use `fly secrets import < .env.production` if you have a `.env.production` file.

---

## 5. Deploy

```bash
fly deploy
```

This will:
1. Build the Docker image (multi-stage, ~2-3 min)
2. Push to Fly.io registry
3. Start the container with health checks
4. Run database migrations automatically (via `bin/rails db:migrate` in Dockerfile)

---

## 6. Verify Deployment

```bash
# Check app status
fly status

# View logs
fly logs

# Open in browser
fly open
```

Test these endpoints:
- `https://karair.fly.dev/up` — Rails health check
- `https://karair.fly.dev/` — Home page
- WebSocket: Check browser dev tools → Network → WS for Action Cable connection

---

## 7. Configure Cloudflare DNS

### 7.1 Add CNAME Record

1. Go to **Cloudflare Dashboard** → Your Domain → **DNS** → **Records**
2. Add record:
   - **Type**: `CNAME`
   - **Name**: `@` (root) or `www`
   - **Target**: `karair.fly.dev` (your Fly.io app hostname)
   - **Proxy status**: **Proxied** (orange cloud) ✅
   - **TTL**: Auto

### 7.2 SSL/TLS Settings

1. Go to **SSL/TLS** → **Overview**
2. Set encryption mode: **Full (strict)** — Fly.io provides valid certs

### 7.3 Enable WebSocket Support

Cloudflare proxies WebSocket by default when **Proxied** is enabled. No extra config needed.

### 7.4 (Optional) Cloudflare VPC — Private Networking

Cloudflare now supports **VPC (Virtual Private Cloud)** for private networking between Cloudflare Workers/Pages and your origin.

If you want to use Cloudflare VPC for private connectivity:

1. Go to **Cloudflare Dashboard** → **Zero Trust** → **Networks** → **VPC**
2. Create a VPC → note the **VPC ID**
3. In Fly.io, you can peer with Cloudflare VPC using Fly's **Private Networking** (requires Fly.io organization on paid plan)
4. This keeps traffic between Cloudflare edge and Fly.io off the public internet

> **Note**: For most $0 deployments, the public proxied CNAME above is sufficient. VPC peering is for compliance/latency-sensitive workloads.

---

## 8. Post-Deploy Checklist

- [ ] Visit `https://yourdomain.com` — loads correctly
- [ ] Sign up / log in — Devise works
- [ ] Create a job posting — Active Storage uploads to R2
- [ ] Real-time notifications — open two browser tabs, trigger a notification
- [ ] Check `fly logs` for any errors
- [ ] Set up monitoring: `fly dashboard` → Metrics

---

## 9. Common Issues & Fixes

| Issue | Fix |
|-------|-----|
| `DATABASE_URL` connection refused | Check Neon IP allowlist (0.0.0.0/0), verify SSL mode |
| `REDIS_URL` connection refused | Use `rediss://` (TLS), verify Upstash host/port |
| R2 upload fails | Verify R2 credentials, bucket name, endpoint format |
| WebSocket 404/403 | Ensure `config.action_cable.allowed_request_origins` includes your domain |
| `RAILS_MASTER_KEY` not found | `fly secrets set RAILS_MASTER_KEY=<key>` |
| Health check fails | Check `fly logs`, ensure `bin/rails` boots (PORT=8080) |

---

## 10. Scaling & Costs (Free Tier Limits)

| Service | Free Tier |
|---------|-----------|
| **Fly.io** | 3 shared-cpu-1x VMs, 160GB monthly outbound, 3GB persistent volume |
| **Neon** | 0.5 GB storage, 100 hrs compute/month, 1 project |
| **Upstash Redis** | 10K requests/day, 256 MB storage |
| **Cloudflare R2** | 10 GB storage, 1M Class A ops, 10M Class B ops/month |
| **Cloudflare DNS/CDN** | Unlimited |

---

## 11. Useful Commands

```bash
# SSH into running container
fly ssh console

# Run Rails console
fly ssh console -C "bin/rails console"

# Run migrations manually
fly ssh console -C "bin/rails db:migrate"

# View secrets (values hidden)
fly secrets list

# Update a secret
fly secrets set KEY=new-value

# Scale horizontally
fly scale count 2

# Rollback
fly releases
fly rollback vN
```

---

## Architecture Diagram

```
┌─────────────────┐     ┌──────────────────┐     ┌────────────────┐
│   Cloudflare    │────▶│     Fly.io       │────▶│     Neon       │
│   (DNS + CDN)   │     │  (Rails 8 App)   │     │  (PostgreSQL)  │
└─────────────────┘     └──────────────────┘     └────────────────┘
                              │       │       ▲
                              ▼       ▼       │
                        ┌──────────────────┐  │
                        │    Upstash       │  │
                        │    (Redis)       │──┘
                        └──────────────────┘
                              │
                              ▼
                        ┌──────────────────┐
                        │  Cloudflare R2   │
                        │  (Active Storage)│
                        └──────────────────┘
```

---

## Next Steps

- Set up **GitHub Actions** for CI/CD (test → deploy on push to main)
- Add **error tracking** (Sentry free tier)
- Configure **backup strategy** for Neon (point-in-time recovery)
- Monitor **Fly.io metrics** for scaling decisions