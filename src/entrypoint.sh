#!/bin/bash
set -e

INVOKE_LOG_STDOUT=${INVOKE_LOG_STDOUT:-FALSE}

invoke () {
    if [ "$INVOKE_LOG_STDOUT" = "true" ] || [ "$INVOKE_LOG_STDOUT" = "True" ]; then
        /usr/local/bin/invoke "$@"
    else
        mkdir -p /usr/src/my_geonode
        /usr/local/bin/invoke "$@" > /usr/src/my_geonode/invoke.log 2>&1
    fi
    echo "$@ tasks done"
}

# СЃС‚Р°СЂС‚ cron (РЅРµ РєСЂРёС‚РёС‡РЅРѕ, РЅРѕ РїРѕР»РµР·РЅРѕ)
service cron restart || true

echo -e "\n\n\n-----------------------------------------------------"
echo "STARTING DJANGO ENTRYPOINT $(date)"
echo "-----------------------------------------------------"

# РёРЅРѕРіРґР° РїРѕР»РµР·РЅРѕ
invoke update || true

# РїРѕРґС…РІР°С‚РёРј РѕРєСЂСѓР¶РµРЅРёРµ, РµСЃР»Рё РµСЃС‚СЊ
[ -f "$HOME/.bashrc" ] && source "$HOME/.bashrc"
[ -f "$HOME/.override_env" ] && source "$HOME/.override_env"

echo "DOCKER_API_VERSION=$DOCKER_API_VERSION"
echo "POSTGRES_USER=$POSTGRES_USER"
echo "DATABASE_URL=$DATABASE_URL"
echo "GEODATABASE_URL=$GEODATABASE_URL"
echo "SITEURL=$SITEURL"
echo "ALLOWED_HOSTS=$ALLOWED_HOSTS"
echo "GEOSERVER_PUBLIC_LOCATION=$GEOSERVER_PUBLIC_LOCATION"
echo "MONITORING_ENABLED=$MONITORING_ENABLED"

cmd="$@"

if [ "${IS_CELERY}" = "true" ] || [ "${IS_CELERY}" = "True" ]; then
    echo "Executing Celery server: $cmd"
else
    invoke migrations
    invoke prepare

    if [ "${FORCE_REINIT}" = "true" ] || [ "${FORCE_REINIT}" = "True" ] || [ ! -e "/mnt/volumes/statics/geonode_init.lock" ]; then
        invoke fixtures
        invoke monitoringfixture
        invoke initialized
        invoke updateadmin
    fi

    invoke statics
    echo "Executing UWSGI server: $cmd"
fi

echo "-----------------------------------------------------"
echo "FINISHED DJANGO ENTRYPOINT"
echo "-----------------------------------------------------"

echo "got command: $cmd"
exec $cmd
