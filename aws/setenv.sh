# Tomcat reads this file at startup. The settings themselves are in ~/app.parameters.
# Install as ~/tomcat/bin/setenv.sh

. "$HOME/app.parameters"

# Must match PIDFile in tomcat.service.
CATALINA_PID="$CATALINA_BASE/pidfile"

CATALINA_OPTS="$JVM_HEAP $CATALINA_OPTS"
