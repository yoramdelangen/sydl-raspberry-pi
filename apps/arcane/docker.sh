#!/usr/bin/env bash
set -euo pipefail

init_arcane_key() {
	local secret_dir="/opt/arcane"
	local secret_file="$secret_dir/arcane_encryption_key"

	sudo mkdir -p "$secret_dir"
	chmod 700 "$secret_dir"

	if [[ -s "$secret_file" ]]; then
		echo "Arcane encryption key already exists; leaving it unchanged."
		return
	fi

	sudo chown yoram:yoram "$secret_dir"

	umask 077
	openssl rand -hex 32 > "$secret_file"
	chmod 600 "$secret_file"

	echo "Created Arcane encryption key at $secret_file"
}

init_arcane_key

docker compose up -d
