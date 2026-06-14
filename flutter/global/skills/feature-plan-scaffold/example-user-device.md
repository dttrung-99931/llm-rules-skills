# Example: user device after login

Reference for how requirement and plan split worked in a Flutter/GetX repo.

## Requirement file (user-owned)

Path: `.cursor/plans/requirements/user-device-after-login.md`

```markdown
# Implement create user device after login successfully

## Description

We need to create user device after users login successfully.
There will be 2 points we need to do

- In SettingController.loadSettings, we need setup device id
  + We need to create SecureStorageService { deviceId (get,set)}
  + Add SettingController.setUpDeviceId()
  + Rename loadSettings => init, then add setUpDeviceId to init()

- Create user device with the device_id and fcm_token. If existing, update the fcm token
  + Create SettingController.upsertUserDevice ...
  + Add upsertUserDevice to SettingController.init, with if (logged in)

Here is the supabase user device sql
...
```

## Plan file (agent-owned)

Path: `.cursor/plans/user-device-after-login.plan.md`

Agent added:

| Section | Why |
|---------|-----|
| Scope: FCM null, migration skipped | User chose via clarifying questions |
| Mermaid flow | Showed hook via `GlobalController.init` → no LoginController change |
| Supabase constants only | DB migration out of scope |
| SecureStorageService + uuid deps | Expanded requirement bullet into files + binding |
| UserDeviceService layer | Project rule: service/dto, not logic in controller |
| Caller list for `loadSettings` → `init` | Exploration found 4 call sites |
| Idempotency note | `init()` runs 2–3× at cold start |
| Test plan | Not in original requirement |

## Todo split (5 tasks)

1. Supabase constants
2. Secure storage + GlobalBinding
3. UserDeviceService + SettingBinding
4. SettingController methods + rename
5. Update all callers

## Iteration loop

1. User edits **requirement** (e.g. add FCM token later)
2. User asks to re-plan → agent updates **plan** only
3. User approves → agent implements todos from plan frontmatter
