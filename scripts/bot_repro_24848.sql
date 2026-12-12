PRAGMA disable_checkpoint_on_shutdown;

ATTACH 'unique_wal.db' AS d (STORAGE_VERSION 'v1.0.0');

CREATE TABLE d.t (k VARCHAR, v INTEGER);

INSERT INTO d.t VALUES ('a key longer than fifteen bytes', 1);

BEGIN;

CREATE UNIQUE INDEX k_idx ON d.t (k);

DELETE FROM d.t
WHERE k = 'a key longer than fifteen bytes';

INSERT INTO d.t
VALUES ('a key longer than fifteen bytes', 2);

COMMIT;

DETACH d;

ATTACH 'unique_wal.db' AS d;

SELECT v FROM d.t
WHERE k = 'a key longer than fifteen bytes';