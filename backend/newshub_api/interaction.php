
<?php

// =====================================
// KOMENTAR / COMMENTS
// =====================================

if ($action === 'comments') {

    // GET: melihat komentar (publik)
    if ($method === 'GET') {
        article($db, $id);

        $comments = query(
            $db,
            'SELECT m.*, u.name
             FROM comments m
             JOIN users u ON u.id = m.user_id
             WHERE m.article_id = ?
             ORDER BY m.id DESC',
            [$id]
        )->fetchAll();

        reply(200, ['data' => $comments]);
    }

    // POST: menambahkan komentar (Member)
    if ($method === 'POST') {
        $u = requireRole($db, 'member');

        article($db, $id);

        $comment = field(input(), 'comment');

        if (mb_strlen($comment) < 1 || mb_strlen($comment) > 1000) {
            reply(422, ['message' => 'Komentar harus 1–1000 karakter']);
        }

        query(
            $db,
            'INSERT INTO comments(user_id, article_id, comment)
             VALUES(?,?,?)',
            [$u['id'], $id, $comment]
        );

        reply(201, ['message' => 'Komentar berhasil ditambahkan']);
    }

    // DELETE: menghapus komentar
    if ($method === 'DELETE') {

        // ID di sini adalah ID komentar, bukan ID artikel.
        $u = currentUser($db);

        $m = query(
            $db,
            'SELECT user_id FROM comments WHERE id = ?',
            [$id]
        )->fetch();

        if (!$m) {
            reply(404, ['message' => 'Komentar tidak ditemukan']);
        }

        // Member hanya boleh menghapus komentar sendiri.
        // Admin boleh menghapus semua komentar.
        if (
            $u['role'] !== 'admin' &&
            (int) $u['id'] !== (int) $m['user_id']
        ) {
            reply(403, ['message' => 'Tidak boleh menghapus komentar ini']);
        }

        query(
            $db,
            'DELETE FROM comments WHERE id = ?',
            [$id]
        );

        reply(200, ['message' => 'Komentar berhasil dihapus']);
    }
}


// =====================================
// LIKE / DISLIKE
// =====================================

if ($action === 'reactions' && $method === 'PUT') {

    $u = requireRole($db, 'member');

    article($db, $id);

    $type = field(input(), 'reaction_type');

    if (!in_array($type, ['like', 'dislike', 'none'], true)) {
        reply(422, ['message' => 'Reaksi tidak valid']);
    }

    // none berarti membatalkan reaksi.
    if ($type === 'none') {
        query(
            $db,
            'DELETE FROM reactions
             WHERE user_id = ? AND article_id = ?',
            [$u['id'], $id]
        );
    } else {
        // Jika sudah ada reaksi, ubah jenisnya.
        query(
            $db,
            'INSERT INTO reactions(user_id, article_id, reaction_type)
             VALUES(?,?,?)
             ON DUPLICATE KEY UPDATE reaction_type = VALUES(reaction_type)',
            [$u['id'], $id, $type]
        );
    }

    reply(200, ['message' => 'Reaksi berhasil diperbarui']);
}


// =====================================
// BOOKMARK
// =====================================

if ($action === 'bookmarks') {

    $u = requireRole($db, 'member');

    // GET: melihat daftar berita tersimpan.
    if ($method === 'GET') {
        $bookmarks = query(
            $db,
            articleSelect() . '
            JOIN bookmarks b ON b.article_id = a.id
            WHERE b.user_id = ?
            ORDER BY b.article_id DESC',
            [$u['id']]
        )->fetchAll();

        reply(200, ['data' => $bookmarks]);
    }

    article($db, $id);

    // PUT: menyimpan berita.
    if ($method === 'PUT') {
        query(
            $db,
            'INSERT IGNORE INTO bookmarks(user_id, article_id)
             VALUES(?,?)',
            [$u['id'], $id]
        );

        reply(200, ['message' => 'Berita berhasil disimpan']);
    }

    // DELETE: menghapus bookmark.
    if ($method === 'DELETE') {
        query(
            $db,
            'DELETE FROM bookmarks
             WHERE user_id = ? AND article_id = ?',
            [$u['id'], $id]
        );

        reply(200, ['message' => 'Bookmark berhasil dihapus']);
    }
}
