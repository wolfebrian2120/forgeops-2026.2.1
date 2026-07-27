# Mutable DS image used by the ds-operator
#
# This image is designed to run setup at runtime, not docker build time. It is a
# fully "mutable", database like image - where all volatile data (including configuration and schema)
# is on a PVC. This behaves like a traditonal VM
ARG DS_BASELINE_REPO

#FROM ${DS_BASELINE_REPO}
FROM public.ecr.aws/j6g9p0i8/forgeops-secure/pingds:v8.0.2_2

USER forgerock

# The PVC mount point where all writeable data is stored.
ENV DS_DATA_DIR ${DS_ROOT}/data

ENV PATH $PATH:/opt/jdk/bin:${DS_ROOT}/bin

# Add the default scripts to be used if the deployer does not provide an implementation.
# See default-scripts/setup
COPY --chown=forgerock:root default-scripts ${DS_ROOT}/default-scripts
COPY --chown=forgerock:root ldif-ext ${DS_ROOT}/ldif-ext
COPY --chown=forgerock:root *.sh ${DS_ROOT}/

# Add custom schema files
COPY --chown=forgerock:root config/schema/*.ldif ${DS_ROOT}/template/db/schema


USER 0

RUN microdnf install -y tar gzip
RUN chmod 0750 -R ${DS_ROOT}/default-scripts
RUN chmod 0750 ${DS_ROOT}/*.sh

USER forgerock

WORKDIR /opt/opendj

# The ds deployment uses PEM based certificates. This sets the location of the certs.
# This is set at docker *build* time. If you change this at runtime you must edit the config.ldif.
ENV PEM_KEYS_DIRECTORY "/var/run/secrets/keys/ds"
ENV PEM_TRUSTSTORE_DIRECTORY "/var/run/secrets/keys/truststore"

ENV JDK_JAVA_FIPS_OPTIONS="--add-exports=java.base/sun.security.internal.spec=ALL-UNNAMED --add-exports=java.base/sun.security.provider=ALL-UNNAMED"
ENV JDK_JAVAC_FIPS_OPTIONS="-J--add-exports=java.base/sun.security.internal.spec=ALL-UNNAMED -J--add-exports=java.base/sun.security.provider=ALL-UNNAMED"

# This is the basic DS setup from the DS repo. It does the bare bones
# setup - without any profiles. Profile setup will come later at runtime.
# Create a dummy password file so the setup script has something to read
# password that meets FIPS length requirements (14+ chars)
RUN ls -lah *
RUN echo "TemporaryPass123!" > password && \
    ./ds-setup.sh && \
    rm ./ds-setup.sh && \
    rm -fr ldif-ext && \
    rm password


