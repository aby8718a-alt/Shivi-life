# SHIVI LIFE — project review build

SHIVI LIFE is a React Native / Expo app by Shivi AI Ventures. This archive contains the reviewed source project, not a published or production-tested app.

## Setup

1. Install Node.js LTS and dependencies: `npm ci`.
2. Copy `.env.example` to `.env`.
3. Set the Supabase project URL and **publishable** key in `.env`:
   - `EXPO_PUBLIC_SUPABASE_URL=https://YOUR_PROJECT_REF.supabase.co`
   - `EXPO_PUBLIC_SUPABASE_PUBLISHABLE_KEY=YOUR_PUBLISHABLE_KEY`
4. Set `EXPO_PUBLIC_AUTH_REDIRECT_URL` to a redirect URI that is registered in Supabase Auth → URL Configuration. The example is `shivilife://reset-password`; for web testing, use the actual HTTPS URL of the deployed app instead.
5. In Supabase Auth → URL Configuration, add the exact redirect URI to Redirect URLs. Configure the Site URL to the real SHIVI LIFE app URL, not the Shivi AI Ventures marketing website.
6. Start the app: `npx expo start --web` or `npx expo start`.

## Important Supabase notes

- Keep `service_role` and all secret keys out of the app and out of source control.
- Confirm Row Level Security is enabled on `shivi_profiles`, `shivi_expenses`, `shivi_reminders`, and `shivi_notes`, with user-owned policies based on `auth.uid() = user_id`.
- The app uses `shivi_expenses` and `shivi_profiles`. The reminders, notes, AI assistant, documents, and planner screens are not implemented yet.
- Configure email confirmation templates and the allowed redirect URLs before testing signup and password recovery.

## Password recovery

The app now sends password recovery with an explicit redirect URL, listens for Supabase's `PASSWORD_RECOVERY` event, and displays a new-password form. The redirect URI must be registered in Supabase and must open this app. A dashboard setting alone cannot make an arbitrary Codespaces preview URL a reliable native deep link.

## Verification status

The source was reviewed and updated. Dependency installation (`npm ci`) timed out in the build environment, so TypeScript checking and an Expo build could not be completed here. Test on a device/browser after installing dependencies and configuring `.env`.
