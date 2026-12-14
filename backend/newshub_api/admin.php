
<?php

// =====================================
// STATISTIK DASHBOARD ADMIN
// =====================================

if ($action === 'stats' && $method === 'GET') {

    requireRole($db, 'admin');

    $data = [];

    // Menghitung jumlah data setiap tabel
    foreach (
        ['articles', 'categories', 'comments', 'reactions']
        as $table
    ) {
        $data[$table] = (int) query(
            $db,
            "SELECT COUNT(*) FROM `$table`"
        )->fetchColumn();
    }

    // Menghitung jumlah Member
    $data['members'] = (int) query(
        $db,
        "SELECT COUNT(*) FROM users WHERE role = 'member'"
    )->fetchColumn();

    reply(200, ['data' => $data]);
}


// =====================================
// MODERASI KOMENTAR
// =====================================

if ($action === 'moderation' && $method === 'GET') {

    requireRole($db, 'admin');

    $comments = query(
        $db,
        'SELECT
            m.*,
            u.name,
            a.title AS article_title
         FROM comments m
         JOIN users u ON u.id = m.user_id
         JOIN articles a ON a.id = m.article_id
         ORDER BY m.id DESC'
    )->fetchAll();

    reply(200, ['data' => $comments]);
}


// =====================================
// MANAJEMEN MEMBER
// =====================================

if ($action === 'members') {

    requireRole($db, 'admin');

    // GET: melihat daftar Member
    if ($method === 'GET') {

        $members = query(
            $db,
            "SELECT id, name, email, created_at
             FROM users
             WHERE role = 'member'
             ORDER BY id DESC"
        )->fetchAll();

        reply(200, ['data' => $members]);
    }

    // DELETE: menghapus akun Member
    if ($method === 'DELETE') {

        if ($id < 1) {
            reply(422, ['message' => 'ID Member wajib']);
        }

        try {
            $s = query(
                $db,
                "DELETE FROM users
                 WHERE id = ? AND role = 'member'",
                [$id]
            );
        } catch (PDOException $e) {
            // Akun tidak bisa dihapus jika masih menjadi
            // penulis artikel yang digunakan.
            if (($e->errorInfo[1] ?? 0) == 1451) {
                reply(409, [
                    'message' => 'Member masih terhubung dengan data artikel'
                ]);
            }

            throw $e;
        }

        if (!$s->rowCount()) {
            reply(404, ['message' => 'Member tidak ditemukan']);
        }

        reply(200, ['message' => 'Member berhasil dihapus']);
    }
}
