# Optional cloud accounts and saves

Guest play continues to save progress in the current browser. Cloud accounts use Supabase Auth and a `player_saves` table with row-level security so a signed-in player can access only their own save.

## Set up the Supabase project

1. Create a Supabase project.
2. In **SQL Editor**, run [`supabase/schema.sql`](./supabase/schema.sql).
3. In **Authentication → Providers → Email**, enable email/password sign-in, turn off email confirmation, and set the minimum password length to at least 10. The game uses a synthetic `@users.chirandbird.app` address derived from each username; no email address is collected, and confirmation or password-reset emails cannot work.
4. Copy the project URL and its public **publishable** key (or legacy `anon` key) into `url` and `anonKey` in [`supabase-config.js`](./supabase-config.js).
5. Commit and publish the configuration change. Never put a `service_role` or secret key in this static site.

Usernames are case-insensitive, 3–20 letters/numbers/underscores. Passwords must be at least 10 characters; use a unique passphrase rather than a short PIN. Forgotten passwords cannot be recovered because accounts do not collect email addresses.

On account creation, the current guest save is copied to the new account. Logging into an existing account loads its cloud save; guest progress remains stored separately on that device and returns after logout. While signed in, game progress is saved locally and synced to Supabase. If the cloud is unavailable, the local save remains available and the game reports the sync failure.

The browser is an untrusted client: players can modify their own save data. Row-level security prevents one account from reading or overwriting another account's row, but the client-side game economy is not cheat-proof.
