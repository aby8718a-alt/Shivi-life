# SHIVI LIFE v0.2 — Expo + Supabase starter

Premium light/dark theme, multilingual onboarding, Supabase email/password authentication, password reset, profile greeting, expense entry and personal expense list.

## Setup
1. Install Node.js LTS.
2. Run `npm install`.
3. Copy `.env.example` to `.env` and add the Supabase project URL and **publishable** key from Supabase Project Settings → API.
4. Run `npx expo start` and scan the QR code using Expo Go.

Never put a Supabase `service_role` or secret key in the app. The client uses the publishable key and database Row Level Security.

## Current implementation
- Email/password sign-up and sign-in via Supabase Auth.
- Password reset email request.
- Theme toggle (light/dark).
- UI language selection for Hindi, English, Bengali, Marathi, Tamil, Telugu, Gujarati, Kannada, Malayalam, Punjabi and Urdu. Translation coverage is being expanded screen by screen.
- Expense insert/list from `public.shivi_expenses`.
- Reminders, AI assistant, document tools and native notifications are UI roadmap items, not implemented yet.

## Supabase schema already provisioned
`shivi_profiles`, `shivi_expenses`, `shivi_reminders`, `shivi_notes`; RLS enabled with user ownership policies. The app currently uses `shivi_expenses`.

## Important launch checks
- Enable leaked-password protection in Supabase Auth.
- Configure email confirmation and deep links before production mobile release.
- Add privacy policy, account deletion, data export, abuse controls, age-appropriate protections and app-store disclosures.
- Test with real devices and multiple accounts before launch.

## Project files
- `PRODUCT_BLUEPRINT.md` — product scope and phased roadmap.
- `database-schema.sql` — reference schema used for the first database foundation.
- `.env` — prefilled with the project's Supabase URL and publishable key for this starter. The publishable key is intended for client apps; do not add secret/service-role keys here.
