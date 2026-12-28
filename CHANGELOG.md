# Changelog

Notable changes per release, newest first. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/) from 0.4.1
on, and the version numbers follow [Semantic Versioning](https://semver.org/):
a release's entries are grouped as Added, Changed, Fixed or Removed,
a summary and upgrade notes may precede them, and earlier releases
keep the shape they were written in. The update procedure is the
same for every release: `git pull` in this clone, then `./setup.sh`.
An "Upgrade notes" line appears only when a release needs more than
that.

## [Unreleased]

## [0.5.0] - 2026-12-28

The beacon node keeps its boot nodes as trusted peers, so a node no
longer stays at 0 peers after they answered slowly; the image pins
come from the network's own file; every image moves to a newer base
or release, and the images are scanned for known vulnerabilities
each week.

Upgrade notes: `git pull` and `./setup.sh --refresh`, not `./setup.sh`
alone, so the clone of the network artifacts has `images.env`.

### Added

- A weekly scan of the images for known vulnerabilities
  (`tests/image-scan.sh`). It fails on a high or critical one that
  has a fix. The ones accepted, each with its reason, are in
  `.trivyignore.yaml`.

### Changed

- The image pins are read from `images.env`, which the network now
  publishes beside its script, pinned by digest and covered by its
  checksums, instead of being scraped from the script. A clone of the
  artifacts from before that file needs `./setup.sh --refresh`.
- The beacon node holds the network's boot nodes as trusted peers:
  the consensus container registers them through the beacon API at
  every start, so the beacon node never drops them for slow answers
  and re-dials them every few seconds while one is disconnected. A
  node whose boot nodes all answered slowly at once dropped them and
  could stay at 0 peers for hours. Discovery is off, as on the
  execution side: the node peers with the boot nodes alone. The
  change follows the network operator's own node script. `./setup.sh`
  recreates the consensus container with it.
- The tunnel client moves to frp 0.72.1. It fixes reconnects that
  could hang after a failed write or a closed session, and a crash
  while the client logs. It works with tunnel servers on frp 0.61.1
  and later. `./setup.sh` rebuilds the tunnel image and restarts the
  tunnel with it.
- The tunnel and snapshot images move to Alpine 3.22.8, pinned by
  digest, which fixes known issues in musl, zlib and OpenSSL. The
  issues left in its OpenSSL and BusyBox are ones the images do not
  reach. The tunnel image used to take whatever `alpine:3.22` the
  machine had pulled last.
- The marketplace image moves to Node 22.24.0 on Debian 13
  (`trixie-slim`). On Debian 12 the image carried known issues in apt,
  PAM, zlib and zstd.
- The monitor moves to Uptime Kuma 2.5.13, which has security fixes
  since 2.4.0, in its slim image: it leaves out Chromium and the
  embedded MariaDB, which the suggested monitors and SQLite do not
  need, and with them most of the full image's known issues. The
  monitor's data is upgraded in place when it starts.
- The marketplace commands move to viem 2.58.10 and ws 8.23.1, for
  CVE-2026-140009 in ws 8.21.0.

## [0.4.1] - 2026-11-05

### Changed

- The marketplace commands are on `@arkiv-network/sdk` 1.0.1, which
  sends every entity write with 25% over the gas estimate. With 1.0.0
  the bare estimate was the limit, and a write could run out of gas
  when the endpoint answered the estimate from a node one block
  behind the one the write landed on.
- The commands count through the SDK's query, the way the node's API
  documents counting, instead of calling the node's older count
  method directly, so a node without that method does not stop
  `status` and `post-offer`.

### Fixed

- The payout line says "none in the last six months" instead of
  "none yet" for a provider with no receipts: receipts expire after
  about six months, so a provider last paid longer ago has none on
  the chain.
- `preflight.sh` reports a port in use on its ports line, where it
  used a label of its own that the test gate did not recognise.

## [0.4.0] - 2026-10-30

The move to the rabdi testnet and its node line, arkiv-reth v1.0.0.
The marketplace commands of this release work on rabdi and no longer
on tiramisu, whose node has a different entity model, so tiramisu's
addresses are gone from `marketplace/addresses.json`.

- The marketplace commands are on `@arkiv-network/sdk` 1.0.0. A
  record's JSON payload is a `bytes` attribute named `payload`, an
  offer is written through a schema, and queries read pages of 100.
- `status.sh` no longer says NEEDS ATTENTION for a tunnel left from an
  ended agreement: it says NOT SERVING YET and names the next step. A
  stopped tunnel is a fault only when it is set up for the current
  agreement.
- The payout line says "in the last six months": receipts now expire
  with the chain's maximum lifetime, about 182 days.
- A request the node refuses is reported in one line with the node's
  words, and a hint to update, instead of the client library's whole
  error text (#26).
- The upstream drift check reads rabdi's `run-node.sh`.

Upgrade notes: rabdi is a new chain, so a node syncs it from the start.
Set `NETWORK=rabdi` in `.env`, then `git pull` and `./setup.sh
--refresh`, and accept the wipe when it asks. Once synced, `./status.sh` names the next
step: get test GLM for your provider key if it has none, post a new
offer, then `./marketplace.sh start-tunnel`. Your provider key stays
the same.

## [0.3.1] - 2026-10-29

- The marketplace addresses for rabdi (chain 7794095): the same load
  balancer and settle keys as on tiramisu. A node on rabdi joins the
  pool with this update and nothing else; a node on tiramisu is not
  affected.

## [0.3.0] - 2026-10-29

One status command that says whether the node serves the pool and
what to do next; the network chosen by name from the registry, now
public; the first sync from the network's snapshot, zstd included; a
preflight for the machine; the operator's script followed through
October (the store path, optimistic sync off, the CA bundles).

- The offer's `mem_gb` is the machine's memory as the kernel maps it,
  what `lsmem` sums, so a 16 GB machine posts 16 where it posted 15: the
  kernel's own total leaves out what the kernel keeps for itself.
- `status.sh` says whether the node serves the community pool, and
  what to do next when it does not. The verdict is SERVING (current,
  tunnel connected for your agreement), NOT SERVING YET (current; the
  line under it names the next step: the key, the faucet, the offer,
  the load balancer's acceptance, the tunnel), SYNCING, or NEEDS
  ATTENTION; READY is gone. Once a provider key exists the script
  shows the marketplace records under "pool" (your key and balance,
  the load balancer's terms, offer, agreement, tunnel, counts,
  payouts), so one command tells the whole story; `marketplace.sh
  status` now answers those facts as one line of JSON for it. `--json`
  gains `serving`, `next` and `pool.count` (#23).
- The execution client gets `ARKIV_STORE_PATH=/data/golemdb`, as the
  network operator's script sets it since 2026-10-27: the directory of
  the Arkiv store that newer client versions run inside the node, in
  the datadir volume beside reth's database. The current image ignores
  it; `./setup.sh` recreates the container with it.
- The beacon node runs with optimistic finalized sync off, as the
  network operator's script does since 2026-10-26: it hands every
  finalized block to the execution layer while it syncs, so the
  execution layer catches up after a long stop. `./setup.sh` recreates
  the consensus container with the flag.
- `marketplace.sh status` says when the tunnel is configured for an
  agreement that has ended, and what to do: post a new offer, then
  run `start-tunnel` again.
- `./preflight.sh` checks a machine before setup: the architecture,
  the commands the scripts use, the memory and disk Docker has, whether
  the disk is rotational, the clock, and the local ports. One line per
  check with what to fix; exit 1 when something blocks setup. `setup.sh`
  runs it on its first run and stops on a failure (`SKIP_PREFLIGHT=1`
  goes on anyway).
- `setup.sh` refuses a network whose `metadata.yaml` has a chain id
  that is not a number, or a name or base domain that is not a DNS
  name.
- The network is chosen by name: `NETWORK=tiramisu` in `.env`, and
  `setup.sh` clones the network operator's registry of networks (now
  public) into `db-chain-networks/` on the first run, finds the network's
  directory in it, and pulls it on `--refresh`. `NETWORK_DIR` stays as
  the way to point at an artifacts directory of your own; an existing
  `.env` keeps working as it is.
- The snapshot restore image upgrades its CA bundle past the base
  image's, as the network operator's script does since 2026-10-22, so
  a snapshot host whose certificate chain needs a newer root still
  downloads.
- The network operator restructured the artifacts repository on
  2026-10-22: the networks moved under `networks/<cluster>/<name>`
  (tiramisu is `networks/testnet/tiramisu`) and the history was
  rewritten. An existing clone cannot be pulled; reset it to the
  published branch (`git fetch && git reset --hard origin/main`) and
  set `NETWORK_DIR` in `.env` to the new path. The upstream drift
  check follows the new path; the script it checks is unchanged.
- `setup.sh` no longer warns about a changed upstream `run-node.sh`.
  The warning asked an operator to judge a diff that is this
  repository's to review; the check now runs in this repository's CI
  against the recorded reviewed version (`tests/upstream-drift.sh`).
- The snapshot restore decodes the compression the manifest names,
  zstd as well as gzip. The network's snapshots are zstd since
  2026-10-14, and a fresh install's restore failed on them with "tar:
  invalid magic" (#20). A manifest naming neither is refused before
  anything is fetched, as the network's own script does.
- `marketplace.sh status` says when the count was last written ("as
  of the last write, about 2 hours ago"), and, for a record still at
  the 0 it was opened with, that requests served since the last write
  are not in it yet.
- `marketplace.sh status` says first when the node is still syncing,
  since what it shows may be out of date, and `start-tunnel` with no
  agreement in view says the node may not see it yet rather than
  "post an offer".
- `status.sh` tells a syncing node from a ready one: its last line
  says READY, SYNCING, or NEEDS ATTENTION, and `--json` gains `ready`.
  A healthy sync is still no fault, so the exit code stays 0 while the
  node catches up.
- The tunnel token is readable by its owner alone: with the tunnel on,
  `setup.sh` narrows `.env` to 0600 and writes the rendered tunnel
  config as 0600. An existing deployment's next `./setup.sh` narrows
  both.
- The first sync restores the network's published snapshot (README,
  "First sync"): when both chain volumes are empty, `setup.sh` runs the
  restore in a small image of its own, every layer verified against the
  manifest, and asks before syncing from genesis when there is nothing
  to restore; `FROM_GENESIS=1` skips it. `status.sh` says which
  snapshot the node started from.
- A re-genesis that keeps `genesis.json` is detected: setup records the
  consensus genesis time beside the genesis hash, and either changing
  is a re-genesis. An existing deployment's first run records the time
  quietly.
- The re-genesis wipe removes the two chain volumes only; the
  monitor's data stays. `./setup.sh --wipe` runs the same wipe for a
  resync from scratch, and every hint that said `down -v` says that.
- `marketplace.sh status`: payouts made by an earlier settle key count,
  after a rotation of that key. The previous settle addresses ship in
  `marketplace/addresses.json` next to the current one; none for
  tiramisu today. `SETTLE_PREVIOUS_ADDRESSES` in `.env` overrides
  them.
- `setup.sh` rebuilds the marketplace commands' image. Before, an
  update left `marketplace.sh` running the old code until the image
  was removed.
- The marketplace commands' Node image moves to 22.23.4, the current
  security release. The commands reach only this node, over the
  compose network, so the CA bundle in the image plays no part; the
  bump is routine.

Upgrade notes: run `./setup.sh` after this update, even if nothing
else changed, so the marketplace commands run the new code. Update
your machine's own CA bundle too (`apt update && apt upgrade
ca-certificates` on Debian and Ubuntu).

## [0.2.1] - 2026-10-07

- README: the node images are public, so no registry login is needed
  before `./setup.sh`; and the tunnel token in `.env` and the rendered
  tunnel config admits a tunnel as this node, so those files are as
  private as the key.

## [0.2.0] - 2026-09-24

- `marketplace.sh`: joining the community RPC marketplace, one command
  per step, each run in a container from the stack (the `marketplace`
  profile, never started by `up`):
  - `create-key` makes the provider key as a standard encrypted
    keystore file in `secrets/`.
  - `post-offer` posts the node's specs as an offer to the load
    balancer, through the node itself, after checking every reason the
    offer would be skipped.
  - `status` shows the offer, the agreement, the counts and the payouts
    from the records, and whether the tunnel is set up for the current
    agreement.
  - `start-tunnel` signs the agreement id with the key, writes the
    tunnel settings into `.env` and starts the tunnel.

  The two addresses the records are trusted by, the load balancer's
  and the settle key's that writes the payout receipts, ship in
  `marketplace/addresses.json` per chain; `LB_ADDRESS` and
  `SETTLE_ADDRESS` in `.env` override them.
- The tunnel is admitted by the signed token, not by a shared
  password: `TUNNEL_AUTH_TOKEN` is gone, and `TUNNEL_SERVER_PORT`,
  `TUNNEL_AGREEMENT` and `TUNNEL_TOKEN` join the tunnel settings, all
  five written by `start-tunnel`.

Upgrade notes: a tunnel configured by hand with the shared token no
longer connects. Join through the marketplace (`create-key`,
`post-offer`, then `start-tunnel` once the offer is accepted); until
then, remove `tunnel` from `COMPOSE_PROFILES` so `./setup.sh` does not
stop on the missing settings.

## [0.1.1] - 2026-09-07

- The tunnel proxy name is derived from the assigned remote port. The
  fixed name let only the first connected node register; every later
  node was rejected with `proxy already exists`.
- The consensus healthcheck start period is a full day. A fresh sync
  outlasted the previous six hours and the container turned falsely
  unhealthy for the rest of it.
- The consensus image pin is read from the upstream network script,
  the same way as the execution pin, so it cannot drift. Setting
  `CL_IMAGE` in the environment or `.env` no longer overrides it.
- The monitor recipe's "Node current" keyword checks all three syncing
  flags, matching the health badge.

Upgrade notes: `./setup.sh` re-renders `frpc.toml` and recreates the
tunnel container with the new proxy name; if the tunnel is on, run it
even if nothing else changed.

## [0.1.0] - 2026-08-21

First release: compose stack with checksum-verified setup, status
script, tunnel and monitor profiles.

[Unreleased]: https://github.com/gumb0/arkiv-community-node/compare/v0.5.0...HEAD
[0.5.0]: https://github.com/gumb0/arkiv-community-node/compare/v0.4.1...v0.5.0
[0.4.1]: https://github.com/gumb0/arkiv-community-node/compare/v0.4.0...v0.4.1
[0.4.0]: https://github.com/gumb0/arkiv-community-node/compare/v0.3.1...v0.4.0
[0.3.1]: https://github.com/gumb0/arkiv-community-node/compare/v0.3.0...v0.3.1
[0.3.0]: https://github.com/gumb0/arkiv-community-node/compare/v0.2.1...v0.3.0
[0.2.1]: https://github.com/gumb0/arkiv-community-node/compare/v0.2.0...v0.2.1
[0.2.0]: https://github.com/gumb0/arkiv-community-node/compare/v0.1.1...v0.2.0
[0.1.1]: https://github.com/gumb0/arkiv-community-node/compare/v0.1.0...v0.1.1
[0.1.0]: https://github.com/gumb0/arkiv-community-node/releases/tag/v0.1.0
