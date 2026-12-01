<?php

$host = 'localhost';
$port = '5432';
$dbname = 'charging_station_db';
$username = 'postgres';
$password = 'ISI_PASSWORD_DATABASE';

try {
    $pdo = new PDO(
        "pgsql:host=$host;port=$port;dbname=$dbname",
        $username,
        $password
    );

    $pdo->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);

} catch (PDOException $e) {
    die("Koneksi database gagal: " . $e->getMessage());
}
?>