ARG WORDPRESS_VERSION=7
ARG PHP_VERSION=8.3
FROM wordpress:${WORDPRESS_VERSION}-php${PHP_VERSION}-apache
COPY --from=wordpress:cli /usr/local/bin/wp /usr/local/bin/wp
WORKDIR /usr/src/wordpress
ARG REDIS_PLUGIN_VERSION=2.7.0
RUN set -eux; \
    apt-get update; apt-get install -y --no-install-recommends acl unzip; rm -rf /var/lib/apt/lists/*; \
    curl -fsSL "https://downloads.wordpress.org/plugin/redis-cache.${REDIS_PLUGIN_VERSION}.zip" -o /tmp/cache.zip; \
    unzip -q /tmp/cache.zip -d wp-content/plugins; rm /tmp/cache.zip; \
    cp wp-content/plugins/redis-cache/includes/object-cache.php wp-content/object-cache.php; \
    mkdir -p wp-content/uploads; \
    chown -R root:root .; chmod -R go-w .; chown -R 1000:1000 wp-content; \
    sed -i 's|/var/www/html|/usr/src/wordpress|g' /etc/apache2/sites-available/000-default.conf; \
    a2enmod rewrite
COPY site.conf /etc/apache2/conf-enabled/zz-site.conf
COPY wp-config.php ./
COPY start.sh /usr/local/bin/start-site
ENTRYPOINT ["sh", "/usr/local/bin/start-site"]
CMD ["apache2-foreground"]
