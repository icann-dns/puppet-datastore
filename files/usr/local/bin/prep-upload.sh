#!/usr/bin/env bash
# 
# Create HARD links for files so they can be uploaded from a new dir (and then deleted from a new process)
#
# 2018 ICANN DNS Engineering
#set -f
export PATH=/usr/bin:/bin

# Parsing options
while getopts "s:d:r:P:" opt; do
   case $opt in
     s ) SRCDIR=${OPTARG} ;;
	 d ) DSTDIR=${OPTARG} ;;
	 r ) REGEXDIR=${OPTARG} ;;
	 P ) PATTERNFILE=${OPTARG} ;;
   esac
done  

# Values by default if not set (to mantain cross compability)
LOG_ALLFILES="allfiles.log"
LOG_LASTFILE="lastfile.log"
if [ -z ${SRCDIR} ] ; then
   SRCDIR=/opt/volume1/cbor
fi

if [ -z ${DSTDIR} ] ; then
   DSTDIR=/opt/volume1/outgoing_octo_cbor
fi

if [ -z ${REGEXDIR} ] ; then
   REGEXDIR='[a-z][a-z][0-9][0-9]-[a-z][a-z]-[a-z][a-z][a-z]'
fi

if [ -z ${PATTERNFILE} ] ; then
   PATTERNFILE='*.cbor.xz'
fi

# Main starts here

for DIR in $(find ${SRCDIR} -maxdepth 1 -type d -name "${REGEXDIR}" -print|sort) ; do
    cd ${DIR}
    
	# Check out DST DIR to see what was the last file syncd and the line number position
	NAME="$(basename ${DIR})"
	if [[ ${NAME} =~ .*l.dns.icann.org ]] ; then
	   SERVER=${NAME}
	else
	   SERVER=${NAME}.l.dns.icann.org
	   cd cbor 2>/dev/null
	   if [ $? -eq 0 ] ; then 
	   	   DIR=${DIR}/cbor
	   fi   
    fi
	
    # Check out SRCDIR and store all those filenames in a log-file.
    # Overwrite OK. Ordered by time... newest at bottom.
    # stop using ls as we hit ARG_MAX limit
    # ls -tr ${PATTERNFILE} > ${DIR}/${LOG_ALLFILES} 
    find . -maxdepth 1 -type f -name "${PATTERNFILE}" -printf '%P\n' 2>/dev/null|sort > ${DIR}/${LOG_ALLFILES}

	# Reduce dir size (See bug http://linux.derkeiler.com/Mailing-Lists/Kernel/2009-05/msg07244.html)
	mkdir -p ${DSTDIR}/${SERVER}  ${DSTDIR}/${SERVER}-tmp
	rsync -aq ${DSTDIR}/${SERVER}/ ${DSTDIR}/${SERVER}-tmp
	rm -rf ${DSTDIR}/${SERVER}
	mv -f ${DSTDIR}/${SERVER}-tmp ${DSTDIR}/${SERVER}

    if [ -f ${DSTDIR}/${SERVER}/${LOG_LASTFILE} ] ; then
       LAST=$(tail -n 1 ${DSTDIR}/${SERVER}/${LOG_LASTFILE} 2>/dev/null)
       NUM=$(grep -n ${LAST} ${DIR}/${LOG_ALLFILES} 2>/dev/null| cut -d ":" -f1)
    else
       NUM=0
    fi
    NUM=$((NUM+1)) # Adding 1 to NUM so we start from the next one from the list.
    
    if [ $NUM -le 0 ] ; then
       echo "Weird number ($NUM) caught in ${DSTDIR}/${SERVER}/${LOG_LASTFILE}"
       exit 1
    fi
    
    # Now we can create hard links from that list starting from the last file already syncd
    for FILE in $(tail -n +${NUM} ${DIR}/${LOG_ALLFILES}) ; do
        if [ ! -e ${DSTDIR}/${SERVER}/${FILE} ] ; then 
           ln ${DIR}/${FILE} ${DSTDIR}/${SERVER}/
           if [ $? -eq 0 ] ; then
              echo ${FILE} > ${DSTDIR}/${SERVER}/${LOG_LASTFILE}
           fi
        fi
    done
done
