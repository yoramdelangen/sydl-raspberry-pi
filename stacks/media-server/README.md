# Media server stack

Runs Stremio Server and a self-hosted Magnetio add-on on the Raspberry Pi.
Magnetio's scraper and Redis cache stay on the private Compose network.

## Deploy on the Raspberry Pi

```sh
cd stacks/media-server
cp .env.example .env
openssl rand -hex 32
openssl rand -hex 32
nano .env
```

Paste the first generated value into `REDIS_PASSWORD` and the second into
`METRICS_PASSWORD` in `.env`. Leave `ADDON_PUBLIC_URL` blank for now.

Create the data directories, set ownership for the current user, and start the
stack:

```sh
sudo mkdir -p /srv/mediaserver/stremio-server /srv/mediaserver/magnetio-redis
sudo chown -R "$USER":"$(id -gn)" /srv/mediaserver
docker compose up -d --build
```

Persistent data is stored in `/srv/mediaserver/stremio-server` and
`/srv/mediaserver/magnetio-redis`.

The same Compose file can run through Dockhand/Podman. Magnetio images build
from the pinned `v1.2.0` Git tag. First startup needs network access and can
take several minutes while images build.

## Connect Stremio

Use the official Stremio app or [Stremio Web](https://web.stremio.com) and
select the Stremio Server running on this Pi. Stremio Server listens on ports
`11470` (HTTP) and `12470` (HTTPS).

Magnetio is bound to the Pi's loopback interface on port `7000`. To make its
add-on endpoint reachable by Stremio over HTTPS, enable Funnel on the Pi:

```sh
sudo tailscale funnel --bg 7000
```

Tailscale prints a public `https://<machine>.<tailnet>.ts.net` URL. Funnel
requires MagicDNS, HTTPS certificates, and Funnel permission in your tailnet
policy. Follow any approval link printed by the command.

Set `ADDON_PUBLIC_URL` in `.env` to that exact HTTPS URL, then recreate the
Magnetio add-on:

```sh
docker compose up -d --force-recreate magnetio-addon
```

Open `https://<machine>.<tailnet>.ts.net` to configure Magnetio and install its
manifest in Stremio.

Install one Simkl tracking add-on in Stremio and sign in to Simkl. Stremio
syncs installed add-ons through your Stremio account.

## Notes

- Keep Stremio Server ports `11470` and `12470` off the public internet. Use
  your private LAN or Tailscale for playback.
- Funnel makes Magnetio's port `7000` publicly reachable without authentication.
  Anyone who knows its URL can use the add-on and consume Pi resources.
- Magnetio's configuration URL can contain debrid API keys. Treat that URL
  as a secret.
- Magnetio's TMDB “more like this” suggestions are not personalized from
  Simkl watch history.
- The stack does not include Jellyfin or a personal media library bridge.
- Magnetio's direct torrent sources expose the Pi's network connection to
  torrent peers. Use sources only when you have the right to access them.
- Magnetio's background prewarm is disabled to keep idle CPU and network use
  lower on a Raspberry Pi.
- A Pi with 4 GB RAM or more is recommended. Transcoding is not included;
  prefer direct-play-compatible video.
