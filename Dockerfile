FROM node:22 AS base
# Install dependencies only when needed
FROM base AS deps

# ENV NEXT_PUBLIC_API_URL=https://bookhealth-api.atparui.com

RUN apt-get update && apt-get install -y libc6
WORKDIR /app

# Enable pnpm and install dependencies
COPY package.json pnpm-lock.yaml* ./
RUN npm install -g pnpm && pnpm i --frozen-lockfile


# Rebuild the source code only when needed
FROM base AS builder
WORKDIR /app
COPY --from=deps /app/node_modules ./node_modules
COPY . .

# Accept build arguments for Next.js public environment variables
ARG NEXT_PUBLIC_CONVEX_URL
ARG NEXT_PUBLIC_CONVEX_SITE_URL
ARG NEXT_PUBLIC_VAPI_CLIENT_TOKEN
ARG NEXT_PUBLIC_VAPI_SERVER_TOKEN
ARG NEXT_PUBLIC_VAPI_INTERVIEW_GENERATOR_ID
ARG NEXT_PUBLIC_VAPI_INTERVIEW_TAKER_ID

# Set environment variables for build
ENV NEXT_PUBLIC_CONVEX_URL=$NEXT_PUBLIC_CONVEX_URL
ENV NEXT_PUBLIC_CONVEX_SITE_URL=$NEXT_PUBLIC_CONVEX_SITE_URL
ENV NEXT_PUBLIC_VAPI_CLIENT_TOKEN=$NEXT_PUBLIC_VAPI_CLIENT_TOKEN
ENV NEXT_PUBLIC_VAPI_SERVER_TOKEN=$NEXT_PUBLIC_VAPI_SERVER_TOKEN
ENV NEXT_PUBLIC_VAPI_INTERVIEW_GENERATOR_ID=$NEXT_PUBLIC_VAPI_INTERVIEW_GENERATOR_ID
ENV NEXT_PUBLIC_VAPI_INTERVIEW_TAKER_ID=$NEXT_PUBLIC_VAPI_INTERVIEW_TAKER_ID

# Next.js telemetry disabled
ENV NEXT_TELEMETRY_DISABLED=1

# Build using pnpm
RUN npm install -g pnpm && pnpm run build

# Production image, copy all the files and run next
FROM base AS runner
WORKDIR /app

ENV NODE_ENV=production
ENV NEXT_TELEMETRY_DISABLED=1

RUN addgroup --system --gid 1001 nodejs
RUN adduser --system --uid 1001 nextjs

# Set the correct permission for prerender cache  
RUN mkdir .next
RUN chown nextjs:nodejs .next

# Automatically leverage output traces to reduce image size
COPY --from=builder --chown=nextjs:nodejs /app/public ./public
COPY --from=builder --chown=nextjs:nodejs /app/.next/standalone ./
COPY --from=builder --chown=nextjs:nodejs /app/.next/static ./.next/static

USER nextjs

EXPOSE 3000

ENV PORT=3000

CMD ["node", "server.js"]