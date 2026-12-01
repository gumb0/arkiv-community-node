# The marketplace commands: the TypeScript source on the pinned Node
# image, run as it is; Node strips the types itself, so there is no
# build step. Built locally by compose, never pulled as a tool image.
# The base image is held still by digest.
FROM node:22.23.5-trixie-slim@sha256:f0960f8dc047f358e3fb428f36ccba21732194fa5f0cac849f401e63e62fb9e6
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci --omit=dev && npm cache clean --force
COPY src ./src
COPY addresses.json ./
# The keystore lives in the mounted secrets directory; the node is
# reached over the compose network (see compose.yaml).
ENTRYPOINT ["node", "src/cli.ts"]
