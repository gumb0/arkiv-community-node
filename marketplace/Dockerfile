# The marketplace commands: the TypeScript source on the pinned Node
# image, run as it is; Node strips the types itself, so there is no
# build step. Built locally by compose, never pulled as a tool image.
# The base image is held still by digest.
FROM node:22.24.0-trixie-slim@sha256:8aab0e10f343ab58893adc2250a47ec2bd1d3bf0d255e2d971a3045abbaea4e1
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci --omit=dev && npm cache clean --force
COPY src ./src
COPY addresses.json ./
# The keystore lives in the mounted secrets directory; the node is
# reached over the compose network (see compose.yaml).
ENTRYPOINT ["node", "src/cli.ts"]
