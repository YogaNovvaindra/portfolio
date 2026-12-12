# syntax=docker/dockerfile:1

FROM node:lts AS builder

WORKDIR /app
COPY package*.json ./
RUN npm install
COPY . .

# Ghost settings for the build environment
ARG NUXT_PUBLIC_GHOST_URL
ENV NUXT_PUBLIC_GHOST_URL=${NUXT_PUBLIC_GHOST_URL}
ENV GHOST_URL=${NUXT_PUBLIC_GHOST_URL}

# Build the Nuxt 3 application
RUN --mount=type=secret,id=NUXT_GHOST_KEY,required=true \
    sh -c 'NUXT_GHOST_KEY="$(cat /run/secrets/NUXT_GHOST_KEY)" npm run build'

# Production image
FROM node:lts-alpine AS production
RUN apk add --no-cache tzdata
ENV TZ=Asia/Jakarta
RUN ln -snf /usr/share/zoneinfo/$TZ /etc/localtime

WORKDIR /app

# Copy the server output from builder
COPY --from=builder /app/.output ./

# Set runtime environment variables
ARG NUXT_PUBLIC_GHOST_URL
ENV NUXT_PUBLIC_GHOST_URL=${NUXT_PUBLIC_GHOST_URL}
ENV GHOST_URL=${NUXT_PUBLIC_GHOST_URL}
ENV PORT=3000
ENV NODE_ENV=production

EXPOSE 3000

CMD ["node", "server/index.mjs"]
