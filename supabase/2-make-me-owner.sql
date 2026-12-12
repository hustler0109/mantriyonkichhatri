-- STEP 2 of 3 — make your login the website OWNER.
-- 1. Supabase → Authentication → Users → Add user → Create new user (tick "Auto Confirm User").
-- 2. Change the two values below, then run this in the SQL Editor.
insert into public.admins (user_id, display_name, role)
select id, 'YOUR NAME HERE', 'owner' from auth.users where lower(email) = lower('YOUR-EMAIL@example.com')
on conflict (user_id) do update set role = 'owner', display_name = excluded.display_name;
select a.display_name, a.role, u.email from public.admins a join auth.users u on u.id = a.user_id;  -- should show 1 row

-- USERNAME LOGIN: the site signs in "yourname" as yourname@admin.chhatri.in.
-- To create an admin with a username: Authentication → Users → Add user → email = yourname@admin.chhatri.in (tick Auto Confirm User),
-- then use that same email in the owner step above. To switch an EXISTING user to a username, see 4-switch-to-username.sql.
