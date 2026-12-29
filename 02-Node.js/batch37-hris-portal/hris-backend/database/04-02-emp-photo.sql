BEGIN;

CREATE TABLE hr.employee_photos (
  photo_id     UUID         DEFAULT gen_random_uuid() NOT NULL,
  employee_id  INTEGER      NOT NULL,
  storage_key  VARCHAR(500) NOT NULL,   -- key file di storage privat
  mime_type    VARCHAR(50)  NOT NULL,
  file_size    INTEGER      NOT NULL,
  is_current   BOOLEAN      DEFAULT FALSE NOT NULL,
  uploaded_by  UUID,                    -- akun yang mengupload
  created_at   TIMESTAMP    DEFAULT CURRENT_TIMESTAMP NOT NULL,
  updated_at   TIMESTAMP    DEFAULT CURRENT_TIMESTAMP NOT NULL,
  deleted_at   TIMESTAMP,

  CONSTRAINT pk_employee_photos   PRIMARY KEY (photo_id),
  CONSTRAINT uq_emp_photo_storage UNIQUE (storage_key),
  CONSTRAINT fk_emp_photo_emp     FOREIGN KEY (employee_id)
    REFERENCES hr.employees(employee_id) ON DELETE CASCADE,
  CONSTRAINT fk_emp_photo_by      FOREIGN KEY (uploaded_by)
    REFERENCES account.users(user_id) ON DELETE SET NULL,
  CONSTRAINT ck_emp_photo_mime    CHECK (mime_type IN ('image/jpeg', 'image/png', 'image/webp')),
  CONSTRAINT ck_emp_photo_size    CHECK (file_size > 0 AND file_size <= 2097152),
  CONSTRAINT ck_emp_photo_deleted CHECK (deleted_at IS NULL OR is_current = FALSE)
);

-- Maksimal satu foto berlaku per employee
CREATE UNIQUE INDEX uq_emp_photo_current ON hr.employee_photos(employee_id) WHERE is_current;
CREATE INDEX idx_emp_photo_employee ON hr.employee_photos(employee_id, created_at DESC) WHERE deleted_at IS NULL;

COMMIT;