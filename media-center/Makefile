.DEFAULT_GOAL := help
.SILENT:

GREEN  := $(shell tput -Txterm setaf 2)
YELLOW := $(shell tput -Txterm setaf 3)
RESET  := $(shell tput -Txterm sgr0)

## Starts the containers
start:
	docker-compose up -d --remove-orphans

## Stops the containers
stop:
	docker-compose down

## Restart the containers
restart:
	docker-compose restart

## Stops the containers, updates the images and then starts the containers again
update:
	docker-compose pull
	docker-compose restart
	docker image prune -a -f

## Starts the containers needed for torrents
torrents:
	docker-compose up -d

## Cleanup the names of episodes
cleanup:
	./cleanup.sh

## Backup the data to the NAS
backup:
	rsync -ravz --delete --exclude="plex/" --exclude="torrents/" /var/media/ /media/Backup/rpi/
	# rsync -ravz --delete /var/lib/homebridge/ /media/Backup/homebridge/
	tar -vcz --exclude="./Cache" -f /tmp/plex-backup.tar.gz /var/media/plex
	cp /tmp/plex-backup.tar.gz /media/Backup/
	rm -f /tmp/plex-backup.tar.gz

## Prints this help
help:
	@echo "\nUsage: make ${YELLOW}<target>${RESET}\n\nThe following targets are available:\n";
	@awk -v skip=1 \
		'/^##/ { sub(/^[#[:blank:]]*/, "", $$0); doc_h=$$0; doc=""; skip=0; next } \
		 skip  { next } \
		 /^#/  { doc=doc "\n" substr($$0, 2); next } \
		 /:/   { sub(/:.*/, "", $$0); printf "\033[34m%-30s\033[0m\033[1m%s\033[0m %s\n", $$0, doc_h, doc; skip=1 }' \
		$(MAKEFILE_LIST)
