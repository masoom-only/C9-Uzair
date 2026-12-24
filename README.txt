C9 UZAIR WEBSITE — SETUP GUIDE

Included:
- index.html: responsive dark/green course website starter
- c9_uzair_setup.sql: database tables, basic row-level security, realtime messages
- README.txt: this guide

IMPORTANT STATUS
This is a starter package, not a deployed or fully verified live website. Login, chat, course requests and admin features become active only after the Supabase setup is completed and the site is deployed.

1) Create a NEW Supabase project for C9 UZAIR (keep it separate from Silent Boy).
2) In Supabase, open SQL Editor, paste c9_uzair_setup.sql and run it.
3) Open Authentication > Users and create the admin user:
   qaiserali.ameer@gmail.com
   Set the password yourself in Supabase. Do not send it to anyone.
4) Copy that user's UUID from the Auth Users list.
5) In SQL Editor run:
   insert into public.site_admins(user_id,email)
   values ('PASTE_ADMIN_AUTH_USER_UUID','qaiserali.ameer@gmail.com');
   Replace the placeholder with the actual UUID.
6) In Project Settings > API, copy the Project URL and publishable (anon) key.
   In index.html replace:
   PASTE_YOUR_SUPABASE_PROJECT_URL
   PASTE_YOUR_SUPABASE_PUBLISHABLE_OR_ANON_KEY
   with your own values. Never use service_role/secret key in index.html.
7) Upload index.html to a new GitHub repository or deploy it to Vercel as a static site.
   For Vercel: create a new project, import the repository, framework preset Other,
   build command blank, output directory ./ (or root), then Deploy.
8) In Supabase Authentication > URL Configuration, add your deployed site URL to
   Site URL and Redirect URLs.
9) Test: sign up a test student, log in, create a course as admin, request it as
   student, approve it as admin, and test both sides of the chat.

CURRENT LIMITATIONS / IMPORTANT SECURITY NOTES
- The frontend is a starter implementation; have it reviewed and tested before taking real payments or distributing paid course files.
- Course request approval is included, but there is no payment gateway integration.
- Course files are represented by a URL field. Do not use public URLs for paid/private files.
  For secure delivery, add a private Supabase Storage bucket and server-side/signed URL access
  only after approval. This starter does not yet implement secure private file delivery.
- Password reset email flow, notification badges, moderation, and robust admin chat routing
  need additional implementation.
- Admin access is restricted in database policies to user IDs inserted into site_admins.
  The frontend admin email check is only for display; database RLS is the actual security layer.
- Never share your Supabase password, service_role key, or account recovery codes.
