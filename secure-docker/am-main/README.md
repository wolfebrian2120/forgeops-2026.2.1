# ForgeRock AM Container Image

This repository builds a **ForgeRock Access Management (AM)** container image.

This image is **not built from scratch**. It layers environment- or organization-specific behavior and configuration on top of a **baseline AM container**, which may originate from either:

* a **shared internal registry**, or
* **Iron Bank**, mirrored into an organization’s local container registry.

---

## Baseline Container Source (Shared vs Iron Bank)

The base image for this build is defined by the variable:

```
AM_BASELINE_REPO
```

### Shared Registry Example

```text
${SHARED_AWS_ACCOUNT}.dkr.ecr.${SHARED_AWS_REGION}.amazonaws.com/forgerock/am-base:v8.0.2
```

### Iron Bank Example (Supported)

Organizations operating in regulated or disconnected environments may instead source the baseline image from **Iron Bank**, for example:

```bash
docker pull registry1.dso.mil/ironbank/pingam:v8.0.2
```

In this model:

1. The Iron Bank image is pulled from `registry1.dso.mil`
2. The image is **mirrored into the organization’s local registry** (e.g., ECR, Harbor, Artifactory)
3. `AM_BASELINE_REPO` is updated to reference the **local mirror**, not Iron Bank directly

This allows the **same Dockerfile and CI/CD pipeline** to be used regardless of whether the baseline originates from Iron Bank or a shared internal build.

No Dockerfile changes are required to switch sources — only the baseline image reference changes.

---

## What This Image Changes

The `Dockerfile` extends the baseline AM image and applies the following customizations:

* Installs `git` using `dnf`
* Preserves native XUI code for OAuth2 flows by copying:

  ```
  ${CATALINA_HOME}/webapps/am/XUI → ${CATALINA_HOME}/webapps/am/OAuth2_XUI
  ```
* Deploys the **CDK profile** configuration into:

  ```
  ${FORGEROCK_HOME}/cdk/config
  ```
* Deploys helper scripts:

  * `*.sh` → `${FORGEROCK_HOME}/`
  * `setenv.sh` → `${CATALINA_HOME}/bin`
* Applies hardened filesystem permissions under `${FORGEROCK_HOME}`
* Recreates `${AM_HOME}/config/services` to enforce the expected service layout

The following JVM property is set to enable file-based configuration overlays:

```bash
FBC_BASE_PATHS="-Dcom.forgerock.am.fileconfig.basepaths=/home/forgerock/base/config/services,/home/forgerock/cdk/config/services"
```

---

## Build and CI/CD Overview

The image is built using **GitLab CI/CD** and a shared container pipeline component.

Key characteristics:

* Build context: `containers/am`
* Dockerfile: `containers/am/Dockerfile`
* Build argument:

  ```
  --build-arg AM_BASELINE_REPO=${AM_BASELINE_REPO}
  ```
* Runner requirement: `privileged`
* Image is pushed to a tenant or organization registry using an assumed role

The pipeline stages include:

* `build-artifacts`
* `build`
* `test`
* `push`

Static analysis jobs (e.g., SpotBugs) are intentionally disabled for this image build.

---

## Image Naming and Registry

The resulting image is pushed to the organization’s container registry, for example:

```
${TENANT_AWS_ACCOUNT}.dkr.ecr.${AWS_REGION}.amazonaws.com/forgerock/am
```

The registry path and naming convention are fully configurable via CI/CD variables.

---

## SCAP / STIG Tailoring (RHEL 9)

This repository includes a **SCAP tailoring file targeting RHEL 9**, intended for environments aligned with Amazon EKS and modern RHEL-based container images.

The tailoring profile:

* Extends the DISA STIG profile for RHEL 9
* Is applicable to:

  * Red Hat Enterprise Linux 9
  * RHEL-based container images
  * Red Hat container platforms used in Kubernetes environments

### Tailoring Profile Summary

* Benchmark: `ssg-rhel9-ds.xml`
* Base profile: `stig`
* Customizations include:

  * Disabling rules not applicable to containerized workloads
  * Defining a controlled set of authorized system accounts
  * Aligning checks to container-host realities rather than bare-metal assumptions

This tailoring file is provided as a **compliance artifact**.

Consumption of the file depends on the scanning toolchain used (for example: OpenSCAP, SCAP Workbench, or CI-integrated scanners). Ensure that your scanning workflow explicitly references this file if STIG compliance is required.

---

## Local Build (Debug Only)

```bash
docker build \
  --build-arg AM_BASELINE_REPO=<baseline-image> \
  -t forgerock/am:local \
  -f containers/am/Dockerfile \
  containers/am
```

The baseline image must be accessible from the local environment.

---

## Common Failure Points

* **Baseline mismatch**: Path or user assumptions in the overlay no longer match the baseline image
* **Iron Bank mirroring**: Attempting to reference `registry1.dso.mil` directly from restricted networks
* **Permission hardening**: Runtime writes to directories that are intentionally locked down
* **OAuth2 XUI copy**: Missing source directory in the baseline image

---

## Upgrade Guidance

1. Mirror or update the desired baseline image
2. Update `AM_BASELINE_REPO`
3. Build and scan the image
4. Validate:

   * AM startup
   * OAuth2 and XUI behavior
   * File-based configuration loading
5. Promote the image through the organization’s standard registry lifecycle

---

## Files of Interest

* `containers/am/Dockerfile` — AM overlay logic
* `.gitlab-ci.yml` — CI entrypoint
* `templates/variables.yml` — build-time variable contract
* `scap_tailoring.xml` — RHEL 9 STIG tailoring profile
