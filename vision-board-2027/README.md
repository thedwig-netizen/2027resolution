# 2027 Vision Board

A responsive, forest-green and warm-cream visual vision board. The public page shows goal cards, photos, milestone descriptions, completion progress, and a detail view. The owner signs in with a private email magic link to add goals, add milestones, mark milestones complete, and upload cover/milestone photos.

## Included starter goals

- **Master the music: Send Me a Rose** — record a video playing “Send Me a Rose” on Pipa.
- **Reach JLPT N1 Level** — build Japanese fluency; one starter milestone is marked complete.
- **Find a Summer Internship！！！** — explore opportunities and apply thoughtfully.
- **Keep growing on the ice** — record the skating journey and celebrate progress.

## 1. Configure Supabase (one-time setup)

The site is already pointed at the Supabase project URL and browser-safe publishable key supplied in the earlier conversation. The publishable key is intended to be public; never put a Supabase `service_role` or secret key in this website.

1. Open the Supabase project dashboard.
2. Go to **SQL Editor**, create a query, paste all of `supabase.sql`, and run it. This creates the goals/milestones tables, public-read/owner-write policies, and the public photo bucket.
3. Go to **Authentication → URL Configuration**. Add the final website URL (for local testing, `http://localhost:8000`) to the allowed redirect URLs.
4. Go to **Authentication → Providers → Email** and keep email OTP/magic-link sign-in enabled.
5. Go to **Authentication → Users** and create/invite the one owner account. Disable public sign-ups in **Authentication → Settings** so visitors cannot create accounts. Only the invited owner should be able to sign in.
6. In **Authentication → Users**, copy the owner's UUID if you want to insert the starter content directly into the cloud database. Otherwise, the page shows its local starter preview until you add cloud goals while signed in.

### Optional: seed the four starter goals into Supabase

The four goals are included as a local preview in `app.js`. To persist them in the cloud before using the editor, replace `YOUR_OWNER_USER_UUID` in `seed.sql` with the owner's UUID from Authentication → Users, then run `seed.sql` in SQL Editor. Run it only once to avoid duplicate starter cards.

## 2. Preview locally

From this folder, run a simple local web server:

```bash
python3 -m http.server 8000
```

Then open `http://localhost:8000`. Opening `index.html` directly with `file://` may prevent authentication redirects from working correctly.

## 3. Publish

This is a static site; no build step is required.

- **Netlify:** drag the whole `vision-board-2027` folder (or the ZIP contents) into Netlify's deploy area.
- **GitHub Pages:** upload the folder contents to a repository and enable Pages for the main branch/root.

After publishing, add the exact public URL to Supabase's allowed redirect URLs. Share the public site URL with viewers. The public board is read-only; only the owner account can make changes.

## Notes

- Photos are uploaded to the `vision-photos` Supabase Storage bucket. Use JPG, PNG, WebP, or GIF; maximum 10 MB per photo.
- The skating-goal card currently has a designed placeholder rather than the original skating photo. The screenshots available from the earlier conversation were screenshots of the website UI, not the skating photo itself. Upload the skating image through **Edit my board → Upload cover photo** after the site is connected, or send the original image again to have it bundled as the initial cover.
- If the cloud tables are not configured yet, the four starter goals still render as a visual preview. Changes made before sign-in are not cross-device synchronized.
