FROM alpine/k8s:1.37.3@sha256:13dc944ef9f90986517337e9145e0f25457a825ff2b5c285e06252542326e5aa AS base

WORKDIR /app

RUN apk upgrade --no-cache && apk add --no-cache nodejs npm

COPY package.json package-lock.json ./

FROM base AS build
RUN npm ci --ignore-scripts
COPY ./tsconfig.json ./
COPY ./src ./src
RUN npm run build && npm prune --omit=dev --ignore-scripts

FROM base
RUN apk add --no-cache borgbackup openssh-client mongodb-tools
COPY --from=build /app/node_modules ./node_modules
COPY --from=build /app/dist ./dist

ENTRYPOINT ["npm", "start", "--"]
