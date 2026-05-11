# Configuration Management Spec

This file defines lightweight Puppet/configuration-management examples.

Read this file when working on `puppet/` or configuration-management documentation.

---

## 1. Purpose

The project uses Docker Compose for local execution.

The `puppet/` directory exists to demonstrate awareness of declarative configuration management patterns used in database platform operations.

Do not make Puppet the primary deployment mechanism.

---

## 2. Required files

```text
puppet/
  README.md
  manifests/postgres.pp
  manifests/mysql.pp
  manifests/exporters.pp
  templates/postgresql.conf.erb
  templates/my.cnf.erb
```

---

## 3. Scope

Puppet samples should model:

- database package/service/config concepts;
- PostgreSQL configuration file template;
- MySQL configuration file template;
- exporter configuration;
- service restart relationships.

They do not need to be executable in the local Docker Compose workflow.

---

## 4. Style rules

- keep manifests readable;
- avoid large Puppet modules;
- no secrets;
- conservative defaults;
- comments explaining that these are illustrative samples.

---

## 5. Documentation

`puppet/README.md` should explain:

- Docker Compose is used for the local lab runtime;
- Puppet samples illustrate configuration-management thinking;
- what each manifest models;
- limitations.

---

## 6. Acceptance criteria

Configuration-management awareness is demonstrated when:

- sample manifests exist;
- templates exist;
- README explains the purpose;
- docs do not imply production deployment readiness.
