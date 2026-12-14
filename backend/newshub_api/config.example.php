
<?php
// Salin file ini menjadi config.php,
// lalu sesuaikan dengan database lokal.

const DB_HOST = '127.0.0.1';
const DB_PORT = '3306';
const DB_NAME = 'newshub_rbac';
const DB_USER = 'ISI_USERNAME_DATABASE';
const DB_PASS = 'ISI_PASSWORD_DATABASE';

function db(): PDO {
    static $pdo = null;

    if ($pdo === null) {
        $pdo = new PDO(
            'mysql:host=' . DB_HOST .
            ';port=' . DB_PORT .
            ';dbname=' . DB_NAME .
            ';charset=utf8mb4',
            DB_USER,
            DB_PASS,
            [
                PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
                PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
                PDO::ATTR_EMULATE_PREPARES => false,
            ]
        );
    }

    return $pdo;
}
