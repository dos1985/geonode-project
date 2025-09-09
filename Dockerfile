FROM geonode/geonode-base:latest-ubuntu-22.04
LABEL GeoNode development team

RUN mkdir -p /usr/src/my_geonode

RUN apt-get update -y && apt-get install -y curl wget unzip gnupg2 locales

RUN sed -i -e 's/# C.UTF-8 UTF-8/C.UTF-8 UTF-8/' /etc/locale.gen && \
    locale-gen
ENV LC_ALL=C.UTF-8
ENV LANG=C.UTF-8

# Кладём исходники и работаем из них
COPY src /usr/src/my_geonode/
WORKDIR /usr/src/my_geonode

# Скрипты ожидания БД/целери
COPY src/wait-for-databases.sh /usr/bin/wait-for-databases
RUN chmod +x /usr/bin/wait-for-databases
RUN chmod +x /usr/src/my_geonode/tasks.py \
    && chmod +x /usr/src/my_geonode/entrypoint.sh

COPY src/celery.sh /usr/bin/celery-commands
RUN chmod +x /usr/bin/celery-commands

COPY src/celery-cmd /usr/bin/celery-cmd
RUN chmod +x /usr/bin/celery-cmd \
 && apt-get update && apt-get install -y --no-install-recommends dos2unix \
 && dos2unix /usr/bin/celery-cmd \
 && head -n1 /usr/bin/celery-cmd \
 && rm -rf /var/lib/apt/lists/*


# Python зависимости и установка проекта в editable-режиме
RUN yes w | pip install --src /usr/src -r requirements.txt && \
    yes w | pip install -e .

# Чистка
RUN apt-get autoremove --purge -y && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

EXPOSE 8000
# ENTRYPOINT /usr/src/my_geonode/entrypoint.sh
ENTRYPOINT ["/usr/src/my_geonode/entrypoint.sh"]
CMD ["uwsgi","--ini","/usr/src/my_geonode/uwsgi.ini"]