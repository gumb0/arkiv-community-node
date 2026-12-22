# The marketplace commands: the TypeScript source on the pinned Node
# image, run as it is; Node strips the types itself, so there is no
# build step. Built locally by compose, never pulled as a tool image.
# The base image is held still by digest.
FROM node:22.24.0-trixie-slim@sha256:45721e27b64d8e502e2f73c1662ecc4ec1e21da6c750402cbff7b508b4e42298
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci --omit=dev && npm cache clean --force
COPY src ./src
COPY addresses.json ./
# The keystore lives in the mounted secrets directory; the node is
# reached over the compose network (see compose.yaml).
ENTRYPOINT ["node", "src/cli.ts"]
