# WordPress for Coolify

One GitHub repository, one Coolify Compose application per site. This package targets a single WordPress installation at the domain root. No site content or credentials belong in Git.

## Deploy

1. Push the contents of this folder to your repository root, including both ignore files. In Coolify create an application from the GitHub App and select Docker Compose.
2. Choose **one** Compose location. The files are complete alternatives.

   | Compose location | Database |
   | --- | --- |
   | /docker-compose.yml | Existing MariaDB. Create a separate schema and a user with privileges only on that schema. |
   | /docker-compose.local-db.yml | Dedicated MariaDB 11.4 with a 96 MiB InnoDB buffer pool and 30 connections. Actual RAM usage can exceed the pool size. |

3. Copy the settings from .env.example into Coolify. Set SITE_URL to the full HTTPS origin, without a trailing slash. Supply independent random WP_SECRET, REDIS_PASSWORD and FILES_PASSWORD values. Generate each separately with `openssl rand -hex 32`. Keep WP_SECRET stable. Set DB_NAME, DB_USER and DB_PASSWORD for this site. Local MariaDB also requires a unique DB_ROOT_PASSWORD. Its initialization variables apply to an empty database volume only.
4. For shared MariaDB use a private hostname reachable by both wordpress and phpmyadmin. DB_HOST is the hostname alone, DB_PORT defaults to 3306. For a database on the same Coolify destination, enable **Connect to Predefined Network** if needed and use its unique internal hostname. Check the resulting Redis DNS name as well. If Coolify renames it, set REDIS_HOST to the unique Redis hostname. Avoid a shared network across untrusted tenants. Never publish database or Redis ports.
5. Assign these HTTPS domains in Coolify. All three use internal HTTP port 80. No host ports are published.

   | Service | Example | Login |
   | --- | --- | --- |
   | wordpress | https://example.nl | WordPress account at /wp-admin |
   | files | https://files.example.nl | admin and FILES_PASSWORD |
   | phpmyadmin | https://db.example.nl | DB_USER and DB_PASSWORD |

6. Protect the management domains with an access proxy or IP allowlist before publishing. Leave the database domain unassigned when unused. Restrict the main domain to yourself until installation or import is complete. Deploy, visit /wp-admin/install.php for a fresh site and create the administrator. The health check tests Apache serving a static file, not database readiness.
7. Keep the FileBrowser admin account for yourself. Create a regular user scoped to the source root (wp-content) or a narrower directory such as /themes/my-child-theme. Give only necessary file permissions, no user administration or public sharing. The configured admin password is reapplied on restart.

## Ownership and updates

- The image serves the official WordPress source directly from /usr/src/wordpress. The upstream /var/www/html volume is unused. WORDPRESS_VERSION and PHP_VERSION select an official image tag, e.g. 7-php8.3-apache. The default 7 tracks a major line. Pin an available patch tag for reproducible builds. Rebuild with a fresh base image to pick up patches.
- Docker seeds the empty content volume from the image on first creation. FileBrowser runs as UID 1000 and can edit that volume. WordPress mounts it read-only. A separate nested uploads volume is writable by PHP (UID 33) and FileBrowser. Use local Docker volumes supporting POSIX ACLs. Default ACLs assist with new files. Imported files with restrictive modes may need permissions repaired. Apache disables PHP in uploads. Do not mount the entire webroot.
- WordPress core, wp-config.php and rewrite rules are managed in Git or the image. Apache ignores .htaccess. Plugin and theme installation, translation downloads, automatic updates and built-in file editors are disabled in wp-admin. Activation of installed plugins still works. Use FileBrowser to upload extracted plugin/theme directories. Plugins requiring other writable directories need explicit exceptions. Anyone who can edit executable PHP can access site data and runtime credentials. Never give such access to an untrusted user.
- Redis is disposable with a 64 MiB eviction budget. Fresh content is seeded with Redis Object Cache and its object-cache.php drop-in using Predis. Activate Redis Object Cache in Plugins for its dashboard. Keep the plugin and drop-in versions together. Changing the Dockerfile does not upgrade existing persistent plugins. Set DISABLE_REDIS=1 to bypass the bundled drop-in.
- Back up the database, content, uploads, filedata and environment secrets before upgrades. After changing core versions visit /wp-admin/upgrade.php if needed. WP-CLI is available in the WordPress container. Run site commands as www-data, e.g. `su -s /bin/sh www-data -c 'wp core version'`. Never run client PHP as root. An image rollback does not revert database changes.

## Existing site

Use an empty target schema. Match TABLE_PREFIX to the source. Import SQL via phpMyAdmin (128M upload limit, use a database client for large imports). Transfer the contents of wp-content into the FileBrowser root, uploading media inside the existing uploads mount. Merge directories without deleting the mount point. Skip old caches and conflicting cache drop-ins. Preserve the seeded redis-cache plugin and object-cache.php. Review any source wp-config.php constants and custom Apache rules separately. If the domain changes, use a serialization-aware URL migration. Verify logins, permalinks, media uploads and Redis before switching traffic.

## First smoke check

In the WordPress terminal run:

```sh
su -s /bin/sh www-data -c 'test ! -w wp-content && test ! -w wp-content/plugins && test -w wp-content/uploads && echo OK'
```

Upload a small image in WordPress and verify it appears in FileBrowser. Make a harmless text file in the theme directory via FileBrowser and confirm it survives a redeploy. Keep the same Coolify resource and named volumes.
