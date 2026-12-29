
BEGIN;

-- 1. Hubungkan employee dengan akun login (1 user = maksimal 1 employee)
ALTER TABLE hr.employees
  ADD COLUMN user_id UUID;                       -- NULL = belum punya akun

ALTER TABLE hr.employees
  ADD CONSTRAINT uq_employees_user UNIQUE (user_id),
  ADD CONSTRAINT fk_employees_user FOREIGN KEY (user_id)
    REFERENCES account.users(user_id);           -- user di-soft-delete, bukan dihapus


-- 2. Koleksi avatar
CREATE TABLE account.user_avatars (
  avatar_id    UUID         DEFAULT gen_random_uuid() NOT NULL,
  user_id      UUID         NOT NULL,
  storage_key  VARCHAR(500) NOT NULL,            -- path/key file di storage
  file_url     VARCHAR(500) NOT NULL,            -- URL yang dipakai frontend
  mime_type    VARCHAR(50)  NOT NULL,
  file_size    INTEGER      NOT NULL,            -- byte
  is_active    BOOLEAN      DEFAULT FALSE NOT NULL,
  created_at   TIMESTAMP    DEFAULT CURRENT_TIMESTAMP NOT NULL,
  updated_at   TIMESTAMP    DEFAULT CURRENT_TIMESTAMP NOT NULL,
  deleted_at   TIMESTAMP,                        -- soft delete

  CONSTRAINT pk_user_avatars    PRIMARY KEY (avatar_id),
  CONSTRAINT uq_avatar_storage  UNIQUE (storage_key),
  -- FK ke employees(user_id): hanya user yang sudah employee yang bisa punya avatar
  CONSTRAINT fk_avatar_employee FOREIGN KEY (user_id)
    REFERENCES hr.employees(user_id) ON DELETE CASCADE,
  CONSTRAINT ck_avatar_mime     CHECK (mime_type IN ('image/jpeg', 'image/png', 'image/webp')),
  CONSTRAINT ck_avatar_size     CHECK (file_size > 0 AND file_size <= 2097152),  -- 2 MB
  CONSTRAINT ck_avatar_deleted  CHECK (deleted_at IS NULL OR is_active = FALSE)
);

-- Maksimal SATU avatar aktif per user
CREATE UNIQUE INDEX uq_avatar_one_active
  ON account.user_avatars(user_id)
  WHERE is_active;

CREATE INDEX idx_avatar_user
  ON account.user_avatars(user_id, created_at DESC)
  WHERE deleted_at IS NULL;

COMMIT;