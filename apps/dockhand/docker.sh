PORT=3031

V_DATA=/srv/dockhand
# V_DATA=./dockhand
# DOMAIN=vault.sydl.nl

docker run -d \
  --name dockhand \
  --network host \
  --dns 100.100.100.100 \
  -p "$PORT:3000" \
  -v /var/run/docker.sock:/var/run/docker.sock:Z \
  -v "$V_DATA:/opt/dockhand" \
  -e DATA_DIR=/opt/dockhand \
  fnsys/dockhand:latest

# sudo tailscale serve --bg --tcp "$PORT" "tcp://dockhand:$PORT"
