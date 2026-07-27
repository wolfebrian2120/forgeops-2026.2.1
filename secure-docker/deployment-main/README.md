# ForgeRock Kubernetes Deployment

This repository defines a **pipeline-driven Kubernetes deployment** for the full ForgeRock Identity Platform using **Kustomize** and **GitLab CI/CD**.

It is a **deployment repository**, not a build repository. All images are assumed to already exist in container registries. This repository controls **how**, **when**, and **in what order** those images are deployed.

---

## Scope

This repository covers deployment of the **full ForgeRock stack**, including:

* Directory Services (DS)

  * CTS
  * Identity Repository
  * LDIF Importer
* Access Management (AM)
* Identity Management (IDM)
* AMSTER (import/export tooling)
* Identity Gateway (IG)
* UI components
* Ingress and TLS
* Prometheus integration

Component inclusion is controlled via Kustomize overlays.
---

## Platform Quirks (Read This First)

These behaviors are **by design**, but non-obvious:

* **DS keystore**

  * Mounted strictly as files (`keystore.bcfks` and `keystore.pin.bcfks`)
* **IDM keystore**

  * Uses a file-based keystore
  * Uses an *environment variable* for the keystore password
* **AM keystore**

  * Uses separate **store password** and **key password**
* **IDM truststore**

  * Does *not* consume a truststore password from a variable or file
* **DS truststore**

  * Does not map truststore files in the same way AM and IDM do
* **Ingress TLS**

  * The NGINX ingress certificate **must**:

    * Be specified in both TLS parameters
    * Use an **unencrypted private key**
    * Match the `INGRESS_HOSTNAME`

These quirks explain why variable handling differs between components. Do not normalize them unless you are prepared to maintain the divergence.

---

## Deployment Order (Mandatory)

Deployments must follow this order. The pipeline enforces it.

1. **Base CDM**

   ```
   conf_yaml/${DEPLOY_FOLDER}/base-cdm
   ```
2. **Directory Services**

   ```
   conf_yaml/${DEPLOY_FOLDER}/ds
   ```
3. **Applications**

   ```
   conf_yaml/${DEPLOY_FOLDER}/apps
   ```
4. **Identity Gateway**

   ```
   conf_yaml/${DEPLOY_FOLDER}/ig
   ```
5. **Ingress / Prometheus**

Directory Services readiness gates all application deployment.

---

## Manual Deployment (Debug Only)

Manual deployment mirrors the pipeline and should only be used for debugging:

```bash
kubectl apply -k conf_yaml/${DEPLOY_FOLDER}/base-cdm
kubectl apply -k conf_yaml/${DEPLOY_FOLDER}/ds
kubectl apply -k conf_yaml/${DEPLOY_FOLDER}/apps
```

The pipeline exists to avoid this.

---

## Image Resolution

The file:

```
conf_yaml/image-defaulter/kustomization.yaml
```

defines **image repository replacement rules**.

All manifests use **logical image names** (`am`, `ds`, `idm`, etc.). These are replaced at deploy time based on CI/CD variables. No environment hard-codes image paths.

---

## CI/CD Variable Model

All configuration is driven by **GitLab CI/CD variables**.
Variables are resolved and written into `conf_yaml/${DEPLOY_FOLDER}` during pipeline execution.

---

### Group Variables

Inherited from GitLab group scope:

| Variable             | Description                                     |
| -------------------- | ----------------------------------------------- |
| `SHARED_AWS_ACCOUNT` | AWS account hosting shared images and resources |
| `AWS_PARTITION`      | `aws` or `aws-us-gov`                           |
| `AWS_REGION`         | AWS region (e.g. `us-gov-west-1`)               |

---

### Project Variable Rules

* Variables **must** be environment-scoped
* Variables **must** be masked
* Secrets **must not** exist in Git

---

## Secrets – Environment Variables

These are injected as Kubernetes environment variables.

| Variable                                                    | Repo Path                         | Containers |
| ----------------------------------------------------------- | --------------------------------- | ---------- |
| `AM_AUTHENTICATION_SHARED_SECRET`                           | `apps/secrets.am-env-secrets`     | am         |
| `AM_ENCRYPTION_KEY`                                         | `apps/secrets.am-env-secrets`     | am         |
| `AM_OIDC_CLIENT_SUBJECT_IDENTIFIER_HASH_SALT`               | `apps/secrets.am-env-secrets`     | am         |
| `AM_PASSWORDS_AMADMIN_CLEAR`                                | `apps/secrets.am-env-secrets`     | am         |
| `AM_SELFSERVICE_LEGACY_CONFIRMATION_EMAIL_LINK_SIGNING_KEY` | `apps/secrets.am-env-secrets`     | am         |
| `AM_SESSION_STATELESS_ENCRYPTION_KEY`                       | `apps/secrets.am-env-secrets`     | am         |
| `AM_SESSION_STATELESS_SIGNING_KEY`                          | `apps/secrets.am-env-secrets`     | am         |
| `IDM_PROVISIONING_CLIENT_SECRET`                            | `apps/secrets.amster-env-secrets` | am, idm    |
| `IDM_RS_CLIENT_SECRET`                                      | `apps/secrets.amster-env-secrets` | am, idm    |
| `AM_STORES_APPLICATION_PASSWORD`                            | `ds/secrets.ds-env-secrets`       | am, ds     |
| `AM_STORES_CTS_PASSWORD`                                    | `ds/secrets.ds-env-secrets`       | am, ds     |
| `AM_STORES_USER_PASSWORD`                                   | `ds/secrets.ds-env-secrets`       | am, ds     |
| `OPENIDM_ADMIN_PASSWORD`                                    | `apps/secrets.idm-env-secrets`    | idm        |
| `OPENIDM_KEYSTORE_PASSWORD`                                 | `apps/secrets.idm-env-secrets`    | idm        |

---

## Secrets – File-Based Variables

These must be defined as **GitLab “File” variables**.

| Variable            | Target Path               | Containers  |
| ------------------- | ------------------------- | ----------- |
| `AM_KEYSTORE`       | `apps/am/keystore.bcfks`  | am          |
| `AM_KEYSTORE_PASS`  | `apps/am/.storepass`      | am          |
| `AM_KEY_PASS`       | `apps/am/.keypass`        | am          |
| `AM_USERNAME`       | `apps/am/username`        | am          |
| `AMSTER_ID_RSA`     | `apps/amster/id_rsa`      | amster      |
| `AMSTER_ID_RSA_PUB` | `apps/amster/id_rsa.pub`  | amster      |
| `DS_KEYSTORE`       | `ds/keystore.bcfks`       | ds          |
| `DS_KEYSTORE_PIN`   | `ds/keystore.pin.bcfks`   | ds          |
| `DS_PW_DIRMANAGER`  | `ds/dirmanager.pw`        | ds, am, idm |
| `DS_PW_MONITOR`     | `ds/monitor.pw`           | ds          |
| `IDM_KEYSTORE`      | `apps/idm/keystore.bcfks` | idm         |
| `TRUSTSTORE`        | `base-cdm/cacerts`        | am, ds, idm |
| `TRUSTSTORE_PASS`   | `base-cdm/truststore.pin` | am, ds, idm |
| `APP_TLS_KEY`       | `ingress/tls.key`         | ingress     |
| `APP_TLS_CRT`       | `ingress/tls.crt`         | ingress     |

---

## Other Required Variables

| Variable            | Description                          |
| ------------------- | ------------------------------------ |
| `INGRESS_HOSTNAME`  | External FQDN for the platform       |
| `CLUSTER_NAMESPACE` | Namespace mapped to `K8_NAMESPACE`   |
| `CLUSTER_NAME`      | EKS cluster name                     |
| `DEPLOY_FOLDER`     | Overlay name (`dev`, `test`, `prod`) |

---

## Variable Injection Flow

At deployment time, the pipeline:

1. Reads CI/CD variables
2. Writes secrets into `conf_yaml/${DEPLOY_FOLDER}`
3. Runs `envsubst` across manifests
4. Generates Kubernetes secrets via Kustomize
5. Applies manifests in enforced order

No secrets are mounted dynamically at runtime.

