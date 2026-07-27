#!/usr/bin/env sh
#
# Copyright 2019 ForgeRock AS. All Rights Reserved
#

BASE_CATALINA_OPTS="-server"

JPDA_OPTS="-agentlib:jdwp=transport=dt_socket,address=*:8000,server=y,suspend=n"
FIPS_OPTS=""
JDK_JAVA_OPTIONS=""

export CATALINA_OPTS="${CATALINA_OPTS} ${JPDA_OPTS} ${FIPS_OPTS}"

export CATALINA_PID=${CATALINA_HOME}/catalina.pid

CLASSPATH="/opt/bcfips/bc-fips.jar:/opt/bcfips/bctls-fips.jar:/opt/bcfips/bcpkix-fips.jar:/opt/bcfips/bcutil-fips.jar:${CLASSPATH}:$CATALINA_BASE/lib/forgerock-util.jar:$CATALINA_BASE/lib/am-jul.jar:$CATALINA_BASE/lib/joda-time.jar:$CATALINA_BASE/lib/openam-shared.jar"

export CLASSPATH