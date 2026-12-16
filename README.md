# BUSS512 live classroom website

## Start locally

1. Install Node.js 18+ (no npm packages required).
2. In this folder run:

   `node server.js`

3. Open `http://localhost:3000` in a browser. Choose Lecturer View and enter the same lecturer key on the welcome page.
4. Students use `http://localhost:3000/?session=4826&role=student` (localhost only works on the same computer).
5. For students on other devices, deploy this folder to an HTTPS-enabled Node.js host. Generate the QR image for the *real public student URL* using `python generate_qr.py 'https://your-host/?session=4826&role=student'` (requires Python `qrcode` package). Restart if needed.

## Important notes

- Lecturer View's interface is not access control; server-side lecturer endpoints require the configured secret key. Do not publish the key.
- Session state is stored in server memory; a restart clears answers and slide state. For persistent or multi-server production deployment, replace the in-memory store with a shared database and authentication for lecturers.
- Students are anonymous, with a random tab-scoped token. Closing the tab clears the token. It is not an anti-cheating or formal assessment system.
- Marks: 2 for correct on first attempt, 1 for correct on second, 0 otherwise. Written answers are self-assessed against a suggested response.
- The QR image bundled in this package points to https://wisuttorn.github.io/sabrina/?session=4826&role=student.
- Run a single server process for a session. The server supports multiple concurrent browser clients using Server-Sent Events.
- Student Back/Next navigates independently. Follow Lecturer returns to the presenter's slide. Lecturer controls slide synchronisation and answer reveal.

## GitHub Pages deployment note

The supplied QR code opens the GitHub Pages address above. However, **GitHub Pages hosts static files only** and cannot run the included `server.js` Node.js backend. Uploading the site to GitHub Pages by itself will show the pages but live responses, answer submissions, reveal controls, and slide synchronisation will not work.

For live classroom features, deploy the Node.js server to a server host with HTTPS, and serve this site from that same host; regenerate the QR code to that live URL. Alternatively, replace the `/api/*` calls in `app.js` with calls to a hosted realtime backend and configure CORS and lecturer authentication. The current package has not been connected to the GitHub Pages site.

The Subject Coordinator line appears only on the welcome page, not in the slide header.

## Lecturer password

Select Lecturer View and enter `Buss512Buss512` (case-sensitive). The server checks this password for lecturer actions. You can override the default by setting `LECTURER_KEY` in the server environment. For a public deployment, replace this shared password with a stronger secret and proper lecturer authentication. A static GitHub Pages upload cannot validate this password or run live classroom features.

## GitHub Pages password fallback

On `wisuttorn.github.io`, the lecturer password `Buss512Buss512` is now checked locally in the browser to avoid the missing `/api/verify` endpoint error. This is a **convenience gate, not secure authentication**: a technically knowledgeable visitor can inspect the JavaScript and find the password. Do not use this for confidential data or assume lecturer content is protected. Live responses, slide sync, and answer reveal still require a real hosted backend. On the Node.js server, the password is verified server-side.

## New course cover page

The first page is a large-text BUSS512 course cover with Subject Coordinator: Dr. Sabrina Chong underneath the subject name. The next page is the Topic 1 welcome with QR code, followed by 25 teaching slides. The coordinator is displayed on the course cover only.

## Masked lecturer password entry

The Lecturer View now uses a password dialog (`index.html`) with `type="password"`, replacing the visible JavaScript `prompt()` previously in `app.js`. The default is `Buss512Buss512` and is case-sensitive. The password field clears after a failed attempt. GitHub Pages still performs only client-side checking and cannot securely protect lecturer access.

## December update: welcome QR and lecturer notes

The Topic 1 welcome page displays the QR code linking to `https://wisuttorn.github.io/sabrina/?session=4826&role=student`. Lecturer notes have been removed from teaching slides. Lecturer answer reveal and anonymous results controls remain.

## Presenter icon and slide following

The text Lecturer View and Student View buttons were removed. A lock icon beside the AUT logo opens password-protected presenter access. Scanning the QR opens the course cover directly. The presenter can broadcast the cover, topic welcome, and all 25 slides; student devices following the presenter update when the server broadcasts slide changes. Back and Next switch students to independent navigation; Follow Lecturer rejoins.

**Important:** GitHub Pages alone does not run the server, so slide following will not work on `wisuttorn.github.io` until a real-time backend is deployed and connected. The files in this package provide the Node.js server implementation for deployment elsewhere.

## Shared question screens and live choices

Presenter and student see the same teaching slide and question/answer options. The presenter sees an additional anonymous response panel. Student radio/matching choices are sent on change, **before Submit**, to `/api/select`; submissions are separately tracked by `/api/submit`. Only the presenter sees the class aggregate. This requires the included Node.js backend; GitHub Pages alone cannot receive selections or broadcast slides. Text fields show only a typing indicator until the student submits, avoiding broadcasting incomplete text.
