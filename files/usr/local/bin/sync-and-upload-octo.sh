#!/bin/bash
#
# Cronjob Script: Run prep-upload for cbor and L-Root incoming, then rsync with OCTO. 
#
# 2016 ICANN DNS Engineering
#
LOG_FILE=/var/log/upload-octo.log

function Logging(){
	TIME=$(date +"%d %b %H:%M:%S")
	SERV=$(hostname -s)
	echo "${TIME} ${SERV} sync-and-upload-octo.sh: $*" >> ${LOG_FILE}
}

function LogTime(){
    NOW=$(date +%s)
    Logging "$* finish after: $(( NOW - OLDNOW )) secs"
}

function LogStartProcess(){
    OLDNOW=$(date +%s)
    Logging "$* start"
}

# Start Log
Logging "CRON $0 start"

LogStartProcess "prep-upload CBOR (IMRS 2018 naming version)"
/usr/local/bin/prep-upload.sh \
	-s /opt/volume1/cbor/L-Root \
	-d /opt/volume1/outgoing_octo_cbor \
	-r '[a-z][a-z][0-9][0-9]-[a-z][a-z]-[a-z][a-z][a-z]' \
	-P '*.cbor.xz' &>> ${LOG_FILE}
LogTime "prep-upload CBOR (IMRS 2018 naming version)"

# rsync job for OCTO cbors
LogStartProcess "filesync-upload CBOR"
/usr/local/bin/filesync-upload.sh \
	-s /opt/volume1/outgoing_octo_cbor \
	-D octo7.dev.icann.org \
	-d /data/l-root-traffic/ \
	-u l-root-traffic \
 	-k /home/pcapture/.ssh/OCTO.rsa \
	-b 0 \
	-P '*.l.dns.icann.org' \
	-E \
	-L ${LOG_FILE}
LogTime "filesync-upload CBOR"

# End Log
Logging "CRON $0 finish"
