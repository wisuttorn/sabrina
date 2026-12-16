# BUSS512: Complete rebuilt website

This is a fresh GitHub Pages website, not a patch of the previous versions. It uses the supplied AUT and AACSB logos, 25 slides, anonymous formative questions, and Supabase REST polling every 2.5 seconds. **No Node.js server is needed.**

## Setup (required)
1. Sign into Supabase project `lelzirnuedupipddgazw`.
2. Open **SQL Editor**, paste `setup.sql`, and run it once. Do not run it on a different production database without reviewing it. It creates two new tables and purpose-built RPC functions.
3. Verify the Project URL and publishable key in `config.js` against your Supabase dashboard. Only a publishable key is used. Never use a secret or service-role key in GitHub Pages.
4. Upload **index.html, app.js, style.css, config.js, student-qr.png, AUT_Logo_New.jpg, AACSB-seal-horz.png** to the GitHub repository's **publishing root**, not a nested folder. You may include README.md; do not upload SQL unless you want to store it as source documentation.
5. Wait for GitHub Pages deployment and open `https://wisuttorn.github.io/sabrina/`.
6. Lecturer clicks the lock icon next to AUT and enters the initial password `Buss512Buss512`. Students scan the QR on the Topic Welcome page, without login.
7. Test with two devices. When the lecturer changes slides, students in Follow Lecturer mode move to the same slide within approximately 2.5 seconds. Students can use Back/Next independently and return with Follow Lecturer. The lecturer sees live selected answers and submitted answers on question slides.

## Important notes
- The SQL setup has **not been run** on your project, and this package has **not been deployed or live-tested** against Supabase. Browser and SQL integration require testing after installation.
- The initial password is known in this conversation; replace it with a strong secret before real use. In Supabase SQL Editor, run: `update public.buss512_sessions set passhash=crypt('YOUR-NEW-LONG-PASSWORD',gen_salt('bf')) where code='4826';` and use your new password. Avoid sharing it with students.
- Student submissions use a random per-tab token and no names. This is a formative activity system, not a secure examination platform. A student can reset their token by clearing session storage; the two-attempt limit is not cheat-proof.
- Supabase requests are polled every 2.5 seconds rather than using Realtime WebSockets. Large classes may generate many API calls; test expected class size and project limits before lectures.
- Responses remain in Supabase until reset. The database function `buss512_present` can clear them with `reset_all=true`, but this version does not expose a reset button in the UI.
- `setup.sql` includes `security definer` functions for controlled access and RLS on tables. For production use, review rate limiting, function grants, and abuse prevention, especially for anonymous public access.
- The website link and QR are configured for the existing GitHub Pages URL and session 4826.
