#!/bin/bash

DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" >/dev/null 2>&1 && pwd )"

cd $DIR


DB="plex/Library/Application\ Support/Plex\ Media\ Server/Plug-in\ Support/Databases/com.plexapp.plugins.library.db"

make stop
cp -f "/var/media/${DB}" "/var/media/${DB}.backup"
#docker-compose exec plex "/usr/lib/plexmediaserver/Plex\ SQLite" "/config/${DB}" "DROP index 'index_title_sort_naturalsort'"
#docker-compose exec plex "/usr/lib/plexmediaserver/Plex\ SQLite" "/config/${DB}" "DELETE from schema_migrations where version='20180501000000'"
docker-compose exec plex "/usr/lib/plexmediaserver/Plex\ SQLite" "/config/${DB}" "UPDATE metadata_items SET title = replace(title, '(1)', '(Part 1)'), title_sort = replace(title_sort, '(1)', '(Part 1)') WHERE metadata_type = 4;"
docker-compose exec plex "/usr/lib/plexmediaserver/Plex\ SQLite" "/config/${DB}" "UPDATE metadata_items SET title = replace(title, '(2)', '(Part 2)'), title_sort = replace(title_sort, '(2)', '(Part 2)') WHERE metadata_type = 4;"
docker-compose exec plex "/usr/lib/plexmediaserver/Plex\ SQLite" "/config/${DB}" "UPDATE metadata_items SET title = replace(title, '(3)', '(Part 3)'), title_sort = replace(title_sort, '(3)', '(Part 3)') WHERE metadata_type = 4;"
make start