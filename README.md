# Mantriyon Ki Chhatri — Churu, Rajasthan

Bilingual (English / Hindi) heritage website. Static pages + Supabase (database, image storage, admin login).
The original design and animations are unchanged; the database only fills in / overrides content.
If Supabase is empty or unreachable, the built-in content is shown.

## What's new in this version
- **Admin pop-up on the home page**: the ADMIN link (footer) opens a sign-in card; the whole home screen behind it is blurred. Click the blur, press Esc or × to return to the home page. From other pages, ADMIN goes to `index.html?login=1`.
- **Pages**: Home, Heritage, Architecture, Gallery, Visit, In the Press.
- **Dashboard** (`dashboard.html`, after sign-in): edit text (English + Hindi) and pictures of every page, drafts vs. publish, gallery / restoration folders, tour views, press, snapshots, videos (MP4 or YouTube), extra cards for Heritage and Architecture, Visit info, visitor statistics, administrators.
- Uploaded images are shrunk in the browser (max 2200 px) before upload.

## Set-up (one time, ~10 minutes)
1. Supabase → SQL Editor → run `supabase/1-setup.sql`.
2. Authentication → Users → Add user (email + password, tick *Auto Confirm User*).
3. Put that email in `supabase/2-make-me-owner.sql` and run it.
4. Run `supabase/3-import-current-content.sql` (copies today's gallery, restoration, tour, snapshots, press, film into the dashboard as Published).
5. `supabase-config.js` already holds your Project URL and *publishable* key. Never put the secret key in this folder.
6. Deploy the folder to Vercel (or any static host). No server is needed. Locally: double-click `start-site.bat` (Windows) or run `python -m http.server 8000 --bind 127.0.0.1` and open http://127.0.0.1:8000/index.html . Use a NEW empty folder when unzipping, and press Ctrl+Shift+R to clear an old cached copy.

## Day-to-day
Open the site → footer **ADMIN** → sign in → dashboard. Use **Save draft** to keep work private and **Publish** to make it live. **Restore original** on a text/picture returns to the built-in version.

## Before public launch
Verify historical dates and ownership wording with the trust; get consent for people in family photographs; add verified contact details, map link and social profiles; have a Hindi speaker review the Hindi text (new tour/snapshot/press Hindi was written for this version).
