
**`VARIABLES.md`**

# ForgeRock Kubernetes Deployment – CI/CD Variable Reference

This document defines **all CI/CD variables required by the ForgeRock Kubernetes deployment repository**.

It is the **authoritative reference** for:

* Variable purpose
* Variable type (Environment vs File)
* Where each variable is rendered in the repository
* Which components consume each variable

If a variable exists in GitLab CI/CD, it must be documented here.

---

## Variable Classification

Variables are grouped into the following categories:

1. Platform / Infrastructure
2. ForgeRock Application Secrets (Environment Variables)
3. ForgeRock Application Secrets (File-Based)
4. Identity Gateway (IG)
5. Ingress / TLS
6. Monitoring / Observability
7. Git / Automation
8. AWS / Account Context

---

## 1. Platform / Infrastructure Variables

| Variable              | Type     | Description                                     |
| --------------------- | -------- | ----------------------------------------------- |
| `CLUSTER_NAME`        | Variable | Name of the target EKS cluster                  |
| `CLUSTER_NAMESPACE`   | Variable | Kubernetes namespace used for deployment        |
| `INGRESS_HOSTNAME`    | Variable | External FQDN for the ForgeRock platform        |
| `OPENSEARCH_ENDPOINT` | Variable | OpenSearch endpoint used by platform components |

---

## 2. ForgeRock – AM (Access Management) Secrets (Env Vars)

Injected as **environment variables**.

| Variable                                                    | Description                            | Consumed By |
| ----------------------------------------------------------- | -------------------------------------- | ----------- |
| `AM_AUTHENTICATION_SHARED_SECRET`                           | Shared authentication secret           | AM          |
| `AM_ENCRYPTION_KEY`                                         | Encryption key for AM internal secrets | AM          |
| `AM_OIDC_CLIENT_SUBJECT_IDENTIFIER_HASH_SALT`               | Salt for OIDC subject hashing          | AM          |
| `AM_PASSWORDS_AMADMIN_CLEAR`                                | Cleartext amAdmin password (bootstrap) | AM          |
| `AM_PROMETHEUS_PASSWORD`                                    | Prometheus monitoring password         | AM          |
| `AM_SELFSERVICE_LEGACY_CONFIRMATION_EMAIL_LINK_SIGNING_KEY` | Legacy self-service signing key        | AM          |
| `AM_SESSION_STATELESS_ENCRYPTION_KEY`                       | Stateless session encryption key       | AM          |
| `AM_SESSION_STATELESS_SIGNING_KEY`                          | Stateless session signing key          | AM          |

---

## 3. ForgeRock – AM Secrets (File-Based)

Injected as **GitLab File variables** and written to disk.

| Variable           | Target Path              | Description           |
| ------------------ | ------------------------ | --------------------- |
| `AM_KEYSTORE`      | `apps/am/keystore.bcfks` | AM keystore           |
| `AM_KEYSTORE_PASS` | `apps/am/.storepass`     | Keystore password     |
| `AM_KEY_PASS`      | `apps/am/.keypass`       | Private key password  |
| `AM_USERNAME`      | `apps/am/username`       | AM bootstrap username |

---

## 4. ForgeRock – AMSTER Secrets

| Variable            | Type | Target Path              |
| ------------------- | ---- | ------------------------ |
| `AMSTER_ID_RSA`     | File | `apps/amster/id_rsa`     |
| `AMSTER_ID_RSA_PUB` | File | `apps/amster/id_rsa.pub` |

---

## 5. ForgeRock – Directory Services (DS) Secrets

### Environment Variables

| Variable                         | Description                   |
| -------------------------------- | ----------------------------- |
| `AM_STORES_APPLICATION_PASSWORD` | DS application store password |
| `AM_STORES_CTS_PASSWORD`         | CTS store password            |
| `AM_STORES_USER_PASSWORD`        | User store password           |

### File-Based Secrets

| Variable           | Target Path             | Description                                 |
| ------------------ | ----------------------- | ------------------------------------------- |
| `DS_KEYSTORE`      | `ds/keystore.bcfks`     | DS keystore                                 |
| `DS_KEYSTORE_PIN`  | `ds/keystore.pin.bcfks` | Keystore PIN                                |
| `DS_PW_DIRMANAGER` | `ds/dirmanager.pw`      | Directory Manager password                  |
| `DS_PW_MONITOR`    | `ds/monitor.pw`         | Monitor user password                       |
| `DS_MONITOR_PASS`  | N/A                     | Monitor credential (legacy / compatibility) |

---

## 6. ForgeRock – IDM Secrets

### Environment Variables

| Variable                         | Description                       |
| -------------------------------- | --------------------------------- |
| `OPENIDM_ADMIN_PASSWORD`         | IDM admin password                |
| `OPENIDM_KEYSTORE_PASSWORD`      | IDM keystore password             |
| `IDM_PROVISIONING_CLIENT_SECRET` | IDM provisioning client secret    |
| `IDM_RS_CLIENT_SECRET`           | IDM resource server client secret |

### File-Based Secrets

| Variable            | Target Path                |
| ------------------- | -------------------------- |
| `IDM_KEYSTORE`      | `apps/idm/keystore.bcfks`  |
| `IDM_PW_PROMETHEUS` | Prometheus credential file |

---

## 7. Identity Gateway (IG) Secrets

| Variable           | Type | Target Path          |
| ------------------ | ---- | -------------------- |
| `IG_KEYSTORE`      | File | IG keystore          |
| `IG_KEYSTORE_PASS` | File | IG keystore password |

---

## 8. Truststore / TLS Variables

These are **shared across multiple components**.

| Variable          | Type | Target Path               | Description                                   |
| ----------------- | ---- | ------------------------- | --------------------------------------------- |
| `TRUSTSTORE`      | File | `base-cdm/cacerts`        | Shared platform truststore                    |
| `TRUSTSTORE_PASS` | File | `base-cdm/truststore.pin` | Truststore password                           |
| `APP_TLS_KEY`     | File | `ingress/tls.key`         | Ingress TLS private key (must be unencrypted) |
| `APP_TLS_CRT`     | File | `ingress/tls.crt`         | Ingress TLS certificate                       |

---

## 9. Git / Automation Variables

| Variable        | Type     | Description                 |
| --------------- | -------- | --------------------------- |
| `GIT_USER`      | Variable | Git username for automation |
| `GIT_USER_PASS` | Variable | Git password / token        |

---

## 10. AWS / Account Context Variables

| Variable             | Type     | Description                          |
| -------------------- | -------- | ------------------------------------ |
| `TENANT_AWS_ACCOUNT` | Variable | AWS account hosting the tenant       |
| `SHARED_AWS_ACCOUNT` | Variable | AWS account hosting shared resources |
| `AWS_PARTITION`      | Variable | `aws` or `aws-us-gov`                |
| `AWS_REGION`         | Variable | AWS region                           |
| `SHARED_AWS_REGION`  | Variable | Shared account region                |



