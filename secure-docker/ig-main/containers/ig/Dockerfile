ARG IG_BASELINE_REPO

FROM ${IG_BASELINE_REPO}

WORKDIR ${INSTALL_DIR}

USER 0

RUN dnf update -y \
    && dnf clean all

USER forgerock

# Copy all config files into the docker image.
# The default ig directory is /var/ig, and it expects subfolders config/ and scripts/ (if required)
ARG CONFIG_PROFILE=cdk
RUN echo "\033[0;36m*** Building '${CONFIG_PROFILE}' profile ***\033[0m"
COPY --chown=forgerock:root config-profiles/${CONFIG_PROFILE}/ /var/ig
COPY --chown=forgerock:root . /var/ig
RUN chmod -R o-rwx /var/ig