# XenzioProject

Full-stack proxy subscription control panel built with React, Netlify Functions, and Supabase. HAPP is the supported client target.

## Included
- Supabase email/password authentication
- Dashboard, proxy node registry, access-key management, HAPP integration page
- Netlify subscription endpoint validates SHA-256 access-key hashes server-side
- Subscription response contains active proxy share URIs
- Supabase RLS policies and admin role helper
- Responsive dark dashboard

## Important scope
This project manages legitimate proxy subscriptions and network routing. It does not modify Free Fire memory, inject code into the game process, bypass anti-cheat, or provide aimbot/ESP features.

## 1. Create Supabase project
1. Create a project at https://supabase.com/dashboard.
2. Open SQL Editor and run `supabase/schema.sql`.
3. Register your operator account through the app.
4. In SQL Editor, promote that account:
   `update public.profiles set role='admin' where email='YOUR_ADMIN_EMAIL';`
5. Sign out and sign in again.

## 2. Configure local environment
Copy `.env.example` to `.env` and fill:
- `VITE_SUPABASE_URL`
- `VITE_SUPABASE_ANON_KEY`
- `SUPABASE_URL`
- `SUPABASE_SERVICE_ROLE_KEY`
- `SITE_URL`

The service-role key is server-only. Never prefix it with `VITE_`.

## 3. Install and run
```bash
npm install
npm run dev
```

## 4. Netlify deployment
1. Push this project to your Git provider.
2. Import the repository in Netlify.
3. Build command: `npm run build`
4. Publish directory: `dist`
5. Functions directory: `netlify/functions`
6. Add all environment variables from `.env.example` in Netlify Site configuration.
7. Deploy the site.

Netlify deployment is a real external action. Review environment variables and database policies before publishing.

## 5. Add a proxy node
In Proxy Servers, add:
- Name and location
- Protocol
- A valid share URI such as `vless://...` or `trojan://...`

The proxy endpoint must already exist and accept connections. This dashboard does not provision VPS servers or create upstream proxy infrastructure.

## 6. Generate a subscription
1. Open Access Keys and create a key.
2. Copy the token immediately. Only its SHA-256 hash is stored.
3. Subscription URL:
   `https://YOUR-SITE.netlify.app/api/subscription?token=YOUR_TOKEN`
4. In HAPP, tap `+` → subscription URL → paste → save.

HAPP's supported URI schemes include VLESS, VMess, SOCKS, Trojan, and Shadowsocks. Check current HAPP documentation for the exact client version and advanced metadata support.

## Production hardening before public launch
- Add admin-only database policies for node and key mutations. The SQL helper uses the `profiles.role` field.
- Add rate limiting and abuse controls to the subscription endpoint.
- Add a secure admin-only server function for key creation/revocation if non-admin users should not manage keys.
- Add billing and quota enforcement if selling subscriptions.
- Configure a custom domain and HTTPS.
- Monitor function logs and subscription fetch volume.
