# ForgeRock Identity Management (IDM) Container Image

This repository builds a **ForgeRock Identity Management (IDM)** container image used to provide **provisioning, workflow, reconciliation, and identity lifecycle management** within the ForgeRock Identity Platform.

IDM is a **runtime application service** and is expected to run continuously in Kubernetes.

---

## Purpose and Scope

This image exists to:

* Provide a hardened, repeatable IDM runtime
* Support Kubernetes-based deployments
* Enable secure, FIPS-aligned operation
* Integrate with Directory Services (DS) and Access Management (AM)

This repository builds the **IDM container image only**.

Environment configuration, secrets, data sources, and workflows are injected later by deployment repositories.

---

## Baseline Container Source (Shared vs Iron Bank)

The base image for this build is defined by the variable:

```
IDM_BASELINE_REPO
```

### Shared Registry Example

```text
${SHARED_AWS_ACCOUNT}.dkr.ecr.${SHARED_AWS_REGION}.amazonaws.com/forgerock/idm-base:8.0.1_3
```

### Iron Bank Example (Supported)

Organizations operating in regulated or disconnected environments may source the baseline image from **Iron Bank**, for example:

```bash
docker pull registry1.dso.mil/ironbank/forgerock/pingidm:8.0.1_3
```

#### Important Notes

* The Iron Bank namespace is `ironbank/forgerock`
* The product image name is **`pingidm`**
* Iron Bank tags **do not use a `v` prefix**

#### Recommended Mirroring Pattern

Iron Bank images should be mirrored into an organization-controlled registry before use:

```bash
docker pull registry1.dso.mil/ironbank/forgerock/pingidm:8.0.1_3
docker tag registry1.dso.mil/ironbank/forgerock/pingidm:8.0.1_3 \
  <local-registry>/forgerock/pingidm:8.0.1_3
docker push <local-registry>/forgerock/pingidm:8.0.1_3
```

`IDM_BASELINE_REPO` should reference the **local mirror**, not Iron Bank directly.

No Dockerfile or CI/CD pipeline changes are required when switching baseline sources.

---

## What This Image Provides

The IDM container image:

* Extends a baseline image that already includes:

  * ForgeRock IDM binaries
  * Required JVM and OS dependencies
* Applies organization-specific hardening and defaults
* Preserves compatibility with:

  * Directory Services (user and system stores)
  * Access Management (OAuth2 / OIDC integration)
  * AMSTER-driven configuration flows

This image does **not**:

* Contain environment-specific workflows
* Embed secrets or credentials
* Define connector endpoints at build time

---

## Dockerfile Behavior (High Level)

The IDM Dockerfile is intentionally minimal and predictable.

Typical responsibilities include:

* Inheriting from the IDM baseline image
* Copying configuration scaffolding or helper scripts (if present)
* Enforcing filesystem permissions for non-root execution
* Preserving expected directory layout for:

  * configuration
  * keystores
  * workflow artifacts

All sensitive material is provided at runtime.

---

## Build and CI/CD Overview

The image is built using **GitLab CI/CD** and a shared container pipeline component.

Key characteristics:

* Build context: `containers/idm`
* Dockerfile: `containers/idm/Dockerfile`
* Build argument:

  ```
  --build-arg IDM_BASELINE_REPO=${IDM_BASELINE_REPO}
  ```
* Runner requirement: `privileged`
* Image is pushed to the organization’s container registry using an assumed role

Pipeline stages typically include:

* `build-artifacts`
* `build`
* `test`
* `push`

Static analysis and vulnerability scanning are governed by the shared pipeline component configuration.

---

## Image Naming and Registry

The resulting image is pushed to an organization-controlled registry, for example:

```text
${TENANT_AWS_ACCOUNT}.dkr.ecr.${AWS_REGION}.amazonaws.com/forgerock/pingidm
```

Registry naming, tagging, and promotion are controlled via CI/CD variables and downstream workflows.

---

## Runtime Expectations

At runtime, the IDM container expects:

* Connectivity to Directory Services (user store, CTS)
* File-based secrets mounted by Kubernetes:

  * keystore (`keystore.bcfks`)
* Environment variables defining:

  * admin credentials
  * keystore password
  * OAuth2 client secrets
  * connector credentials
* Access to persistent storage if workflows or audit logs require it

None of these are embedded in the image itself.

---

## Operational Characteristics

IDM has several notable runtime behaviors:

* Startup order matters: DS and AM must be available before IDM is fully functional
* Keystore handling differs from AM and DS:

  * keystore is file-based
  * keystore password is provided via environment variable
* Truststore handling is intentionally minimal and differs from AM
* Workflow and connector behavior is entirely configuration-driven

These behaviors are intentional and align with ForgeRock deployment guidance.

---

## Common Failure Points

* **Baseline version mismatch** with AM or DS
* **Incorrect keystore password**
* **Connector misconfiguration**
* **OAuth2 client secret mismatch**
* **Attempting to write to hardened filesystem paths**

IDM failures are usually configuration-driven and surface early in logs.

---

## Local Build (Debug Only)

```bash
docker build \
  --build-arg IDM_BASELINE_REPO=<baseline-image> \
  -t forgerock/pingidm:local \
  -f containers/idm/Dockerfile \
  containers/idm
```

The baseline image must be accessible from the local environment.

---

## Upgrade Guidance

1. Mirror or update the desired baseline image
2. Update `IDM_BASELINE_REPO`
3. Build and scan the image
4. Validate:

   * IDM startup
   * connector health
   * OAuth2 integration with AM
5. Promote through the organization’s standard registry lifecycle

IDM versions should track AM and DS versions closely.

---

## Files of Interest

* `containers/idm/Dockerfile` — IDM image overlay logic
* `.gitlab-ci.yml` — CI pipeline entrypoint
* `templates/variables.yml` — build-time variable contract
* `README.md` — this document

