ARG AM_BASELINE_REPO


FROM ${AM_BASELINE_REPO}

WORKDIR ${FORGEROCK_HOME}

USER 0

RUN dnf update -y && \
    dnf install -y git \
    && dnf clean all

# IAM-434: Preserves the native XUI code in a new location specifically for OAuth 2-related UI needs.
RUN cp -pR ${CATALINA_HOME}/webapps/am/XUI ${CATALINA_HOME}/webapps/am/OAuth2_XUI

COPY --chown=forgerock:root *.sh ${FORGEROCK_HOME}/
COPY --chown=forgerock:root setenv.sh ${CATALINA_HOME}/bin
COPY --chown=forgerock:root config ${FORGEROCK_HOME}/cdk/config
#COPY --chown=forgerock:root cacerts.bcfks ${FORGEROCK_HOME}/amtruststore

RUN rm -rf ${AM_HOME}/config/services && \
    mkdir -p ${AM_HOME}/config/services && \
    find ${FORGEROCK_HOME} -type d -print0 | xargs -0 chmod 750 && \
    find ${FORGEROCK_HOME} -type f -print0 | xargs -0 chmod 640 && \
    find ${FORGEROCK_HOME} -type f -name "*.sh" -print0 | xargs -0 chmod 750 && \
    chown -R forgerock:root ${FORGEROCK_HOME}

USER forgerock

ENV FBC_BASE_PATHS="-Dcom.forgerock.am.fileconfig.basepaths=/home/forgerock/base/config/services,/home/forgerock/cdk/config/services"
