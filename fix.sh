
#!/usr/bin/env bash
# fix.sh - puts every file and folder of /srv/clippy back to a safe state.
# Run it with:  sudo ./fix.sh        (you can run it as many times as you like)
#
# How to fill it in:
#   - Each block below is one row of the table in Round 2 of the lab.
#   - The first block (config/) is done for you as an example. Read it, then do the others the same way.
#   - Three commands are all you need:
#       chown OWNER:GROUP PATH     changes who owns it (the owner) and which group it belongs to
#       chmod MODE PATH            changes what owner, group and others may do (for example 750)
#       chmod -R / chown -R        the same, for a folder AND everything inside it (use with care)
#   - After each block, run  sudo ./fix.sh  and then  sudo ./verify.sh  to see which checks turned green.

set -eu             # stop at the first error, instead of carrying on and making things worse
B=/srv/clippy       # a short name for the folder, so the lines below stay readable
chmod u-s,g-s "$B"
# remove any setuid or setgid bits from the top folder, so we can start fresh
# --- Example (done for you): config/ holds the secrets -----------------------------
# Goal: the app (group clippy) can read the secrets, nobody else can, only root can change them.
chown root:clippy "$B/config" "$B/config/app.env"   # owner root, group clippy
chmod  750 "$B/config"                               # folder: root rwx, clippy r-x (can enter), others nothing
chmod  640 "$B/config/app.env"                       # file:   root rw-, clippy r-- (can read), others nothing

# --- 1. The top of the tree: /srv/clippy itself and deploy-error.log ------------------
# Goal: only root can change /srv/clippy. The error log belongs to root, group devs, and others cannot read it.
# TODO
chown root:root $B
chmod  755 $B

chown root:devs $B/deploy-error.log
chmod 640 $B/deploy-error.log


# --- 2. app/ (the code) ---------------------------------------------------------------
# Goal: root owns all of it. Everyone can walk through the folders (so deploy can reach v1).
#       The app (group clippy) can READ main.py but cannot change it.
# TODO
chown root:root $B/app $B/app/releases $B/app/releases/v1 $B/app/releases/v1/main.py
chmod  755 $B/app $B/app/releases $B/app/releases/v1

chown root:clippy $B/app/releases/v1/main.py
chmod 644 $B/app/releases/v1/main.py


# --- 3. logs/ -------------------------------------------------------------------------
# Goal: owner clippy, group devs, mode 2775 (the 2 is the SGID bit: new files get the group devs).
#       Every file already inside logs/ (app.log, and any test files you create) must be clippy:devs with mode 664.
# TODO

chown clippy:devs $B/logs
chmod 2775 $B/logs

chown clippy:devs $B/logs/*
chmod 664 $B/logs/*


# --- 4. scripts/ and scripts/deploy.sh -------------------------------------------------
# Goal: owner root, group devs. Developers can run deploy.sh, only root can change it, others nothing.
# TODO

chown root:devs $B/scripts $B/scripts/deploy.sh
chmod  750 $B/scripts
chmod  750 $B/scripts/deploy.sh

# --- 5. keys/ and keys/deploy_key ------------------------------------------------------
# Goal: owner deploy, group deploy. Only deploy can even look inside keys/. The key file is 600.
# TODO
chown deploy:deploy $B/keys/deploy_key
chmod 600 $B/keys/deploy_key

# --- 6. data/ --------------------------------------------------------------------------
# Goal: owner clippy, group clippy. Only the app can use it.
# TODO

chown clippy:clippy $B/data
chmod 700 $B/data

# --- 7. backups/ and backups/dump ------------------------------------------------------
# Goal: owner root, group root. dump must NOT be setuid any more (no 4 in front of its mode). dump é uma pasta

# TODO
chown root:root "$B/backups" "$B/backups/dump"
chmod 750 "$B/backups"
chmod 755 "$B/backups/dump"




echo "fix.sh finished. Now run: sudo ./verify.sh"
