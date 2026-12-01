<?php
require_once 'db.php';

$id = $_GET['id'] ?? '';

if ($id === '') {
    die('ID reservasi tidak ditemukan.');
}

$sql = "
    SELECT *
    FROM reservasi
    WHERE reservasi_id = :id
";

$stmt = $pdo->prepare($sql);
$stmt->execute([':id' => $id]);

$reservasi = $stmt->fetch(PDO::FETCH_ASSOC);

if (!$reservasi) {
    die('Data reservasi tidak ditemukan.');
}

$pesan = '';

if ($_SERVER['REQUEST_METHOD'] === 'POST') {

    $waktu_mulai = $_POST['waktu_mulai'] ?? '';
    $waktu_selesai = $_POST['waktu_selesai'] ?? '';
    $status = $_POST['status'] ?? '';

    $status_list = [
        'dikonfirmasi',
        'selesai',
        'dibatalkan'
    ];

    if ($waktu_mulai === '' || $waktu_selesai === '' || $status === '') {
        $pesan = 'Semua kolom wajib diisi.';

    } elseif (strtotime($waktu_selesai) <= strtotime($waktu_mulai)) {
        $pesan = 'Waktu selesai harus lebih besar dari waktu mulai.';

    } elseif (!in_array($status, $status_list, true)) {
        $pesan = 'Status reservasi tidak valid.';

    } else {
        $mulai_db = str_replace('T', ' ', $waktu_mulai);
        $selesai_db = str_replace('T', ' ', $waktu_selesai);

        try {
            $bentrok = false;

            if ($status !== 'dibatalkan') {
                $check_bentrok = $pdo->prepare("
                    SELECT reservasi_id
                    FROM reservasi
                    WHERE station_id = :station_id
                      AND no_point = :no_point
                      AND reservasi_id != :id
                      AND status != 'dibatalkan'
                      AND waktu_mulai < :waktu_selesai
                      AND waktu_selesai > :waktu_mulai
                    LIMIT 1
                ");

                $check_bentrok->execute([
                    ':station_id' => $reservasi['station_id'],
                    ':no_point' => $reservasi['no_point'],
                    ':id' => $id,
                    ':waktu_mulai' => $mulai_db,
                    ':waktu_selesai' => $selesai_db
                ]);

                $bentrok = (bool) $check_bentrok->fetch();
            }

            if ($bentrok) {
                $pesan = 'Gagal memperbarui reservasi! Jadwal tersebut sudah terisi oleh pengguna lain.';

            } else {
                $sql_update = "
                    UPDATE reservasi
                    SET
                        waktu_mulai = :waktu_mulai,
                        waktu_selesai = :waktu_selesai,
                        status = :status
                    WHERE reservasi_id = :id
                ";

                $stmt_update = $pdo->prepare($sql_update);

                $stmt_update->execute([
                    ':waktu_mulai' => $mulai_db,
                    ':waktu_selesai' => $selesai_db,
                    ':status' => $status,
                    ':id' => $id
                ]);

                header('Location: index.php?notif=edit_sukses');
                exit;
            }

        } catch (PDOException $e) {
            $pesan = 'Gagal memperbarui data reservasi.';
        }
    }
}

$val_mulai = $_POST['waktu_mulai'] ?? date('Y-m-d\TH:i', strtotime($reservasi['waktu_mulai']));
$val_selesai = $_POST['waktu_selesai'] ?? date('Y-m-d\TH:i', strtotime($reservasi['waktu_selesai']));
$val_status = $_POST['status'] ?? $reservasi['status'];
?>
<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Edit Reservasi - Charging Station IPB</title>
    <link rel="stylesheet" href="style.css">
</head>
<body>

    <div class="container">
        <div class="header-banner">
            <div>
                <h2>✏️ Edit Reservasi Charging Station</h2>
                <p>Perbarui jadwal waktu atau status pemesanan titik pengisian daya</p>
            </div>
            <a href="index.php" class="btn btn-secondary">← Kembali</a>
        </div>

        <div class="content-body">
            <?php if ($pesan !== ''): ?>
                <div style="background: #fef2f2; color: #b91c1c; border: 1px solid #fecaca; padding: 12px 16px; border-radius: 10px; margin-bottom: 20px; font-size: 0.9rem; font-weight: 500;">
                    ⚠️ <?= htmlspecialchars($pesan) ?>
                </div>
            <?php endif; ?>

            <form method="POST" action="">
                <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 14px; background: #f8fafc; padding: 16px; border-radius: 12px; border: 1px solid #e2e8f0;">
                    <div>
                        <label>ID Reservasi</label>
                        <input type="text" value="<?= htmlspecialchars($reservasi['reservasi_id']) ?>" readonly
                            style="background-color: #eef2f6; color: #64748b; cursor: not-allowed;">
                    </div>

                    <div>
                        <label>ID Pengguna</label>
                        <input type="text" value="<?= htmlspecialchars($reservasi['user_id']) ?>" readonly
                            style="background-color: #eef2f6; color: #64748b; cursor: not-allowed;">
                    </div>

                    <div>
                        <label>ID Station</label>
                        <input type="text" value="<?= htmlspecialchars($reservasi['station_id']) ?>" readonly
                            style="background-color: #eef2f6; color: #64748b; cursor: not-allowed;">
                    </div>

                    <div>
                        <label>Nomor Point</label>
                        <input type="text" value="Point <?= htmlspecialchars($reservasi['no_point']) ?>" readonly
                            style="background-color: #eef2f6; color: #64748b; cursor: not-allowed;">
                    </div>
                </div>

                <div>
                    <label for="waktu_mulai">Waktu Mulai</label>
                    <input type="datetime-local" id="waktu_mulai" name="waktu_mulai"
                        value="<?= htmlspecialchars($val_mulai) ?>" required>
                </div>

                <div>
                    <label for="waktu_selesai">Waktu Selesai</label>
                    <input type="datetime-local" id="waktu_selesai" name="waktu_selesai"
                        value="<?= htmlspecialchars($val_selesai) ?>" required>
                </div>

                <div>
                    <label for="status">Status Reservasi</label>
                    <select id="status" name="status" required>
                        <?php
                        $status_list = [
                            'dikonfirmasi',
                            'selesai',
                            'dibatalkan'
                        ];

                        foreach ($status_list as $status):
                        ?>
                            <option value="<?= $status ?>" <?= $val_status === $status ? 'selected' : '' ?>>
                                <?= ucfirst($status) ?>
                            </option>
                        <?php endforeach; ?>
                    </select>
                </div>

                <div style="display: flex; gap: 10px; margin-top: 8px;">
                    <button type="submit" class="btn btn-primary">Simpan Perubahan</button>
                    <a href="index.php" class="btn btn-secondary">Batal</a>
                </div>
            </form>
        </div>
    </div>

    <?php if ($pesan !== ''): ?>
    <script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>
    <script>
        Swal.fire({
            title: 'Perubahan Gagal!',
            text: <?= json_encode($pesan) ?>,
            icon: 'error',
            confirmButtonColor: '#0b3b70',
            confirmButtonText: 'Mengerti'
        });
    </script>
    <?php endif; ?>

</body>
</html>