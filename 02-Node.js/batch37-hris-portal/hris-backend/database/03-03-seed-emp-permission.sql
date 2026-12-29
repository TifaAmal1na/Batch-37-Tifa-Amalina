INSERT INTO account.permissions (permission_code, module, action, description) VALUES
  ('employee:read',   'EMPLOYEE', 'READ',   'Lihat data employee'),
  ('employee:write',  'EMPLOYEE', 'WRITE',  'Tambah dan ubah employee'),
  ('employee:delete', 'EMPLOYEE', 'DELETE', 'Terminasi employee')
ON CONFLICT (permission_code) DO NOTHING;

INSERT INTO account.role_permissions (role_id, permission_id)
SELECT r.role_id, p.permission_id
  FROM account.roles r
 CROSS JOIN account.permissions p
 WHERE r.role_code IN ('SUPER_ADMIN', 'ADMIN')
   AND p.module = 'EMPLOYEE'
ON CONFLICT DO NOTHING;