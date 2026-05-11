# Angular Dashboard Spec

This file defines the minimal Angular frontend.

Read this file when working on `frontend/`.

---

## 1. Purpose

Build a small operational dashboard connected to the Flask API.

The dashboard is a supporting element. It should demonstrate the ability to work with Angular and connect it to a Python/Flask backend. It does not need to be visually elaborate.

---

## 2. Priority

Angular is high-value but should not block core database operations.

Minimum acceptable version:

- Angular project exists;
- application starts locally;
- it calls the Flask API;
- it displays instance status and backup summary.

If Angular is time-consuming, keep it minimal. A working simple dashboard is better than a half-finished complex UI.

---

## 3. Required views

Minimum:

1. Instance list
   - instance ID;
   - engine;
   - role;
   - status;
   - health;
   - last backup time.

2. Backup list or summary
   - engine;
   - database;
   - created time;
   - status.

3. Health summary
   - API health;
   - number of healthy/degraded/down instances.

Optional:

- instance detail;
- replication status;
- alert summary;
- buttons for backup and restore validation.

---

## 4. API integration

Use environment configuration for API base URL.

Example:

```typescript
export const environment = {
  apiBaseUrl: 'http://localhost:5000'
};
```

Do not hardcode production URLs.

Use Angular services for API calls:

```text
src/app/services/instances.service.ts
src/app/services/backups.service.ts
src/app/services/health.service.ts
```

---

## 5. UI principles

- clean, minimal, professional;
- prioritize operational clarity over decoration;
- show loading and error states;
- avoid complex state management unless necessary;
- avoid heavy styling libraries unless already configured;
- do not make production-grade security claims.

---

## 6. Suggested components

```text
InstanceListComponent
BackupListComponent
HealthSummaryComponent
StatusBadgeComponent
```

---

## 7. Testing

Minimum:

- component renders with mocked API data;
- service builds correct API URLs;
- errors are displayed clearly.

---

## 8. Documentation

Update README with:

- how to start frontend;
- expected API URL;
- screenshot or textual description;
- limitations.

Example commands:

```bash
make api-run
make frontend-run
```

The current development proxy targets `http://127.0.0.1:5000`; update
`frontend/proxy.conf.json` if the API port is changed.
