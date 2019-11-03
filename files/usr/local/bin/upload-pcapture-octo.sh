#!/bin/bash
#
# Cronjob Script: rsync pcapture files to OCTO. 
#
# 2019 ICANN DNS Engineering
#
LOG_FILE=/var/log/upload-octo.log

# rsync job for OCTO pcaps
/usr/local/bin/filesync-upload.sh \
	-s /opt/volume1/pcapture \
	-D octo6.dev.icann.org \
	-d /data/l-root-traffic/ \
	-u l-root-traffic \
 	-k /home/pcapture/.ssh/OCTO.rsa \
	-b 0 \
	-P '*' \
	-E \
	-L ${LOG_FILE}
