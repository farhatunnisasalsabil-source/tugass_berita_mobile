
<?php

// =====================================
// BERITA / ARTICLES
// =====================================

if ($action === 'articles') {

    // GET: daftar berita atau detail berita (publik)
    if ($method === 'GET') {

        if ($id > 0) {
            $a = article($db, $id);
            $u = currentUser($db, true);

            $a['my_reaction'] = null;
            $a['bookmarked'] = false;

            if ($u && $u['role'] === 'member') {

                $reaction = query(
                    $db,
                    'SELECT reaction_type
                     FROM reactions
                     WHERE user_id = ? AND article_id = ?',
                    [$u['id'], $id]
                )->fetch();

                $a['my_reaction'] = $reaction
                    ? $reaction['reaction_type']
                    : null;

                $a['bookmarked'] = (bool) query(
                    $db,
                    'SELECT 1 FROM bookmarks
                     WHERE user_id = ? AND article_id = ?',
                    [$u['id'], $id]
                )->fetchColumn();
            }

            reply(200, ['data' => $a]);
        }

        $articles = query(
            $db,
            articleSelect() . ' ORDER BY a.id DESC'
        )->fetchAll();

        reply(200, ['data' => $articles]);
    }

    // POST, PUT, DELETE: hanya Admin
    $u = requireRole($db, 'admin');

    // POST: tambah berita
    if ($method === 'POST') {
        $f = articleFields($db, input());

        query(
            $db,
            'INSERT INTO articles
             (category_id, author_id, title, content, image_url)
             VALUES (?, ?, ?, ?, ?)',
            [$f[0], $u['id'], $f[1], $f[2], $f[3]]
        );

        reply(
            201,
            ['data' => article($db, (int) $db->lastInsertId())]
        );
    }

    if ($id < 1) {
        reply(422, ['message' => 'ID berita wajib']);
    }

    // Pastikan berita tersedia
    article($db, $id);

    // PUT: edit berita
    if ($method === 'PUT') {
        $f = articleFields($db, input());

        query(
            $db,
            'UPDATE articles
             SET category_id = ?, title = ?, content = ?, image_url = ?
             WHERE id = ?',
            [$f[0], $f[1], $f[2], $f[3], $id]
        );

        reply(200, ['data' => article($db, $id)]);
    }

    // DELETE: hapus berita
    if ($method === 'DELETE') {
        query(
            $db,
            'DELETE FROM articles WHERE id = ?',
            [$id]
        );

        reply(200, ['message' => 'Berita berhasil dihapus']);
    }
}


// =====================================
// KATEGORI / CATEGORIES
// =====================================

if ($action === 'categories') {

    // GET: daftar kategori (publik)
    if ($method === 'GET') {
        $categories = query(
            $db,
            'SELECT * FROM categories ORDER BY id ASC'
        )->fetchAll();

        reply(200, ['data' => $categories]);
    }

    // Selain GET hanya Admin
    requireRole($db, 'admin');

    // POST: tambah kategori
    // PUT: ubah kategori
    if ($method === 'POST' || $method === 'PUT') {

        $name = field(input(), 'name');

        if (mb_strlen($name) < 2 || mb_strlen($name) > 60) {
            reply(422, ['message' => 'Nama kategori harus 2–60 karakter']);
        }

        if ($method === 'PUT') {
            if (
                $id < 1 ||
                !query(
                    $db,
                    'SELECT id FROM categories WHERE id = ?',
                    [$id]
                )->fetch()
            ) {
                reply(404, ['message' => 'Kategori tidak ditemukan']);
            }
        }

        try {
            if ($method === 'POST') {
                query(
                    $db,
                    'INSERT INTO categories(name) VALUES(?)',
                    [$name]
                );
            } else {
                query(
                    $db,
                    'UPDATE categories SET name = ? WHERE id = ?',
                    [$name, $id]
                );
            }
        } catch (PDOException $e) {
            if (($e->errorInfo[1] ?? 0) == 1062) {
                reply(409, ['message' => 'Nama kategori sudah digunakan']);
            }

            throw $e;
        }

        reply(
            $method === 'POST' ? 201 : 200,
            ['message' => 'Kategori berhasil disimpan']
        );
    }

    // DELETE: hapus kategori
    if ($method === 'DELETE') {

        if ($id < 1) {
            reply(422, ['message' => 'ID kategori wajib']);
        }

        try {
            $s = query(
                $db,
                'DELETE FROM categories WHERE id = ?',
                [$id]
            );
        } catch (PDOException $e) {
            if (($e->errorInfo[1] ?? 0) == 1451) {
                reply(409, ['message' => 'Kategori masih digunakan oleh berita']);
            }

            throw $e;
        }

        if (!$s->rowCount()) {
            reply(404, ['message' => 'Kategori tidak ditemukan']);
        }

        reply(200, ['message' => 'Kategori berhasil dihapus']);
    }
}
