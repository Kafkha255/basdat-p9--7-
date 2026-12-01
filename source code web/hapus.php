<?php
require_once 'db.php';

if ($_SERVER['REQUEST_METHOD'] === 'POST') {

    $reservasi_id = $_POST['reservasi_id'] ?? '';

    if ($reservasi_id === '') {
        die("ID reservasi tidak ditemukan.");
    }

    try {
        $sql = "DELETE FROM public.reservasi
                WHERE reservasi_id = :reservasi_id";

        $stmt = $pdo->prepare($sql);

        $stmt->execute([
            ':reservasi_id' => $reservasi_id
        ]);

        header("Location: index.php");
        exit;

    } catch (PDOException $e) {
        die("Gagal menghapus reservasi: " . $e->getMessage());
    }

} else {
    header("Location: index.php");
    exit;
}
?>
