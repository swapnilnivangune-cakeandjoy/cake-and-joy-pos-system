# Cake and Joy — Supabase-powered website and admin dashboard

This project contains:
- `index.html`: public cake catalogue (reads published cakes from Supabase)
- `admin.html`: admin login and catalogue dashboard
- `supabase-config.js`: browser-safe Supabase project configuration
- `supabase-schema.sql`: database tables, Row Level Security policies and image bucket
- `vercel.json`: static-site deployment config

## 1. Create the Supabase project
1. Create a project at https://supabase.com/dashboard.
2. In Project Settings > API (or Data API / API Keys), copy the **Project URL** and the **anon/public publishable key**.
3. Open `supabase-config.js` and replace the two placeholder values.
4. Never use a `service_role` key or secret key in browser code or commit it to GitHub.

## 2. Create database and image storage
1. In Supabase, open SQL Editor > New query.
2. Paste all contents of `supabase-schema.sql` and run it.
3. This creates the `cakes` table, `admin_users` table, RLS policies and public `cake-images` storage bucket.
4. The public site can read available cake records and public cake images. Only admin users can add/edit/delete catalogue records or upload images.

## 3. Create your shop admin login
1. In Supabase Dashboard > Authentication > Users, choose Add user / Create new user.
2. Create your own shop-admin email and a strong password. Disable public sign-ups in Authentication settings if you do not need customer accounts.
3. Copy the new user's UUID from the Users list.
4. In SQL Editor, run this statement after replacing the UUID:
   ```sql
   insert into public.admin_users (user_id)
   values ('PASTE-THE-AUTH-USER-UUID-HERE');
   ```
5. Open `https://YOUR-VERCEL-DOMAIN/admin.html` and sign in with that email and password.

Only the UUID of users explicitly added to `admin_users` is authorised. Do not expose your Supabase database password or service-role key.

## 4. Deploy to Vercel through GitHub
1. Upload the **contents** of this folder to the root of your GitHub repository. `index.html`, `admin.html`, `supabase-config.js` and `vercel.json` must be at the repository root.
2. In Vercel, import/redeploy that GitHub repository.
3. Framework Preset: **Other**.
4. Root Directory: `./` (or the folder containing `index.html` if you intentionally use a subfolder).
5. Build Command: leave empty.
6. Output Directory: leave empty or `.` if required.
7. Deploy. Vercel should publish `index.html` as the homepage and `admin.html` as the admin page.

## 5. Use the dashboard
- Visit `/admin.html` and sign in.
- Add cake name, category, price, description, availability and photo.
- Click **Save and publish**. The photo uploads to Supabase Storage and the cake record is saved in Supabase.
- Edit or delete existing cakes from the table.
- Public website catalogue reads from the same database, so successful changes become visible to visitors after refresh.

## Important production notes
- This version implements a product catalogue/admin dashboard, not online checkout or order management. Customer ordering currently opens WhatsApp; online payments and order tracking are Phase 2.
- The storage bucket is public so product images can be displayed without login. Upload/update/delete operations remain restricted to authorised admins by RLS.
- Supabase free-plan quotas, inactivity/pause rules and current pricing can change; review the plan before relying on it for a business.
- Configure a custom domain and test login, uploads, public catalogue visibility and admin permissions before announcing the site.
- Back up your catalogue and project settings regularly.


## Customer enquiries (new)
1. In Supabase SQL Editor, run `supabase-enquiries-migration.sql` once.
2. Keep your existing `supabase-config.js` values. Do not replace them with placeholders.
3. Upload the updated `index.html` and `admin.html` to the root of your GitHub repository and push to `main`.
4. Vercel will redeploy. Test a custom enquiry and a catalogue enquiry; both should appear in Admin → Customer enquiries.

The public website can insert enquiries but cannot read them. Only authenticated users listed in `admin_users` can view and update enquiry statuses. WhatsApp opens after the enquiry is saved.
