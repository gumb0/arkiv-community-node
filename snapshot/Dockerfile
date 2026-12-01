# Snapshot restore image: the tools the restore script needs on a plain
# Alpine base, pinned by digest. Built locally by compose and run once,
# by setup.sh, when the chain volumes are empty; never started by `up`.
FROM alpine:3.22.8@sha256:49340b346798875b5592e5d420241f2f9cfba5f47e62ebb1446a1b34734e898f

# The CA bundle is upgraded past the base image's: a snapshot host whose
# certificate chain needs a newer root would otherwise fail the download.
RUN apk add --no-cache --upgrade ca-certificates ca-certificates-bundle bash curl jq zstd

COPY restore.sh /usr/local/bin/restore.sh
ENTRYPOINT ["bash", "/usr/local/bin/restore.sh"]
