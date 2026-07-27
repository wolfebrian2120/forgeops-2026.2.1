# ForgeRock Identity Gateway (IG) Container Image

This repository builds a **ForgeRock Identity Gateway (IG)** container image used to provide **policy enforcement, request mediation, and API gateway functionality** for the ForgeRock Identity Platform.

Identity Gateway is a **runtime edge service** and is expected to run continuously in Kubernetes.

---

## Purpose and Scope

This image exists to:

* Provide a hardened, repeatable IG runtime
* Support Kubernetes-based deployments
* Enable secure, FIPS-aligned operation
* Act as the enforcement and integration layer in front of protected applications and APIs

This repository builds the **IG container image only**.

Routing configuration, secrets, certificates, and upstream integrations are injected later by deployment repositories.

---

## Baseline Container Source (Shared vs Iron Bank)

The base image for this build is defined by the variable:

```
IG_BASELINE_REPO
```

### Shared Registry Example

```text
${SHARED_AWS_ACCOUNT}.dkr.ecr.${SHARED_AWS_REGION}.amazonaws.com/forgerock/pingig:v2025.11.0_1
```

### Iron Bank Example (Supported)

Organizations operating in regulated or disconnected environments may source the baseline image from **Iron Bank**, for example:

```bash
docker pull registry1.dso.mil/ironbank/pingig:v2025.11.0_1
```

#### Important Notes

* The Iron Bank namespace is `ironbank/forgerock`
* The product image name is **`pinggateway`**
* Iron Bank tags **do not use a `v` prefix**

#### Recommended Mirroring Pattern

Iron Bank images should be mirrored into an organization-controlled registry before use:

```bash
docker pull registry1.dso.mil/ironbank/forgerock/pingig:v2025.11.0_1
docker tag registry1.dso.mil/ironbank/forgerock/pingig:v2025.11.0_1 \
  <local-registry>/forgerock/pingig:v2025.11.0_1
docker push <local-registry>/forgerock/pingig:v2025.11.0_1
```

`IG_BASELINE_REPO` should reference the **local mirror**, not Iron Bank directly.

No Dockerfile or CI/CD pipeline changes are required when switching baseline sources.

---

## What This Image Provides

The IG container image:

* Extends a baseline image that already includes:

  * ForgeRock Identity Gateway binaries
  * Required JVM and OS dependencies
* Applies organization-specific hardening and defaults
* Preserves compatibility with:

  * Access Management (AM)
  * OAuth2 / OIDC protected resources
  * Backend APIs and applications

This image does **not**:

* Contain routing or policy configuration
* Embed certificates or private keys
* Define upstream application endpoints at build time

---

## Dockerfile Behavior (High Level)

The IG Dockerfile is intentionally minimal and predictable.

Typical responsibilities include:

* Inheriting from the IG baseline image
* Copying scaffolding directories or helper scripts (if present)
* Enforcing filesystem permissions for non-root execution
* Preserving expected directory layout for:

  * routes
  * keystores
  * trust material

All sensitive artifacts are injected at runtime.

---

## Build and CI/CD Overview

The image is built using **GitLab CI/CD** and a shared container pipeline component.

Key characteristics:

* Build context: `containers/ig`
* Dockerfile: `containers/ig/Dockerfile`
* Build argument:

  ```
  --build-arg IG_BASELINE_REPO=${IG_BASELINE_REPO}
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
${TENANT_AWS_ACCOUNT}.dkr.ecr.${AWS_REGION}.amazonaws.com/forgerock/pingig:v2025.11.0_1
```

Registry naming, tagging, and promotion strategy are controlled via CI/CD variables and downstream workflows.

---

## Runtime Expectations

At runtime, the IG container expects:

* Route and policy configuration mounted into the container
* File-based secrets mounted by Kubernetes:

  * keystore
  * truststore
  * TLS certificates (if terminating TLS)
* Environment variables defining:

  * AM endpoints
  * OAuth2 client configuration
  * logging and monitoring behavior
* Network connectivity to:

  * Access Management
  * protected backend services

None of these are embedded in the image itself.

---

## Operational Characteristics

Identity Gateway has several important runtime characteristics:

* IG typically starts **after AM**, but may be deployed independently
* Configuration is evaluated at startup and on reload, not dynamically inferred
* Keystore and truststore handling is file-based
* TLS termination may occur:

  * at IG
  * upstream (ingress / load balancer)
  * or both, depending on deployment design

These behaviors are intentional and align with ForgeRock gateway design.

---

## Common Failure Points

* **Baseline version mismatch** with AM
* **Invalid or missing route configuration**
* **OAuth2 client misconfiguration**
* **Truststore not containing required CAs**
* **Attempting runtime writes to hardened filesystem paths**

Most IG failures are configuration-driven and immediately visible in logs.

---

## Local Build (Debug Only)

```bash
docker build \
  --build-arg IG_BASELINE_REPO=<baseline-image> \
  -t forgerock/pinggateway:local \
  -f containers/ig/Dockerfile \
  containers/ig
```

The baseline image must be accessible from the local environment.

---

## Upgrade Guidance

1. Mirror or update the desired baseline image
2. Update `IG_BASELINE_REPO`
3. Build and scan the image
4. Validate:

   * gateway startup
   * route loading
   * OAuth2 enforcement with AM
5. Promote through the organization’s standard registry lifecycle

IG versions should track AM versions closely.

---

## Files of Interest

* `containers/ig/Dockerfile` — IG image overlay logic
* `.gitlab-ci.yml` — CI pipeline entrypoint
* `templates/variables.yml` — build-time variable contract
* `README.md` — this document


