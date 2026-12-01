<?php
require_once 'db.php';

$sql_pengguna = "
    SELECT user_id, nama
    FROM pengguna
    WHERE status_aktif = 1
    ORDER BY nama
";

$stmt_pengguna = $pdo->query($sql_pengguna);
$pengguna = $stmt_pengguna->fetchAll(PDO::FETCH_ASSOC);

$sql_point = "
    SELECT
        cp.station_id,
        cp.no_point,
        cs.nama_station
    FROM charging_point cp
    JOIN charging_station cs
        ON cp.station_id = cs.station_id
    WHERE cp.status = 'tersedia'
      AND cs.status = 'aktif'
    ORDER BY cs.nama_station, cp.no_point
";

$stmt_point = $pdo->query($sql_point);
$points = $stmt_point->fetchAll(PDO::FETCH_ASSOC);

$pesan = '';

if ($_SERVER['REQUEST_METHOD'] === 'POST') {

    $reservasi_id = trim($_POST['reservasi_id'] ?? '');
    $user_id = $_POST['user_id'] ?? '';
    $charging_point = $_POST['charging_point'] ?? '';
    $waktu_mulai = $_POST['waktu_mulai'] ?? '';
    $waktu_selesai = $_POST['waktu_selesai'] ?? '';

    if (
        $reservasi_id === '' ||
        $user_id === '' ||
        $charging_point === '' ||
        $waktu_mulai === '' ||
        $waktu_selesai === ''
    ) {
        $pesan = 'Semua kolom wajib diisi.';

    } elseif (strtotime($waktu_selesai) <= strtotime($waktu_mulai)) {
        $pesan = 'Waktu selesai harus lebih besar dari waktu mulai.';

    } else {
        $point_data = explode('|', $charging_point);

        if (count($point_data) !== 2) {
            $pesan = 'Charging point tidak valid.';

        } else {
            $station_id = $point_data[0];
            $no_point = (int) $point_data[1];
            $mulai_db = str_replace('T', ' ', $waktu_mulai);
            $selesai_db = str_replace('T', ' ', $waktu_selesai);

            try {
                $check_user = $pdo->prepare("
                    SELECT user_id
                    FROM pengguna
                    WHERE user_id = :user_id
                      AND status_aktif = 1
                ");

                $check_user->execute([
                    ':user_id' => $user_id
                ]);

                $check_point = $pdo->prepare("
                    SELECT cp.station_id
                    FROM charging_point cp
                    JOIN charging_station cs
                        ON cp.station_id = cs.station_id
                    WHERE cp.station_id = :station_id
                      AND cp.no_point = :no_point
                      AND cp.status = 'tersedia'
                      AND cs.status = 'aktif'
                ");

                $check_point->execute([
                    ':station_id' => $station_id,
                    ':no_point' => $no_point
                ]);

                $check_bentrok = $pdo->prepare("
                    SELECT reservasi_id
                    FROM reservasi
                    WHERE station_id = :station_id
                      AND no_point = :no_point
                      AND status != 'dibatalkan'
                      AND waktu_mulai < :waktu_selesai
                      AND waktu_selesai > :waktu_mulai
                    LIMIT 1
                ");

                $check_bentrok->execute([
                    ':station_id' => $station_id,
                    ':no_point' => $no_point,
                    ':waktu_mulai' => $mulai_db,
                    ':waktu_selesai' => $selesai_db
                ]);

                if (!$check_user->fetch()) {
                    $pesan = 'Pengguna tidak ditemukan atau tidak aktif.';

                } elseif (!$check_point->fetch()) {
                    $pesan = 'Charging point tidak tersedia.';

                } elseif ($check_bentrok->fetch()) {
                    $pesan = 'Gagal menambah reservasi! Jadwal tersebut sudah terisi oleh pengguna lain.';

                } else {
                    $sql_insert = "
                        INSERT INTO reservasi (
                            reservasi_id,
                            user_id,
                            station_id,
                            no_point,
                            waktu_mulai,
                            waktu_selesai,
                            status
                        )
                        VALUES (
                            :reservasi_id,
                            :user_id,
                            :station_id,
                            :no_point,
                            :waktu_mulai,
                            :waktu_selesai,
                            'dikonfirmasi'
                        )
                    ";

                    $stmt_insert = $pdo->prepare($sql_insert);

                    $stmt_insert->execute([
                        ':reservasi_id' => $reservasi_id,
                        ':user_id' => $user_id,
                        ':station_id' => $station_id,
                        ':no_point' => $no_point,
                        ':waktu_mulai' => $mulai_db,
                        ':waktu_selesai' => $selesai_db
                    ]);

                    header('Location: index.php?notif=tambah_sukses');
                    exit;
                }

            } catch (PDOException $e) {
                if ($e->getCode() === '23505') {
                    $pesan = 'ID reservasi sudah digunakan.';
                } else {
                    $pesan = 'Terjadi kesalahan saat menyimpan data.';
                }
            }
        }
    }
}
?>
<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Tambah Reservasi - Charging Station IPB</title>
    <link rel="stylesheet" href="style.css">
</head>
<body>

    <div class="container">
        <div class="header-banner">
            <div>
                <h2>➕ Tambah Reservasi Charging Station</h2>
                <p>Buat jadwal pemesanan titik pengisian daya kendaraan listrik di IPB University</p>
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
                <div>
                    <label for="reservasi_id">ID Reservasi</label>
                    <input type="text" id="reservasi_id" name="reservasi_id" placeholder="Contoh: R006"
                        value="<?= htmlspecialchars($_POST['reservasi_id'] ?? '') ?>" required>
                </div>

                <div>
                    <label for="user_id">Nama Pengguna</label>
                    <select id="user_id" name="user_id" required>
                        <option value="">-- Pilih Pengguna --</option>
                        <?php foreach ($pengguna as $p): ?>
                            <option value="<?= htmlspecialchars($p['user_id']) ?>"
                                <?= (($_POST['user_id'] ?? '') === $p['user_id']) ? 'selected' : '' ?>>
                                <?= htmlspecialchars($p['nama']) ?> (<?= htmlspecialchars($p['user_id']) ?>)
                            </option>
                        <?php endforeach; ?>
                    </select>
                </div>

                <div>
                    <label for="charging_point">Charging Point</label>
                    <select id="charging_point" name="charging_point" required>
                        <option value="">-- Pilih Charging Point --</option>
                        <?php foreach ($points as $point): ?>
                            <?php $val = $point['station_id'] . '|' . $point['no_point']; ?>
                            <option value="<?= htmlspecialchars($val) ?>"
                                <?= (($_POST['charging_point'] ?? '') === $val) ? 'selected' : '' ?>>
                                <?= htmlspecialchars($point['nama_station']) ?> - Point <?= htmlspecialchars($point['no_point']) ?>
                            </option>
                        <?php endforeach; ?>
                    </select>
                </div>

                <div>
                    <label for="waktu_mulai">Waktu Mulai</label>
                    <input type="datetime-local" id="waktu_mulai" name="waktu_mulai"
                        value="<?= htmlspecialchars($_POST['waktu_mulai'] ?? '') ?>" required>
                </div>

                <div>
                    <label for="waktu_selesai">Waktu Selesai</label>
                    <input type="datetime-local" id="waktu_selesai" name="waktu_selesai"
                        value="<?= htmlspecialchars($_POST['waktu_selesai'] ?? '') ?>" required>
                </div>

                <div style="display: flex; gap: 10px; margin-top: 8px;">
                    <button type="submit" class="btn btn-primary">Simpan Reservasi</button>
                    <a href="index.php" class="btn btn-secondary">Batal</a>
                </div>
            </form>
        </div>
    </div>

    <?php if ($pesan !== ''): ?>
    <script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>
    <script>
        Swal.fire({
            title: 'Reservasi Gagal!',
            text: <?= json_encode($pesan) ?>,
            icon: 'error',
            confirmButtonColor: '#0b3b70',
            confirmButtonText: 'Mengerti'
        });
    </script>
    <?php endif; ?>

</body>
</html>