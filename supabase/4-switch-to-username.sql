-- Switch an existing admin to username login.
-- Change OLD_EMAIL and NEW_USERNAME (letters/numbers only), then run. Sign in afterwards with just the username + the same password.
do $$
declare old_email text := 'shristyjoshitk2001@gmail.com';
        new_email text := lower('mantriadmin') || '@admin.chhatri.in';
begin
  update auth.users set email = new_email, email_confirmed_at = coalesce(email_confirmed_at, now()) where lower(email) = lower(old_email);
  update auth.identities set identity_data = jsonb_set(identity_data, '{email}', to_jsonb(new_email))
   where user_id in (select id from auth.users where email = new_email);
end $$;
select email from auth.users where email like '%@admin.chhatri.in';
