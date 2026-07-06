UPDATE users
SET full_name = 'Food Safety Management System Administrator',
    email = 'admin@fsms.local',
    updated_at = UTC_TIMESTAMP()
WHERE username = 'admin';
