#!/usr/bin/env bash
# remote-provision.sh — runs INSIDE the guest (invoked by provision.sh
# over SSH as ctfbuilder, with sudo). Native build: real nginx, vsftpd,
# openssh-server, no Docker anywhere. Idempotent.
#
# Flags are STATIC (same convention as The Forgotten Administrator's
# own VM): derived once from a fixed release secret at provisioning
# time, baked into this image. Not per-deployment-secret like a Docker
# build would be -- this IS the shipped artifact.
set -euo pipefail

: "${RELEASE_SECRET:?RELEASE_SECRET must be passed in (never hardcode it here -- this script is public)}"
JMILLER_PASSWORD="superman1"   # intentionally weak, present in common wordlists

flag() {
    python3 -c "
import hmac, hashlib
secret = '$RELEASE_SECRET'
d = hmac.new(secret.encode(), f'noob-orientation-server:$1'.encode(), hashlib.sha256).hexdigest()
print(f'HLC{{{d[:10]}}}')
"
}

echo "== Laying out web content (nginx) =="
sudo mkdir -p /var/www/html/welcome /var/www/html/admin /var/www/html/files
sudo tee /var/www/html/style.css >/dev/null <<'EOF'
:root {
  --bg: #f3f4f6;
  --surface: #ffffff;
  --border: #d7dbe0;
  --text: #1f2733;
  --text-muted: #5b6472;
  --brand: #3b4f63;
  --brand-dark: #2a3847;
  --ok-bg: #e6f4ea; --ok-fg: #1e7a46;
  --warn-bg: #fdf3dc; --warn-fg: #8a6100;
  --err-bg: #fbe8e7; --err-fg: #a32f27;
  --radius: 6px;
}
* { box-sizing: border-box; }
body {
  margin: 0;
  background: var(--bg);
  color: var(--text);
  font-family: system-ui, -apple-system, "Segoe UI", Helvetica, Arial, sans-serif;
  font-size: 14px;
  line-height: 1.55;
}
a { color: var(--brand); text-decoration: none; }
a:hover { text-decoration: underline; }
header.site-header { background: var(--brand); color: #fff; padding: 14px 24px; }
header.site-header .header-inner { max-width: 880px; margin: 0 auto; display: flex; align-items: center; gap: 10px; }
header.site-header .brand { font-weight: 700; font-size: 16px; color: #fff; letter-spacing: 0.2px; }
header.site-header .brand::before {
  content: ""; display: inline-block; width: 18px; height: 18px; margin-right: 8px;
  border-radius: 4px; background: linear-gradient(135deg, #ffffff88, #ffffff22); vertical-align: -3px;
}
header.site-header .tag { font-size: 12px; color: #d8e1ea; margin-left: auto; }
main { max-width: 880px; margin: 32px auto; padding: 0 24px; }
h1 { font-size: 22px; margin: 0 0 6px; }
h2 { font-size: 15px; margin: 24px 0 8px; }
.meta { color: var(--text-muted); margin: 0 0 18px; }
.card { background: var(--surface); border: 1px solid var(--border); border-radius: var(--radius); padding: 16px 20px; margin-bottom: 16px; }
table.ops-table { width: 100%; border-collapse: collapse; background: var(--surface); border: 1px solid var(--border); border-radius: var(--radius); overflow: hidden; }
table.ops-table th, table.ops-table td { text-align: left; padding: 10px 14px; border-bottom: 1px solid var(--border); font-size: 13px; }
table.ops-table th { color: var(--text-muted); font-weight: 600; background: #eef0f3; }
table.ops-table tr:last-child td { border-bottom: none; }
.pill { display: inline-block; padding: 2px 10px; border-radius: 999px; font-size: 12px; font-weight: 600; }
.pill-ok { background: var(--ok-bg); color: var(--ok-fg); }
.pill-warn { background: var(--warn-bg); color: var(--warn-fg); }
.pill-err { background: var(--err-bg); color: var(--err-fg); }
code { background: #eceff2; border-radius: 4px; padding: 2px 6px; font-family: ui-monospace, SFMono-Regular, Menlo, Consolas, monospace; font-size: 12.5px; }
pre { background: #eceff2; border: 1px solid var(--border); border-radius: var(--radius); padding: 12px 14px; overflow-x: auto; white-space: pre-wrap; word-break: break-word; font-family: ui-monospace, SFMono-Regular, Menlo, Consolas, monospace; font-size: 12.5px; }
ul.file-list, ul.link-list { list-style: none; margin: 0; padding: 0; }
ul.file-list li, ul.link-list li { display: flex; justify-content: space-between; align-items: center; padding: 10px 0; border-bottom: 1px solid var(--border); gap: 16px; }
ul.file-list li:last-child, ul.link-list li:last-child { border-bottom: none; }
.desc { color: var(--text-muted); font-size: 13px; text-align: right; }
.file-list a { font-family: ui-monospace, SFMono-Regular, Menlo, Consolas, monospace; font-size: 13px; white-space: nowrap; }

/* Noob-tier-specific: this box is in-story the least finished one, so
   its chrome leans into that rather than hiding it. */
.under-construction {
  background: repeating-linear-gradient(45deg, #fdf3dc, #fdf3dc 10px, #fcecc4 10px, #fcecc4 20px);
  border: 1px dashed var(--warn-fg);
  color: var(--warn-fg);
  font-weight: 600;
  font-size: 12.5px;
  padding: 8px 14px;
  border-radius: var(--radius);
  margin-bottom: 16px;
}
EOF

sudo tee /var/www/html/index.html >/dev/null <<EOF
<!DOCTYPE html>
<html>
<head>
<meta charset="utf-8">
<title>Halcyon Dynamics — Contractor Orientation</title>
<link rel="stylesheet" href="/style.css">
</head>
<body>
<header class="site-header">
  <div class="header-inner">
    <span class="brand">Halcyon Dynamics</span>
    <span class="tag">Contractor Orientation</span>
  </div>
</header>
<main>
<!-- jmiller, if you lock yourself out again, the flag below is just so IT can
     confirm you reached this page during setup. It's not the interesting one. -->
<!-- $(flag 1) -->
<div class="under-construction">Under construction — ticket IT-4417 open</div>
<h1>Welcome to Halcyon Dynamics</h1>
<p class="meta">Temporary onboarding server for new contractors</p>
<div class="card">
<p>This is the temporary onboarding server for new contractors. IT has not
finished locking this down yet — ticket IT-4417 is still open. Please check
back once the portal is finalized.</p>
<p>In the meantime, see the <a href="/files/">shared files</a> directory for
your starter materials, or ask your sponsor for the badge office link.</p>
</div>
</main>
</body>
</html>
EOF

sudo tee /var/www/html/robots.txt >/dev/null <<'EOF'
User-agent: *
Disallow: /welcome/
Disallow: /admin/
EOF

sudo tee /var/www/html/welcome/index.html >/dev/null <<EOF
<!DOCTYPE html>
<html>
<head>
<meta charset="utf-8">
<title>Welcome Packet</title>
<link rel="stylesheet" href="/style.css">
</head>
<body>
<header class="site-header">
  <div class="header-inner">
    <span class="brand">Halcyon Dynamics</span>
    <span class="tag">Welcome Packet</span>
  </div>
</header>
<main>
<div class="under-construction">Draft — not linked publicly on purpose</div>
<h1>Welcome Packet (Draft)</h1>
<div class="card">
<p>Nobody has disabled directory listing or linked this page anywhere public
on purpose — it's just not finished. Congratulations on checking robots.txt
like Priya always said you should.</p>
<p><code>$(flag 2)</code></p>
<p>Your starter materials are in <a href="/files/">/files/</a>. Good luck —
some of it is more organized than the rest.</p>
</div>
</main>
</body>
</html>
EOF

sudo tee /var/www/html/admin/index.html >/dev/null <<'EOF'
<!DOCTYPE html>
<html>
<head>
<meta charset="utf-8">
<title>Staff Login</title>
<link rel="stylesheet" href="/style.css">
</head>
<body>
<header class="site-header">
  <div class="header-inner">
    <span class="brand">Halcyon Dynamics</span>
    <span class="tag">Staff Portal</span>
  </div>
</header>
<main>
<div class="card">
<h2>Halcyon Staff Portal</h2>
<form onsubmit="document.getElementById('r').innerText='Access denied. This incident has been logged. — IT Security'; return false;">
  <input type="text" placeholder="username"><br><br>
  <input type="password" placeholder="password"><br><br>
  <button type="submit">Log in</button>
</form>
<p id="r"></p>
<p class="meta"><small>This panel has no backend. It never granted access to anyone,
including Priya. There is nothing behind it to find.</small></p>
</div>
</main>
</body>
</html>
EOF

sudo tee /var/www/html/files/index.html >/dev/null <<'EOF'
<!DOCTYPE html>
<html>
<head>
<meta charset="utf-8">
<title>Shared Files</title>
<link rel="stylesheet" href="/style.css">
</head>
<body>
<header class="site-header">
  <div class="header-inner">
    <span class="brand">Halcyon Dynamics</span>
    <span class="tag">Shared Files</span>
  </div>
</header>
<main>
<h1>Starter Materials</h1>
<p class="meta">Dropped here by your sponsor ahead of day one</p>
<ul class="file-list">
<li><a href="notes.txt">notes.txt</a><span class="desc">sponsor's handoff notes</span></li>
<li><a href="badge-memo.txt">badge-memo.txt</a><span class="desc">badge office memo</span></li>
<li><a href="secrets.zip">secrets.zip</a><span class="desc">"do not open before day 2" (zip is password-protected; the badge memo next to it explains how badge PINs at this site are chosen)</span></li>
<li><a href="password_audit.txt">password_audit.txt</a><span class="desc">leftover from an old audit; looks like it has a hash and a username in it</span></li>
<li><a href="flag_fake.txt">flag_fake.txt</a><span class="desc">ignore this one</span></li>
</ul>
</main>
</body>
</html>
EOF

sudo tee /var/www/html/files/flag_fake.txt >/dev/null <<'EOF'
Not this one. Keep numbering, the way I taught you. — P.O.R.
EOF

sudo tee /var/www/html/files/badge-memo.txt >/dev/null <<'EOF'
MEMO — Badge Office
To: All site coordinators
Re: Temporary badge PINs

Until the new system is live, temporary badge PINs for this site are set to
the year this building opened: a 4-digit year. Nothing clever, we know. Tell
new contractors not to reuse it anywhere important.

(Building opened 1973 — see the plaque in the lobby if you forget.)
EOF

NOTES_B64=$(flag 4 | base64 -w0)
sudo tee /var/www/html/files/notes.txt >/dev/null <<EOF
Hey — sponsor here. Sorry for the mess, IT hasn't cleaned this box up yet.

Couple things before your first day:
- The line below looks like gibberish, it's just base64. Decode it.
- cipher.txt in this same folder isn't base64, it's the classic rotate-by-13
  trick people call ROT13. Same alphabet, just walked forward.
- Don't bother with the admin panel link anywhere on this site. It's never
  worked, not even for Priya.

$NOTES_B64
EOF

python3 -c "
import codecs
print(codecs.encode('$(flag 5)', 'rot_13'))
" | sudo tee /var/www/html/files/cipher.txt >/dev/null

echo "== Password-protected zip (flag 6) =="
WORKDIR=$(mktemp -d)
flag 6 > "$WORKDIR/flag6.txt"
( cd "$WORKDIR" && zip --password 1973 -q secrets.zip flag6.txt )
sudo mv "$WORKDIR/secrets.zip" /var/www/html/files/secrets.zip
rm -rf "$WORKDIR"

echo "== MD5 hash to crack -> openssl-encrypted handoff (flag 7) =="
PW_MD5=$(printf '%s' "$JMILLER_PASSWORD" | md5sum | cut -d' ' -f1)
sudo tee /var/www/html/files/password_audit.txt >/dev/null <<EOF
Internal note — leftover from last quarter's password audit. The account
below should have been reset after the audit; it looks like IT forgot to do
it. handoff.enc in this folder was locked with that account's password as
the openssl key, same convention we always use (aes-256-cbc, pbkdf2).

user: jmiller
md5:  $PW_MD5
EOF
WORKDIR2=$(mktemp -d)
flag 7 > "$WORKDIR2/flag7.txt"
openssl enc -aes-256-cbc -pbkdf2 -salt -k "$JMILLER_PASSWORD" \
    -in "$WORKDIR2/flag7.txt" -out "$WORKDIR2/handoff.enc"
sudo mv "$WORKDIR2/handoff.enc" /var/www/html/files/handoff.enc
rm -rf "$WORKDIR2"

echo "== Honeypots (web) =="
sudo tee /var/www/html/robots.txt >/dev/null <<'EOF'
User-agent: *
Disallow: /welcome/
Disallow: /admin/
EOF

sudo chown -R www-data:www-data /var/www/html
sudo find /var/www/html -type f -exec chmod 644 {} +
sudo find /var/www/html -type d -exec chmod 755 {} +

echo "== Anonymous FTP content (vsftpd) =="
sudo mkdir -p /srv/ftp
sudo tee /srv/ftp/README.txt >/dev/null <<'EOF'
Anonymous FTP — temporary drop for new contractors while the portal is
being finished. Don't put anything here you wouldn't want IT to see.
EOF
flag 3 | sudo tee /srv/ftp/flag3.txt >/dev/null
sudo tee /srv/ftp/old_creds.txt >/dev/null <<'EOF'
from: helpdesk
these were rotated out last year, don't bother trying them anywhere —
admin / Password123!
guest / guest
jmiller / Welcome2024

(if any of these still worked we'd have bigger problems than a CTF box)
EOF
sudo chown root:root /srv/ftp
sudo chmod 755 /srv/ftp
sudo find /srv/ftp -type f -exec chmod 644 {} +

sudo tee /etc/vsftpd.conf >/dev/null <<'EOF'
listen=YES
listen_ipv6=NO
anonymous_enable=YES
local_enable=NO
write_enable=NO
anon_root=/srv/ftp
anon_mkdir_write_enable=NO
anon_upload_enable=NO
no_anon_password=YES
hide_ids=YES
pasv_enable=YES
pasv_min_port=20000
pasv_max_port=20010
seccomp_sandbox=NO
EOF
sudo systemctl restart vsftpd
sudo systemctl enable vsftpd

echo "== jmiller account (flags 8, 9) =="
sudo id -u jmiller >/dev/null 2>&1 || sudo useradd -m -s /bin/bash jmiller
echo "jmiller:$JMILLER_PASSWORD" | sudo chpasswd
flag 8 | sudo -u jmiller tee /home/jmiller/flag8.txt >/dev/null
sudo -u jmiller mkdir -p /home/jmiller/.config
flag 9 | sudo -u jmiller tee /home/jmiller/.config/.flag9 >/dev/null
sudo tee /home/jmiller/.bash_history >/dev/null <<'EOF'
ls -la
cat flag8.txt
whoami
id
sudo -l
EOF
sudo chown -R jmiller:jmiller /home/jmiller
sudo chmod 600 /home/jmiller/.bash_history

echo "== Enabling SSH password auth for jmiller only (everyone else stays key-only) =="
sudo tee /etc/ssh/sshd_config.d/90-jmiller-password-auth.conf >/dev/null <<'EOF'
Match User jmiller
    PasswordAuthentication yes
EOF
sudo chmod 644 /etc/ssh/sshd_config.d/90-jmiller-password-auth.conf
sudo sshd -t
# Ubuntu's openssh-server here is socket-activated (ssh.socket) -- each
# new connection forks a fresh sshd that re-reads sshd_config, so no
# reload is actually required; `systemctl reload ssh` can report "not
# active" under socket activation even though it's working fine.
sudo systemctl reload ssh 2>/dev/null || true

echo "== Sudo misconfiguration -> root (flag 10) =="
echo "jmiller ALL=(root) NOPASSWD: /usr/bin/python3" | sudo tee /etc/sudoers.d/jmiller >/dev/null
sudo chmod 440 /etc/sudoers.d/jmiller
flag 10 | sudo tee /root/flag10.txt >/dev/null
sudo chmod 600 /root/flag10.txt

echo "== Restarting services =="
sudo systemctl restart nginx
sudo systemctl enable nginx

# `systemctl restart ssh` on this image can leave the PREVIOUS run's
# standalone sshd listener process orphaned instead of killed, so two
# listeners end up racing on port 22 -- whichever accepts a given
# connection "wins", meaning roughly half of all SSH attempts can be
# served by a stale listener running an OLD sshd_config (e.g. missing
# a Match User override added since). Hit this exact bug (intermittent
# "Permission denied" for a Match-gated account) while building this
# box -- kill any stray listeners explicitly before restarting.
sudo pkill -9 -f 'sshd: /usr/sbin/sshd -D \[listener\]' 2>/dev/null || true
sleep 1
sudo systemctl restart ssh
sudo systemctl enable ssh

echo "Done."
