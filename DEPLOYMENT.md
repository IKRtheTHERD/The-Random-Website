# ByteForge — Deployment Guide (Cloudflare + Supabase)

## Step 1 — Set Up Supabase Database

1. Go to [supabase.com](https://supabase.com) → Create a new project
2. Go to **SQL Editor** in your Supabase dashboard
3. Paste the entire contents of [`supabase-schema.sql`](./supabase-schema.sql) and click **Run**
4. This creates all tables, RLS policies, indexes, and seeds promo codes

---

## Step 2 — Get Your Supabase Keys

In your Supabase project → **Settings → API**:
- Copy **Project URL** → `NEXT_PUBLIC_SUPABASE_URL`
- Copy **anon / public key** → `NEXT_PUBLIC_SUPABASE_ANON_KEY`
- Copy **service_role / secret key** → `SUPABASE_SERVICE_ROLE_KEY`

---

## Step 3 — Configure Environment Variables Locally

```bash
# Copy the example file
cp .env.example .env.local

# Edit .env.local and fill in:
# NEXT_PUBLIC_SUPABASE_URL
# NEXT_PUBLIC_SUPABASE_ANON_KEY
# SUPABASE_SERVICE_ROLE_KEY
# GEMINI_API_KEY
```

---

## Step 4 — Test Locally

```bash
npm run dev
```

Open http://localhost:3000 and test:
- [ ] Product images load (Unsplash)
- [ ] Cart persists after page refresh
- [ ] Promo code `BYTE10` works (try in cart)
- [ ] Checkout saves order (check Supabase dashboard → Table Editor → orders)
- [ ] AI Advisor generates recommendations (needs GEMINI_API_KEY)

---

## Step 5 — Deploy to Cloudflare Pages

### Option A — Cloudflare Pages (Recommended)

1. Push your project to **GitHub** (make sure `.env.local` is in `.gitignore` ✓)

2. Go to [Cloudflare Dashboard](https://dash.cloudflare.com) → **Pages → Create a project → Connect to Git**

3. Select your repository, then configure:
   - **Framework preset:** `Next.js`
   - **Build command:** `npm run build`  
   - **Build output directory:** `.next`

4. Click **Environment variables** and add all variables from `.env.example`:
   ```
   NEXT_PUBLIC_SUPABASE_URL    = https://xxx.supabase.co
   NEXT_PUBLIC_SUPABASE_ANON_KEY = eyJ...
   SUPABASE_SERVICE_ROLE_KEY   = eyJ...
   GEMINI_API_KEY              = your_key
   APP_URL                     = https://your-project.pages.dev
   ```

5. Click **Save and Deploy**

> **Note:** Cloudflare Pages uses the `@cloudflare/next-on-pages` adapter automatically for Next.js projects. API routes run as Edge Functions.

### Option B — Cloudflare Workers (Full SSR)

If you need full server-side rendering:

```bash
# Install the adapter
npm install --save-dev @opennextjs/cloudflare wrangler

# Build for Cloudflare Workers
npx @opennextjs/cloudflare build

# Preview locally with Wrangler
npx wrangler pages dev

# Deploy
npx wrangler pages deploy
```

Create `wrangler.toml`:
```toml
name = "byteforge"
compatibility_date = "2024-01-01"
compatibility_flags = ["nodejs_compat"]

[vars]
APP_URL = "https://byteforge.pages.dev"
```

Add secrets via Wrangler CLI:
```bash
wrangler secret put NEXT_PUBLIC_SUPABASE_URL
wrangler secret put NEXT_PUBLIC_SUPABASE_ANON_KEY
wrangler secret put SUPABASE_SERVICE_ROLE_KEY
wrangler secret put GEMINI_API_KEY
```

---

## Step 6 — Configure Custom Domain (Optional)

In Cloudflare Pages → your project → **Custom domains** → Add your domain.
Cloudflare will automatically handle SSL.

Update `APP_URL` environment variable to your custom domain.

---

## What Was Fixed (Summary)

| # | Bug | Status |
|---|-----|--------|
| 1 | Product images broken (Unsplash not whitelisted) | ✅ Fixed |
| 2 | `output: 'standalone'` for Cloud Run instead of Cloudflare | ✅ Fixed |
| 3 | AMD Ryzen 5 5500 socket wrong (AM5 → AM4) | ✅ Fixed |
| 4 | App title was "My Google AI Studio App" | ✅ Fixed |
| 5 | Checkout pre-filled with fake user data | ✅ Fixed |
| 6 | Star rating always showed 5 stars | ✅ Fixed |
| 7 | Unused imports causing lint warnings | ✅ Fixed |
| 8 | Missing CSS animations (animate-spin-slow, animate-fade-in) | ✅ Fixed |
| 9 | Navbar dropdowns didn't close on outside click | ✅ Fixed |
| 10 | Cart lost on page refresh | ✅ Fixed (localStorage) |
| 11 | Orders not saved anywhere | ✅ Fixed (Supabase) |
| 12 | Promo codes hardcoded in frontend | ✅ Fixed (Supabase + API) |

## New Files Created

| File | Purpose |
|------|---------|
| `lib/supabase.ts` | Browser Supabase client |
| `lib/supabase-server.ts` | Server-only Supabase client (API routes) |
| `app/api/orders/route.ts` | POST — saves orders to Supabase |
| `app/api/promo/route.ts` | POST — validates promo codes via Supabase |
| `supabase-schema.sql` | Database schema — paste into Supabase SQL editor |
| `DEPLOYMENT.md` | This file |
