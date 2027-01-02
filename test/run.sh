#!/usr/bin/env bash
# Loads the packaged theme into SnappyMail 3.3.3 with a throwaway Dovecot; screenshots land in $WORK/shots.
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
export WORK=${WORK:-/tmp/snappymail-theme-aether-test}
DOCKER_UID=$(id -u) DOCKER_GID=$(id -g)
export DOCKER_UID DOCKER_GID
compose() { docker compose -f "$here/compose.yml" "$@"; }
cleanup() { compose down -v >/dev/null 2>&1 || true; rm -rf "$WORK/snappymail"; }
trap cleanup EXIT

mkdir -p "$WORK/snappymail" "$WORK/shots"
curl -sSfLo "$WORK/sm.tgz" https://github.com/the-djmaze/snappymail/releases/download/v3.3.3/snappymail-3.3.3.tar.gz
echo "fc94480050e3d8a4dea4911561444a09ca881f17a46e527fa75ff830217ab88d  $WORK/sm.tgz" | sha256sum -c --quiet
tar xzf "$WORK/sm.tgz" -C "$WORK/snappymail"
rm "$WORK/sm.tgz"

"$here/../scripts/package.sh" 0.0.0
# the file types snappy-plugin-manager accepts in a theme
if tar tzf "$here/../dist/snappymail-theme-aether-0.0.0.tgz" | grep -v '/$' |
	grep -vE '/(VERSION|REQUIRES|LICENSE|NOTICE|README)$|\.(css|less|png|jpe?g|gif|svg|webp|woff2?|ttf|md)$'; then
	echo "FAIL the archive has files the plugin manager refuses"
	exit 1
fi
mkdir -p "$WORK/snappymail/themes"
tar xzf "$here/../dist/snappymail-theme-aether-0.0.0.tgz" -C "$WORK/snappymail/themes"

compose up -d web dovecot
sleep 3
compose exec -T web curl -s -o /dev/null http://127.0.0.1:8000/
D="$WORK/snappymail/data/_data_/_default_"
cat > "$D/domains/default.json" <<'EOF'
{"IMAP":{"host":"dovecot","port":993,"type":1,"shortLogin":false,"sasl":["PLAIN","LOGIN"],"ssl":{"verify_peer":false,"verify_peer_name":false,"allow_self_signed":true}},
"SMTP":{"host":"dovecot","port":25,"type":0,"useAuth":false,"ssl":{"verify_peer":false}},
"Sieve":{"host":"dovecot","port":4190,"type":0,"enabled":false,"ssl":{"verify_peer":false}},"whiteList":""}
EOF
sed -i '/^\[webmail\]/,/^\[/{s/^theme = .*/theme = "Aether@custom"/}' "$D/configs/application.ini"

mail() {
	printf 'Date: Mon, 28 Dec 2026 %s:00 +0000\r\nFrom: %s\r\nTo: test@example.test\r\nSubject: %s\r\n\r\n%s\r\n' "$@" |
		compose exec -T dovecot doveadm save -u test@example.test -m INBOX
}
mail 08:15 'Anna Petrova <anna@example.test>' 'Draft of the January plan' 'Please look through it before Friday.'
mail 09:40 'Hosting <robot@example.test>' 'Nightly backup finished' 'All sites were saved.'
mail 10:05 'Boris <boris@example.test>' 'Re: invoice for December' 'Paid this morning, thank you.'
mail 11:30 'Design team <design@example.test>' 'New mockups are ready' 'Two variants of the front page are attached.'

for scheme in light dark; do
	timeout 120 docker compose -f "$here/compose.yml" run --rm -T browser "$scheme"
done
