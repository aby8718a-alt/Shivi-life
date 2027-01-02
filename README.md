# SHIVI FIELD PRO

SHIVI FIELD PRO is a role-based field-work app for Sales Agents, Collection Agents, Team Leaders (TLs), Managers and Super Admins. It is built with Expo, React Native and Supabase.

## Product rules

- Hindi and English only.
- Separate role-based workspaces and access.
- No approval-request workflow.
- No continuous or live employee location tracking.
- Location metadata is intended only for customer visit proof captured by the user.
- Agents can work independently or join a team.
- Team members can join using a team code or invite link; team owners can manage membership and rotate or disable invite codes.
- Offline capture must clearly show pending, synced and failed states; offline payment records are not confirmed until server sync succeeds.

## Implemented foundation

The current development branch includes the role-aware workspace shell, customer add/list/history foundation, lead and collection entry flows, team creation and joining, Team Room chat and reporting, team member management, CSV import/export, activity summaries, an initial route-planner screen, and an offline write queue with retry/pending indicators.

These are implementation foundations, not a claim that every workflow is production-ready. Each module must pass role-specific, permission, error-handling and real-device tests before being marked complete.

## Backend and security

The app uses the existing Supabase project. The mobile client must use only a publishable/anon key. Never add a service-role key or other secret to this repository or the client app. Role permissions must be enforced by server-side policies and functions, not by trusting client-side role selection.

## Run locally

1. Install Node.js 20 LTS.
2. Run `npm ci`.
3. Run `npm run typecheck`.
4. Run `npx expo start` for device testing.

## Android build

The EAS preview profile produces an installable APK:

```bash
npx eas-cli build --platform android --profile preview
```

The production profile produces an Android App Bundle:

```bash
npx eas-cli build --platform android --profile production
```

A successful cloud build is not a substitute for installing and testing the APK on a physical Android device. Production release also requires privacy, terms, support, data export/deletion, security and store-compliance checks.

## Remaining release gates

Complete and verify Excel/XLSX import and mapping, road-network route optimization, map pins and fuel calculation, GPS-stamped visit proof, payment receipt/reconciliation, attendance, day closing, complaints, reliable offline sync, notifications, complete bilingual coverage, RLS/security review, and role-by-role Android device testing.

See `FIELD_PRO_ROADMAP.md` and `ROLE_BASED_IMPLEMENTATION.md` for detailed scope and acceptance criteria.
