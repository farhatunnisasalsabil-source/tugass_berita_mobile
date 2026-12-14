-- Data awal database NewsHub
SET FOREIGN_KEY_CHECKS = 0;

INSERT INTO users (id, name, email, password_hash, role)
    VALUES (1, 'NewsHub Demo', 'demo-admin@newshub.local', '$2y$12$JLimRAG.PUWmi4QOCl/yqu0iXCOla20hCbK/UWE9xPfZ9sc.MZ1u2', 'admin');

-- Data kategori
INSERT INTO categories (id, name) VALUES (1, 'Teknologi');
INSERT INTO categories (id, name) VALUES (2, 'Pendidikan');
INSERT INTO categories (id, name) VALUES (3, 'Kesehatan');
INSERT INTO categories (id, name) VALUES (4, 'Olahraga');
INSERT INTO categories (id, name) VALUES (5, 'Hiburan');

-- Data artikel
INSERT INTO articles
        (id, category_id, author_id, title, content, image_url, created_at, updated_at)
        VALUES (1, 1, 1, 'AI dan masa depan pembelajaran', 'Kecerdasan buatan mulai membantu proses pembelajaran dengan menyediakan informasi dan mendukung kegiatan belajar.', NULL, '2026-12-14 02:49:17', '2026-12-14 02:49:17');
INSERT INTO articles
        (id, category_id, author_id, title, content, image_url, created_at, updated_at)
        VALUES (2, 2, 1, 'Ruang belajar dan budaya membaca', 'Budaya membaca merupakan salah satu faktor penting dalam meningkatkan pengetahuan dan wawasan masyarakat.', NULL, '2026-12-14 02:49:17', '2026-12-14 02:49:17');
INSERT INTO articles
        (id, category_id, author_id, title, content, image_url, created_at, updated_at)
        VALUES (3, 4, 1, 'Aktif bergerak di tengah kesibukan kuliah', 'Aktivitas fisik secara rutin dapat membantu menjaga kebugaran tubuh di tengah kesibukan perkuliahan.', NULL, '2026-12-14 02:49:17', '2026-12-14 02:49:17');

SET FOREIGN_KEY_CHECKS = 1;
