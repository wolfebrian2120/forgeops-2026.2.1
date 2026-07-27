# ForgeRock Directory Services (DS) Container Image

This repository builds a **ForgeRock Directory Services (DS)** container image used as the **stateful data backbone** of the ForgeRock Identity Platform.

Directory Services provides:

* User identity data
* Configuration data
* Core Token Service (CTS)
* Replication and persistence guarantees

This is a **runtime service image** intended to run continuously in Kubernetes.

---

## Purpose and Scope

This image exists to:

* Provide a hardened, repeatable DS runtime
* Support Kubernetes-based deployments
* Enable secure, FIPS-aligned operation
* Serve as the authoritative data store for AM, IDM, and related services

This repository builds the **DS container image only**.

Cluster topology, replication membership, secrets, and initialization are handled by **deployment repositories**, not at image build time.

---

## Baseline Container Source (Shared vs Iron Bank)

The base image for this build is defined by the variable:

```
DS_BASELINE_REPO
```

### Shared Registry Example

```text
${SHARED_AWS_ACCOUNT}.dkr.ecr.${SHARED_AWS_REGION}.amazonaws.com/forgerock/pingds:8.0.2
```

### Iron Bank Example (Correct)

Organizations operating in regulated or disconnected environments may source the baseline image from **Iron Bank**.

The correct Iron Bank image for ForgeRock Directory Services is:

```bash
docker pull registry1.dso.mil/ironbank/pingds:v8.0.2
```

#### Important Notes

* The Iron Bank namespace is `ironbank/forgerock`
* The product image name is **`pingdirectory`**
* Iron Bank tags **do not use a `v` prefix**

#### Recommended Mirroring Pattern

Iron Bank images should be mirrored into an organization-controlled registry before use:

```bash
docker pull registry1.dso.mil/ironbank/forgerock/pingds:8.0.2
docker tag registry1.dso.mil/ironbank/forgerock/pingds:8.0.2 \
  <local-registry>/forgerock/pingds:8.0.2
docker push <local-registry>/forgerock/pingds:8.0.2
```

`DS_BASELINE_REPO` should reference the **local mirror**, not Iron Bank directly.

No Dockerfile or CI/CD pipeline changes are required when switching between shared or Iron Bank–sourced baselines.

---

## What This Image Provides

The DS container image:

* Extends a baseline image that already includes:

  * ForgeRock Directory Services binaries
  * Required JVM and OS dependencies
* Applies organization-specific hardening and defaults
* Preserves compatibility with:

  * CTS
  * Identity repositories
  * Replication topologies

This image does **not**:

* Embed environment-specific data
* Contain secrets
* Define replication membership at build time

---

## Dockerfile Behavior (High Level)

The DS Dockerfile is intentionally conservative and minimal.

Typical responsibilities include:

* Inheriting from the DS baseline image
* Copying supporting configuration or helper scripts (if present)
* Enforcing filesystem permissions compatible with non-root execution
* Preserving expected directory layout for:

  * data
  * config
  * keystores

All runtime-sensitive artifacts are injected later by the deployment pipeline.

---

## Build and CI/CD Overview

The image is built using **GitLab CI/CD** and a shared container pipeline component.

Key characteristics:

* Build context: `containers/ds`
* Dockerfile: `containers/ds/Dockerfile`
* Build argument:

  ```
  --build-arg DS_BASELINE_REPO=${DS_BASELINE_REPO}
  ```
* Runner requirement: `privileged`
* Image is pushed to the organization’s container registry using an assumed role

Pipeline stages typically include:

* `build-artifacts`
* `build`
* `test`
* `push`

Static analysis and vulnerability scanning behavior is governed by the shared pipeline component configuration.

---

## Image Naming and Registry

The resulting image is pushed to an organization-controlled registry, for example:

```text
${TENANT_AWS_ACCOUNT}.dkr.ecr.${AWS_REGION}.amazonaws.com/forgerock/pingdirectory
```

Registry naming, tagging, and promotion strategy are controlled via CI/CD variables and downstream processes.

---

## Runtime Expectations

At runtime, the DS container expects:

* Persistent volumes for data and logs
* File-based secrets mounted by Kubernetes:

  * keystore (`keystore.bcfks`)
  * keystore PIN (`keystore.pin.bcfks`)
  * directory manager password
  * monitor user password
* Environment variables defining:

  * instance role (CTS, IdRepo, etc.)
  * replication configuration
  * JVM tuning parameters

None of these are embedded in the image itself.

---

## Operational Characteristics

Directory Services has several important runtime characteristics:

* Startup order matters: DS must be healthy before AM or IDM start
* Replication configuration is environment-specific
* Keystore handling differs from AM and IDM:

  * keystore and PIN are file-based
  * truststore handling is intentionally minimal
* Write permissions are tightly constrained

These behaviors are intentional and align with ForgeRock guidance and hardened deployment patterns.

---

## Common Failure Points

* **Baseline version mismatch** with AM or IDM
* **Incorrect keystore or PIN format**
* **Missing or misconfigured persistent volume claims**
* **Replication misconfiguration**
* **Attempting runtime writes to hardened filesystem paths**

Most DS failures surface early and should be treated as configuration errors, not image defects.

---

## Local Build (Debug Only)

```bash
docker build \
  --build-arg DS_BASELINE_REPO=<baseline-image> \
  -t forgerock/pingdirectory:local \
  -f containers/ds/Dockerfile \
  containers/ds
```

The baseline image must be accessible from the local environment.

---

## Upgrade Guidance

1. Mirror or update the desired baseline image
2. Update `DS_BASELINE_REPO`
3. Build and scan the image
4. Validate:

   * DS startup
   * replication compatibility
   * CTS behavior
5. Promote through the organization’s standard registry lifecycle
6. Upgrade dependent services (AM, IDM) as required

DS upgrades should be planned deliberately — this service is **stateful and foundational**.

---

## Files of Interest

* `containers/ds/Dockerfile` — DS image overlay logic
* `.gitlab-ci.yml` — CI pipeline entrypoint
* `templates/variables.yml` — build-time variable contract
* `README.md` — this document

