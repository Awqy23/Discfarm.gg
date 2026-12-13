# DiscFarm.gg
An interactive Minecraft-inspired collectible disc platform.

## Current frontend
Animated landing page, collector dashboard, Disc Studio, customizable finishes, badge workshop, saved designs, profiles, Print Lab, 2400px PNG export, and quick navigation (Ctrl+K). Community lists contain no invented collectors. Local studio works without sign-in.

## Account service (prepared; not connected)
Users enter a unique username and password, never a personal email address. Supabase Auth internally uses a deterministic alias (lowercase username + @login.discfarm.invalid). No messages are intended to be sent to these aliases. Supabase handles password hashing and authentication; passwords must not be stored in app database rows, logs or browser local storage. Without a real recovery channel, forgotten-password recovery is unavailable.

### Dedicated deployment checklist
- Use a separate Supabase project. Do not run this SQL in Glow Friends or another application database.
- Enable password auth and signup, disable email confirmation, anonymous sign-ins, phone and other providers, and configure a minimum password length of 12. Set rate limits and bot protection before opening public registration. If CAPTCHA is enabled, integrate its token flow before activation. Do not expose a mail-based recovery flow for internal aliases.
- Run backend/setup.sql in a fresh dedicated database. It constrains login aliases, binds claims to authenticated IDs and aliases, and protects immutable usernames and owner-only design updates. Only publicly intended design data belongs in the design column.
- Add the project URL and publishable key (never a secret or service-role key) in backend/config.js. Verify the pinned client version is available, and review dependency integrity.
- Before enabling public registration, test account creation, duplicate names including case variants, concurrent claims, anonymous writes, cross-account updates, login alias changes, sign-out, and public read-only profiles. Check database security advisors and Auth abuse protection.
- Real statistics and authoritative official badge issuance still require server-side implementation.

The backend has not been deployed or integration-tested. Do not interpret the local UI as a reservation or verified Minecraft account. Minecraft account ownership is not verified by a DiscFarm username. The site uses the GitHub Pages frontend; use main / (root) for deployment.
