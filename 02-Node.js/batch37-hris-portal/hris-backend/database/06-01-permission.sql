-- Tambahkan permission ke database
INSERT INTO account.permissions (
    permission_id,
    permission_code,
    module,
    action,
    description,
    created_at
)
VALUES
(
    gen_random_uuid(),
    'role:read',
    'ROLE',
    'READ',
    'Melihat daftar dan detail user beserta role',
    NOW()
),
(
    gen_random_uuid(),
    'role:update',
    'ROLE',
    'UPDATE',
    'Mengubah role user',
    NOW()
)
ON CONFLICT (permission_code) DO NOTHING;

-- Hubungkan permission ke SUPER_ADMIN dan ADMIN
INSERT INTO account.role_permissions (
    role_id,
    permission_id,
    granted_at
)
SELECT
    r.role_id,
    p.permission_id,
    NOW()
FROM account.roles r
CROSS JOIN account.permissions p
WHERE r.role_code IN ('SUPER_ADMIN', 'ADMIN')
  AND p.permission_code IN ('role:read', 'role:update')
ON CONFLICT (role_id, permission_id) DO NOTHING;