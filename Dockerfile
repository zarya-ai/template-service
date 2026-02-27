# ============================================================
#  Dockerfile — zarya-ai service template
#  [FILL] Adjust base image, build steps, and port.
# ============================================================

# ── Build Stage ──────────────────────────────────────────────
FROM node:20-alpine AS builder
# [FILL] Replace with your build base image

WORKDIR /app

COPY package*.json ./
RUN npm ci --only=production

COPY . .
RUN npm run build   # [FILL] Remove if no build step

# ── Runtime Stage ────────────────────────────────────────────
FROM node:20-alpine AS runtime
# [FILL] Replace with your runtime base image

WORKDIR /app

# Security: run as non-root
RUN addgroup -S appgroup && adduser -S appuser -G appgroup
USER appuser

COPY --from=builder /app/dist ./dist
COPY --from=builder /app/node_modules ./node_modules

EXPOSE 3000   # [FILL] Your service port

HEALTHCHECK --interval=30s --timeout=5s --start-period=10s \
  CMD wget -qO- http://localhost:3000/health || exit 1

CMD ["node", "dist/index.js"]   # [FILL] Your start command
