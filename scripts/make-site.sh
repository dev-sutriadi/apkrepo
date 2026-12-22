#!/bin/sh
# make-site.sh OUT SITE ALPINE_VER : susun folder statis untuk GitHub Pages.
set -eu
OUT=$1 SITE=$2 VER=$3
mkdir -p "$SITE/v$VER"
cp -r "$OUT/main" "$SITE/v$VER/"
cp keys/*.rsa.pub "$SITE/"
mkdir -p "$SITE/keys" && cp keys/*.rsa.pub "$SITE/keys/"
cp CNAME "$SITE/"
touch "$SITE/.nojekyll"
KEY=$(basename keys/*.rsa.pub)
{
	cat <<HTML
<!DOCTYPE html>
<html lang="id"><head><meta charset="utf-8"><title>apkrepo.sutriadi.com</title>
<style>body{font-family:sans-serif;max-width:46em;margin:2em auto;padding:0 1em}pre{background:#eee;padding:.6em;overflow:auto}</style>
</head><body>
<h1>apkrepo.sutriadi.com</h1>
<p>Repositori paket Alpine Linux $VER (armhf, Raspberry Pi 1) untuk aplikasi oldraspi.</p>
<pre>sudo wget -O /etc/apk/keys/$KEY https://apkrepo.sutriadi.com/$KEY
echo https://apkrepo.sutriadi.com/v$VER/main | sudo tee -a /etc/apk/repositories
sudo apk update
sudo apk add rfm rpad rsol rpv</pre>
<h2>Paket</h2><ul>
HTML
	for f in "$SITE/v$VER"/main/*/*.apk; do
		[ -e "$f" ] || continue
		r=${f#"$SITE"/}
		echo "<li><a href=\"$r\">$(basename "$f")</a></li>"
	done
	echo "</ul></body></html>"
} > "$SITE/index.html"
