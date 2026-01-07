#!/bin/sh


set -e

# Check if New Relic agent should be enabled
NEW_RELIC_AGENT_ENABLED=${NEW_RELIC_AGENT_ENABLED:-false}

# If agent is enabled, validate license key is provided
if [ "$NEW_RELIC_AGENT_ENABLED" = "true" ]; then
  if [ -z "$NEW_RELIC_LICENSE_KEY" ]; then
    echo "WARNING: NEW_RELIC_LICENSE_KEY is not set. New Relic agent may not function correctly."
    echo "Set NEW_RELIC_LICENSE_KEY environment variable or set NEW_RELIC_AGENT_ENABLED=false to disable."
  fi
fi

# Build Java command arguments
JAVA_OPTS="-Djava.security.egd=file:/dev/./urandom"

# Add New Relic agent if enabled
if [ "$NEW_RELIC_AGENT_ENABLED" = "true" ]; then
  JAVA_OPTS="$JAVA_OPTS -javaagent:/app/newrelic/newrelic.jar"
  JAVA_OPTS="$JAVA_OPTS -Dnewrelic.config.file=/app/newrelic/newrelic.yml"
  
  # Set environment name
  NEW_RELIC_ENV=${NEW_RELIC_ENVIRONMENT:-production}
  JAVA_OPTS="$JAVA_OPTS -Dnewrelic.environment=$NEW_RELIC_ENV"
fi

# Execute Java application with all options
exec java $JAVA_OPTS -jar app.jar "$@"

