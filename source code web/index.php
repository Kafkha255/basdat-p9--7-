<?php
require_once 'db.php';

$sql = "
    SELECT
        r.reservasi_id,
        p.nama AS nama_pengguna,
        cs.nama_station,
        r.no_point,
        r.waktu_mulai,
        r.waktu_selesai,
        r.status
    FROM reservasi r
    JOIN pengguna p
        ON r.user_id = p.user_id
    JOIN charging_station cs
        ON r.station_id = cs.station_id
    ORDER BY r.waktu_mulai DESC
";

$stmt = $pdo->query($sql);
$reservasi = $stmt->fetchAll(PDO::FETCH_ASSOC);
$notif = $_GET['notif'] ?? '';
?>
<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Data Reservasi Charging Station - IPB University</title>
    <link rel="stylesheet" href="style.css">
</head>
<body>

    <div class="container">
        <div class="header-banner" style="display: flex; justify-content: space-between; align-items: center; gap: 16px;">
            <div style="display: flex; align-items: center; gap: 16px;">
                <img src="logo-ipb.png" alt="Logo IPB University" style="width: 60px; height: 60px; border-radius: 50%; object-fit: cover; flex-shrink: 0;">
                <div>
                    <h1 style="margin: 0;">⚡ Data Reservasi Charging Station IPB</h1>
                    <p style="margin: 4px 0 0 0;">Daftar reservasi pengguna charging station kendaraan listrik di IPB University</p>
                </div>
            </div>
            <a href="tambah.php" class="btn btn-primary">+ Tambah Reservasi</a>
        </div>

        <div class="content-body">
            <table>
                <thead>
                    <tr>
                        <th>ID Reservasi</th>
                        <th>Nama Pengguna</th>
                        <th>Nama Station</th>
                        <th>No. Point</th>
                        <th>Waktu Mulai</th>
                        <th>Waktu Selesai</th>
                        <th>Status</th>
                        <th>Aksi</th>
                    </tr>
                </thead>

                <tbody>
                    <?php if (empty($reservasi)): ?>
                        <tr>
                            <td colspan="8" style="text-align: center; color: #64748b; padding: 28px;">
                                Belum ada data reservasi. Klik <strong>+ Tambah Reservasi</strong> untuk membuat jadwal baru.
                            </td>
                        </tr>
                    <?php else: ?>
                        <?php foreach ($reservasi as $r): ?>
                            <tr>
                                <td><strong><?= htmlspecialchars($r['reservasi_id']) ?></strong></td>
                                <td><?= htmlspecialchars($r['nama_pengguna']) ?></td>
                                <td><?= htmlspecialchars($r['nama_station']) ?></td>
                                <td>Point <?= htmlspecialchars($r['no_point']) ?></td>
                                <td><?= htmlspecialchars($r['waktu_mulai']) ?></td>
                                <td><?= htmlspecialchars($r['waktu_selesai']) ?></td>
                                <td>
                                    <span class="badge badge-<?= strtolower(htmlspecialchars($r['status'])) ?>">
                                        <?= htmlspecialchars($r['status']) ?>
                                    </span>
                                </td>
                                <td>
                                    <div style="display: inline-flex; gap: 6px; align-items: center;">
                                        <a href="edit.php?id=<?= urlencode($r['reservasi_id']) ?>" class="btn btn-edit">Edit</a>
                                        
                                        <form id="form-hapus-<?= htmlspecialchars($r['reservasi_id']) ?>" action="hapus.php" method="POST" style="display: inline;">
                                            <input type="hidden" name="reservasi_id" value="<?= htmlspecialchars($r['reservasi_id']) ?>">
                                            <button type="button" class="btn btn-delete" onclick="konfirmasiHapus('<?= htmlspecialchars($r['reservasi_id'], ENT_QUOTES) ?>')">
                                                Hapus
                                            </button>
                                        </form>
                                    </div>
                                </td>
                            </tr>
                        <?php endforeach; ?>
                    <?php endif; ?>
                </tbody>
            </table>
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>
    <script>
        function konfirmasiHapus(id) {
            Swal.fire({
                title: 'Hapus Reservasi ' + id + '?',
                text: 'Data reservasi yang dihapus tidak dapat dikembalikan.',
                icon: 'warning',
                showCancelButton: true,
                confirmButtonColor: '#dc2626',
                cancelButtonColor: '#64748b',
                confirmButtonText: 'Ya, Hapus!',
                cancelButtonText: 'Batal'
            }).then((result) => {
                if (result.isConfirmed) {
                    document.getElementById('form-hapus-' + id).submit();
                }
            });
        }

        <?php if ($notif === 'tambah_sukses'): ?>
        Swal.fire({
            title: 'Berhasil!',
            text: 'Reservasi Anda berhasil ditambahkan.',
            icon: 'success',
            confirmButtonColor: '#10b981',
            confirmButtonText: 'OK'
        }).then(() => {
            window.history.replaceState(null, '', 'index.php');
        });
        <?php elseif ($notif === 'edit_sukses'): ?>
        Swal.fire({
            title: 'Berhasil!',
            text: 'Data reservasi berhasil diperbarui.',
            icon: 'success',
            confirmButtonColor: '#10b981',
            confirmButtonText: 'OK'
        }).then(() => {
            window.history.replaceState(null, '', 'index.php');
        });
        <?php endif; ?>
    </script>

</body>
</html>