# BUSS512 live classroom website

## Start locally

1. Install Node.js 18+ (no npm packages required).
2. In this folder run:

   `LECTURER_KEY='choose-a-private-long-password' node server.js`

3. Open `http://localhost:3000` in a browser. Choose Lecturer View and enter the same lecturer key on the welcome page.
4. Students use `http://localhost:3000/?session=4826&role=student` (localhost only works on the same computer).
5. For students on other devices, deploy this folder to an HTTPS-enabled Node.js host. Generate the QR image for the *real public student URL* using `python generate_qr.py 'https://your-host/?session=4826&role=student'` (requires Python `qrcode` package). Restart if needed.

## Important notes

- Lecturer View's interface is not access control; server-side lecturer endpoints require the configured secret key. Do not publish the key.
- Session state is stored in server memory; a restart clears answers and slide state. For persistent or multi-server production deployment, replace the in-memory store with a shared database and authentication for lecturers.
- Students are anonymous, with a random tab-scoped token. Closing the tab clears the token. It is not an anti-cheating or formal assessment system.
- Marks: 2 for correct on first attempt, 1 for correct on second, 0 otherwise. Written answers are self-assessed against a suggested response.
- The QR image bundled in this package points to localhost, and must be regenerated for your deployed address.
- Run a single server process for a session. The server supports multiple concurrent browser clients using Server-Sent Events.
- Student Back/Next navigates independently. Follow Lecturer returns to the presenter's slide. Lecturer controls slide synchronisation and answer reveal.
