<?php
  declare (strict_types = 1);
  require_once __DIR__ . '/config.php';

  // logout
  if (isset($_GET['action']) && $_GET['action'] === 'logout') {
  $back     = ($_SESSION['login_from'] ?? 'login.php') === 'login2.php' ? 'login2.php' : 'login.php';
  $_SESSION = [];
  session_destroy();
  header('Location: ' . $back);
  exit;
  }

  if (! empty($_SESSION['auth_user'])) {
  header('Location: index.php');
  exit;
  }

  $username = '';
  $errorMsg = null;

  if ($_SERVER['REQUEST_METHOD'] === 'POST') {
  $username = (string) ($_POST['username'] ?? '');
  $password = (string) ($_POST['password'] ?? '');

  if ($conn === null) {
    $errorMsg = 'Gagal terhubung ke database: ' . $dbConnError;
  } else {
    try {
      $stmt = mysqli_prepare($conn, 'SELECT id_user, username, role_label FROM users WHERE username = ? AND password = ?');
      mysqli_stmt_bind_param($stmt, 'ss', $username, $password);
      mysqli_stmt_execute($stmt);
      $result = mysqli_stmt_get_result($stmt);
      $user   = ($result instanceof mysqli_result) ? mysqli_fetch_assoc($result) : null;
      mysqli_stmt_close($stmt);

      if ($user) {
        session_regenerate_id(true);
        $_SESSION['auth_user'] = [
          'id_user'    => $user['id_user'],
          'username'   => $user['username'],
          'role_label' => $user['role_label'],
        ];
        $_SESSION['login_from'] = 'login.php';
        header('Location: index.php');
        exit;
      }

      $errorMsg = 'Username atau password salah.';
    } catch (mysqli_sql_exception $e) {
      $errorMsg = 'Gagal terhubung ke database: ' . $e->getMessage();
    }
  }
  }
?>

<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Login — Klinik Sehat</title>
    <script src="https://cdn.jsdelivr.net/npm/@tailwindcss/browser@4"></script>
</head>
<body class="bg-neutral-50 min-h-screen flex items-center justify-center p-4 font-sans antialiased">
    <div class="w-full max-w-md bg-neutral-100 border border-neutral-300 rounded shadow-sm overflow-hidden">
        <div class="h-2.5 bg-neutral-200 border-b border-neutral-300"></div>

        <p class="text-center text-2xl mt-2 text-neutral-700">Login</p>

        <div class="px-9 sm:px-11 pt-8 pb-7 text-center">
            <p class="text-sm leading-relaxed text-neutral-500 mb-3.5">
                Masukkan username dan password Anda<br>
                <span class="italic">Enter your username and password:</span>
            </p>

            <?php if ($errorMsg !== null): ?>
                <div class="mb-4 px-3.5 py-2.5 rounded bg-red-50 border border-red-300 text-red-700 text-xs">
                    <?php echo htmlspecialchars($errorMsg, ENT_QUOTES, 'UTF-8') ?>
                </div>
            <?php endif; ?>

            <form method="POST" action="login.php" class="space-y-4">
                <div>
                    <input
                        type="text"
                        id="username"
                        name="username"
                        value="<?php echo htmlspecialchars($username, ENT_QUOTES, 'UTF-8') ?>"
                        placeholder="Username"
                        autofocus
                        autocomplete="username"
                        class="w-full bg-white border border-neutral-300 rounded px-4 py-3 text-xl font-light text-neutral-600 placeholder-neutral-400 focus:outline-none focus:border-sky-400 focus:ring-2 focus:ring-sky-300 transition"
                    >
                </div>

                <div class="relative">
                    <input
                        type="password"
                        id="password"
                        name="password"
                        placeholder="Password"
                        autocomplete="current-password"
                        class="w-full bg-white border border-neutral-300 rounded px-4 py-3 pr-14 text-xl font-light text-neutral-600 placeholder-neutral-400 focus:outline-none focus:border-sky-400 focus:ring-2 focus:ring-sky-300 transition"
                    >
                    <button
                        type="button"
                        onclick="togglePass()"
                        id="toggleBtn"
                        class="absolute right-3 top-1/2 -translate-y-1/2 text-xs text-neutral-500 hover:text-blue-600 cursor-pointer bg-transparent border-0"
                    >
                        Lihat
                    </button>
                </div>

                <div class="flex justify-end pt-0.5">
                    <button
                        type="submit"
                        class="bg-blue-600 hover:bg-blue-700 active:bg-blue-800 text-white text-base font-normal px-6 py-2 rounded-md shadow-xs transition cursor-pointer"
                    >
                        Login
                    </button>
                </div>
            </form>
        </div>

        <div class="border-t border-neutral-200 px-9 sm:px-11 py-6 text-center space-y-5">
            <div>
                <a
                    href="login2.php"
                    class="inline-block bg-transparent hover:bg-blue-50 border border-blue-600 text-blue-600 font-semibold text-sm px-5 py-2.5 rounded transition"
                >
                    Login (login2.php)
                </a>
            </div>

            <div>
                <button
                    type="button"
                    onclick="document.getElementById('helpBox').classList.toggle('hidden')"
                    class="text-blue-600 hover:underline text-sm cursor-pointer bg-transparent border-0"
                >
                    Bantuan (<span class="italic">Help</span>)
                </button>

                <div id="helpBox" class="hidden mt-4 text-left bg-white border border-neutral-200 rounded p-3.5 text-xs text-neutral-600 space-y-1.5">
                    <p>Halaman ini merupakan halaman yang sudah terdapat pencegahan dari sql injection</p>
                    <p class="font-bold">Login dengan sql injection</p>
                    <p>username <code class="bg-neutral-100 px-1 rounded">admin</code>, password <code class="bg-neutral-100 px-1 rounded">' OR '1'='1</code></p>
                    <p><span class="font-bold">Akun</span> <code class="bg-neutral-100 px-1 rounded">admin</code> / <code class="bg-neutral-100 px-1 rounded">passwordadmin</code></p>
                </div>
            </div>
        </div>
    </div>

    <script>
        function togglePass() {
            const inp = document.getElementById('password');
            const btn = document.getElementById('toggleBtn');
            if (inp.type === 'password') {
                inp.type = 'text';
                btn.textContent = 'Tutup';
            } else {
                inp.type = 'password';
                btn.textContent = 'Lihat';
            }
        }
    </script>
</body>
</html>
