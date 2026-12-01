<?php
  declare (strict_types = 1);
  require_once __DIR__ . '/config.php';

  if (empty($_SESSION['auth_user'])) {
  header('Location: login.php');
  exit;
  }

  $authUser = $_SESSION['auth_user'];
  $users    = [];
  $dbError  = null;

  if ($conn === null) {
    $dbError = $dbConnError ?? 'Koneksi database tidak tersedia.';
  } else {
    try {
      $result = mysqli_query($conn, 'SELECT id_user, username, role_label FROM users ORDER BY id_user ASC');
      if ($result instanceof mysqli_result) {
        $users = mysqli_fetch_all($result, MYSQLI_ASSOC);
        mysqli_free_result($result);
      }
    } catch (mysqli_sql_exception $e) {
      $dbError = $e->getMessage();
    }
  }
?>

<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Index Klinik Sehat</title>
    <script src="https://cdn.jsdelivr.net/npm/@tailwindcss/browser@4"></script>
</head>
<body class="bg-neutral-50 min-h-screen flex items-center justify-center p-4 font-sans antialiased text-neutral-800">
    <div class="w-full max-w-2xl bg-white border border-neutral-300 rounded shadow-sm overflow-hidden">
        <div class="bg-neutral-100 border-b border-neutral-200 px-6 py-5 flex flex-wrap items-center justify-between gap-3">
            <div>
                <h1 class="text-xl font-semibold text-green-700">Berhasil Login</h1>
                <p class="text-sm text-neutral-500 mt-0.5">
                    Hore login, <span class="font-semibold text-neutral-800"><?php echo htmlspecialchars((string) ($authUser['username'] ?? '-'), ENT_QUOTES, 'UTF-8') ?></span>
                    (<?php echo htmlspecialchars((string) ($authUser['role_label'] ?? '-'), ENT_QUOTES, 'UTF-8') ?>)
                </p>
            </div>
            <a
                href="login.php?action=logout"
                class="bg-blue-600 hover:bg-blue-700 text-white text-sm font-medium px-4 py-2 rounded transition"
            >
                Logout
            </a>
        </div>

        <!-- Tabel Semua Data User Tanpa Password -->
        <div class="p-6">
            <h2 class="text-sm font-semibold text-neutral-600 mb-3">Data Semua User</h2>

            <?php if ($dbError !== null): ?>
                <div class="p-3.5 rounded bg-red-50 border border-red-300 text-red-700 text-sm">
                    Gagal memuat data user: <?php echo htmlspecialchars((string) $dbError, ENT_QUOTES, 'UTF-8') ?>
                </div>
            <?php else: ?>
                <div class="overflow-x-auto border border-neutral-200 rounded">
                    <table class="w-full text-sm text-left border-collapse">
                        <thead class="bg-neutral-100 border-b border-neutral-200 text-neutral-600">
                            <tr>
                                <th class="px-4 py-2.5 font-semibold">ID User</th>
                                <th class="px-4 py-2.5 font-semibold">Username</th>
                                <th class="px-4 py-2.5 font-semibold">Role</th>
                            </tr>
                        </thead>
                        <tbody class="divide-y divide-neutral-200">
                            <?php foreach ($users as $row): ?>
                                <tr class="hover:bg-neutral-50">
                                    <td class="px-4 py-2.5 font-mono text-neutral-500"><?php echo htmlspecialchars((string) $row['id_user'], ENT_QUOTES, 'UTF-8') ?></td>
                                    <td class="px-4 py-2.5 font-medium text-neutral-800"><?php echo htmlspecialchars((string) $row['username'], ENT_QUOTES, 'UTF-8') ?></td>
                                    <td class="px-4 py-2.5 text-neutral-600"><?php echo htmlspecialchars((string) $row['role_label'], ENT_QUOTES, 'UTF-8') ?></td>
                                </tr>
                            <?php endforeach; ?>
                        </tbody>
                    </table>
                </div>
            <?php endif; ?>
        </div>
    </div>
</body>
</html>
