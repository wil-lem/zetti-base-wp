#!/bin/sh
set -eu
# This path is a separate volume. Never traverse client-controlled trees as root.
cd /usr/src/wordpress/wp-content/uploads
chown 33:1000 .
chmod 2775 .
setfacl -m d:u::rwx,d:u:33:rwx,d:g::rwx,d:g:1000:rwx,d:m::rwx,d:o::rx .
cd /usr/src/wordpress
exec "$@"
