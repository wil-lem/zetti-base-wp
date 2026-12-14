<?php
define('DB_NAME', getenv('DB_NAME'));
define('DB_USER', getenv('DB_USER'));
define('DB_PASSWORD', getenv('DB_PASSWORD'));
define('DB_HOST', getenv('DB_HOST') . ':' . getenv('DB_PORT'));
define('DB_CHARSET', 'utf8mb4');
define('DB_COLLATE', '');
$table_prefix = getenv('TABLE_PREFIX') ?: 'wp_';
foreach (['AUTH','SECURE_AUTH','LOGGED_IN','NONCE'] as $type) {
    foreach (['_KEY','_SALT'] as $suffix) {
        define($type.$suffix, hash_hmac('sha512', $type.$suffix, getenv('WP_SECRET')));
    }
}
define('WP_HOME', rtrim(getenv('SITE_URL'), '/'));
define('WP_SITEURL', WP_HOME);
if (str_starts_with(WP_HOME, 'https://')) {
    $_SERVER['HTTPS'] = 'on';
}
define('DISALLOW_FILE_MODS', true);
define('WP_AUTO_UPDATE_CORE', false);
define('WP_REDIS_HOST', getenv('REDIS_HOST') ?: 'redis');
define('WP_REDIS_CLIENT', 'predis');
define('WP_REDIS_PASSWORD', getenv('REDIS_PASSWORD'));
define('WP_REDIS_PREFIX', hash('sha256', WP_HOME) . ':');
define('WP_REDIS_DISABLED', getenv('DISABLE_REDIS') === '1');
define('WP_DEBUG', false);
if (!defined('ABSPATH')) define('ABSPATH', __DIR__ . '/');
require_once ABSPATH . 'wp-settings.php';
