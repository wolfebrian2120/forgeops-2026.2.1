# ForgeRock AMSTER Container Image

This repository builds a **ForgeRock AMSTER** container image used for **Access Management (AM) configuration import and export**.

AMSTER is not a runtime service.
It is an **administrative utility** used to apply, version, and migrate AM configuration across environments.

---

## Purpose and Scope

This image exists to:

* Package AMSTER tooling in a repeatable container
* Support **configuration-as-code** workflows for AM
* Enable deterministic import/export of AM configuration
* Integrate cleanly with Kubernetes- and CI/CD-driven deployments

This repository builds the **AMSTER image only**.
Execution and orchestration occur in deployment repositories.

---

## Baseline Container Source (Shared vs Iron Bank)

The base image for this build is defined by:

```
AMSTER_BASELINE_REPO
```

### Shared Registry Example

```text
${SHARED_AWS_ACCOUNT}.dkr.ecr.${SHARED_AWS_REGION}.amazonaws.com/forgerock/amster-base:v8.0.2
```

### Iron Bank Example (Supported)

Organizations operating in regulated or disconnected environments may instead source the baseline image from **Iron Bank**, for example:

```bash
docker pull registry1.dso.mil/ironbank/pingamster:v8.0.2
```

In this model:

1. The Iron Bank image is pulled from `registry1.dso.mil`
2. The image is **mirrored into the organization’s local registry**
3. `AMSTER_BASELINE_REPO` is updated to reference the **local mirror**

No Dockerfile changes are required to switch baseline sources.

---

## What This Image Provides

The AMSTER container image:

* Extends a baseline image that already includes AMSTER binaries
* Adds organization-specific overlays and defaults
* Ensures a predictable execution environment for:

  * configuration export
  * configuration import
  * environment promotion workflows

This image does **not**:

* Run continuously
* Expose network services
* Persist state

---

## Dockerfile Behavior (High Level)

The `Dockerfile` is intentionally minimal and predictable.

Typical responsibilities include:

* Inheriting from the AMSTER baseline image
* Copying supporting scripts or profiles (if present)
* Ensuring file permissions are compatible with non-root execution
* Preserving a clean working directory for AMSTER execution

All sensitive material (keys, credentials, config archives) is provided **at runtime**, not baked into the image.

---

## Build and CI/CD Overview

The image is built using **GitLab CI/CD**, following the same pattern as other ForgeRock utility images.

Key characteristics:

* Build context: `containers/amster`
* Dockerfile: `containers/amster/Dockerfile`
* Build argument:

  ```
  --build-arg AMSTER_BASELINE_REPO=${AMSTER_BASELINE_REPO}
  ```
* Runner requirement: `privileged`
* Image is pushed to the organization’s container registry using an assumed role

Pipeline stages typically include:

* `build-artifacts`
* `build`
* `test`
* `push`

Static analysis jobs may be disabled depending on the shared pipeline component configuration.

---

## Image Naming and Registry

The resulting image is pushed to an organization-controlled registry, for example:

```
${TENANT_AWS_ACCOUNT}.dkr.ecr.${AWS_REGION}.amazonaws.com/forgerock/amster
```

Naming and registry location are controlled entirely by CI/CD variables.

---

## Runtime Expectations

At runtime, the AMSTER image expects:

* SSH keys or credentials (mounted as files)
* Configuration archives (ZIP or directory-based)
* Environment variables defining:

  * AM endpoint
  * authentication credentials
  * execution mode (import vs export)

None of these are included in the image itself.

---

## Common Usage Patterns

Typical AMSTER usage includes:

* Exporting configuration from a source environment
* Importing configuration into a target environment
* Validating configuration drift
* Supporting blue/green or promotion-based deployments

These actions are normally orchestrated by:

* Kubernetes Jobs
* CI/CD pipelines
* Administrative automation scripts

---

## Common Failure Points

* **Baseline mismatch**: AMSTER version does not match target AM version
* **Credential handling**: missing or improperly mounted SSH keys
* **Configuration drift**: importing incompatible configuration between environments
* **Permissions**: runtime user cannot access mounted files

AMSTER failures are usually deterministic and traceable to input, not the image.

---

## Local Build (Debug Only)

```bash
docker build \
  --build-arg AMSTER_BASELINE_REPO=<baseline-image> \
  -t forgerock/amster:local \
  -f containers/amster/Dockerfile \
  containers/amster
```

The baseline image must be accessible from the local environment.

---

## Upgrade Guidance

1. Update `AMSTER_BASELINE_REPO` to the desired version
2. Build and scan the image
3. Validate compatibility with the target AM version
4. Promote through the organization’s standard registry lifecycle

AMSTER versions should **track AM versions closely**.

---

## Files of Interest

* `containers/amster/Dockerfile` — AMSTER image overlay
* `.gitlab-ci.yml` — CI pipeline entrypoint
* `templates/variables.yml` — build-time variable contract
* `README.md` — this document
