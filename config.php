<?php
declare (strict_types = 1);

if (PHP_SAPI !== 'cli' && session_status() === PHP_SESSION_NONE) {
  session_start();
}

function load_env_file(string $path): array
{
  static $cache = null;
  if ($cache !== null) {
    return $cache;
  }

  $cache = [];
  if (! is_file($path)) {
    return $cache;
  }

  $lines = @file($path, FILE_IGNORE_NEW_LINES | FILE_SKIP_EMPTY_LINES);
  if ($lines === false) {
    return $cache;
  }

  foreach ($lines as $line) {
    $trimmed = trim($line);
    if ($trimmed === '' || str_starts_with($trimmed, '#')) {
      continue;
    }
    $pos = strpos($trimmed, '=');
    if ($pos === false) {
      continue;
    }
    $key = trim(substr($trimmed, 0, $pos));
    $val = trim(substr($trimmed, $pos + 1));
    $val = trim($val, " \t\n\r\0\x0B\"'");
    if ($key !== '') {
      $cache[$key] = $val;
    }
  }

  return $cache;
}

function env_value(string $key, string $default = ''): string
{
  $vars = load_env_file(__DIR__ . '/.env');
  if (array_key_exists($key, $vars) && $vars[$key] !== '') {
    return $vars[$key];
  }
  $sys = getenv($key);
  return ($sys !== false && $sys !== '') ? $sys : $default;
}

function get_aes_key(): string
{
  return env_value('AES_SECRET_KEY', '');
}

define('DB_HOST', env_value('DB_HOST', '127.0.0.1'));
define('DB_PORT', (int) env_value('DB_PORT', '3306'));
define('DB_NAME', env_value('DB_NAME', 'klinik_sehat'));
define('DB_USER', 'root');
define('DB_PASS', '');

mysqli_report(MYSQLI_REPORT_ERROR | MYSQLI_REPORT_STRICT);

$conn        = null;
$dbConnError = null;

try {
  $conn = mysqli_connect(DB_HOST, DB_USER, DB_PASS, DB_NAME, DB_PORT);
  mysqli_set_charset($conn, 'utf8mb4');
} catch (mysqli_sql_exception $e) {
  $dbConnError = $e->getMessage();
}
