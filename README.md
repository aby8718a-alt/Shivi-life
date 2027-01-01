# SHIVI LIFE

SHIVI LIFE is a Hindi-first, multilingual daily-life companion by Shivi AI Ventures, built with Expo, React Native and Supabase.

## Current MVP features

- Supabase email/password sign-up, sign-in, sign-out and password recovery
- Hindi-first interface with language selection and light/dark appearance
- Home dashboard
- Expense entry and recent expense list
- Personal reminders with completion status
- Private notes with delete
- Offline basic calculator (addition, subtraction, multiplication, division and percentage)
- Profile preferences
- User-owned database rows protected by Supabase Row Level Security

The AI assistant, document upload/PDF workflows, voice features, push notifications, family sharing and paid plans are not part of this MVP. They require separate provider, privacy, cost and store-compliance work.

## Backend

The app is configured to use the existing Shivi AI Ventures Supabase project in ap-south-1. The mobile client uses only a Supabase publishable key. Never add a service-role or secret key to this repository or client app.

Optional local overrides can be placed in an untracked `.env` file using `.env.example` as a template.

The following tables are present and have RLS enabled with authenticated owner-scoped policies:
- `shivi_profiles`
- `shivi_expenses`
- `shivi_reminders`
- `shivi_notes`

## Run locally

1. Install Node.js 20 LTS.
2. Run `npm ci`.
3. Run `npm run typecheck`.
4. Run `npx expo start` for device testing or `npx expo start --web` for web testing.

## Android build

The EAS configuration includes a preview profile that produces an installable APK:

```bash
npx eas-cli login
npx eas-cli build --platform android --profile preview
```

A production Android App Bundle can be built with:

```bash
npx eas-cli build --platform android --profile production
```

A GitHub Actions workflow also builds a debug APK on pushes to `main` and stores it as a short-lived workflow artifact. A debug APK is for testing, not Play Store release. An Expo/EAS account and Android signing credentials are required for a production-signed release. No paid build or store submission is initiated automatically.

## Password recovery

Register the actual app redirect URI in Supabase Auth → URL Configuration. For web deployments, set `EXPO_PUBLIC_AUTH_REDIRECT_URL` to the deployed app URL and add it to the allowed Redirect URLs. For native builds, register the `shivilife://reset-password` deep link.

## Privacy and release checklist

Before public release, publish a privacy policy, terms, support/grievance contact and a working data export/account deletion flow. Test signup, email confirmation, password recovery, data isolation, Android device behavior and accessibility. Do not market this MVP as fully production-ready until those checks and store requirements are complete.


## SHIVI FIELD PRO transition

The approved product direction is SHIVI FIELD PRO for Collection Agents, Sales Agents and General Field Executives. The first implementation commit adds a Field Pro workspace with work-mode selection, a manual planned-distance petrol estimator (distance / bike mileage × petrol price), and a separate daily budget input. This is an early UI foundation only: Excel/XLSX import, geocoding, road-network route optimization, maps, GPS photo proof, customer visit storage, follow-up notifications, report export, offline sync, manager dashboards and SOS are not yet implemented or verified. See `FIELD_PRO_ROADMAP.md` for the staged scope and release gates.
