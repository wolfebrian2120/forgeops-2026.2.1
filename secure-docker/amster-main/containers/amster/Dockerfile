ARG AMSTER_BASELINE_REPO

FROM ${AMSTER_BASELINE_REPO}
USER root

RUN dnf update -y && \
    dnf clean all && \
    rm -rf /var/cache/dnf/ /var/tmp/* /tmp/* /var/tmp/.???* /tmp/.???* && \
    cp -R /opt/bcfips/*.jar /opt/amster

USER forgerock

ENV SERVER_URI /am

ARG CONFIG_PROFILE=cdk
RUN echo "\033[0;36m*** Building '${CONFIG_PROFILE}' profile ***\033[0m"
COPY --chown=forgerock:root config-profiles/${CONFIG_PROFILE}/ /opt/amster
COPY --chown=forgerock:root scripts /opt/amster
# This is needed to make amster happy. It wants to create a preferences directory
RUN chmod 775 /opt/amster


ENTRYPOINT [ "/opt/amster/docker-entrypoint.sh" ]
