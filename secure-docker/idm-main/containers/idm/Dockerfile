ARG IDM_BASELINE_REPO

FROM ${IDM_BASELINE_REPO}

USER 0
RUN dnf install -y hostname && \
    dnf clean all && \
    mkdir -p /opt/java-gc && \
    chown -R forgerock:forgerock /opt/java-gc

USER forgerock
ENV IDM_ROOT /opt/openidm
# Harden IDM by removing the Felix OSGI Console. Unless you are a ForgeRock developer, the
# console is rarely required. Your configuration should NOT include conf/felix.webconsole.json
RUN rm -f bundle/org.apache.felix.webconsole*.jar  && \
    rm -f bundle/openidm-felix-webconsole-*.jar
    

# Remove this once https://bugster.forgerock.org/jira/browse/OPENIDM-16100 is integrated
# This sets the RAM based on cgroups to 65% of the container memory
ENV JAVA_OPTS="-Xlog:gc*:file=/opt/java-gc/gc.log:time,uptime,level,tags:filecount=5,filesize=100m -XX:MaxRAMPercentage=65 -XX:InitialRAMPercentage=65 -XX:MaxTenuringThreshold=1 -Djava.security.egd=file:/dev/urandom -XshowSettings:vm -XX:+PrintFlagsFinal -cp /opt/openidm/bundle/*:/opt/openidm/lib/*"


ARG CONFIG_PROFILE=cdk
RUN echo "\033[0;36m*** Building '${CONFIG_PROFILE}' profile ***\033[0m"
COPY --chown=forgerock:root config-profiles/${CONFIG_PROFILE}/ ${IDM_ROOT}
COPY --chown=forgerock:root bin/import-pem-certs.sh ${IDM_ROOT}/bin
COPY --chown=forgerock:root . ${IDM_ROOT}
COPY --chown=forgerock:root bin/docker-entrypoint.sh ${IDM_ROOT}/docker-entrypoint.sh

RUN chmod 0750 ${IDM_ROOT}/bin/*.sh && \
    find ${IDM_ROOT} -type d -print0 | xargs -0 chmod 750