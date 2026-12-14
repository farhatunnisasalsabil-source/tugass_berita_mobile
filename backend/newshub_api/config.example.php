
<?php

function db(): PDO
{
    $host = '127.0.0.1';
    $dbname = 'newshub_rbac';
    $username = 'ISI_USERNAME_DATABASE';
    $password = 'ISI_PASSWORD_DATABASE';

    return new PDO(
        "mysql:host=$host;dbname=$dbname;charset=utf8mb4",
        $username,
        $password,
        [
            PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
            PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC
        ]
    );
}
