#!/bin/bash 
CONFIG_FILE="$HOME/.sync"
LOG_FILE="$HOME/.sync.log"

if [[ ! -r "$CONFIG_FILE" ]]; then 
  echo "~/.sync doesnt exist or is not readable"
  exit 1
fi 

if [[ -z $NFS ]]; then
  echo "NFS env var not set" 
  exit 1 
fi

if [[ $1 == "-h" ]]; then
  echo "> sync [OPTIONS]"
  echo "Log file stored at $LOG_FILE"
  echo "----------------------------"
  echo "-h:    Show this help screen"
  echo "-d:    Perform a dry run of the command without executing anything"
  exit 0 
fi

mapfile -t FILES < <(cat "$CONFIG_FILE")

for i in "${FILES[@]}"; do 
  if [[ -d $i ]]; then 

    if [[ "${i::1}" == "/" ]]; then 
      i=${i::-1}
    fi
    FOLDER_NAME=${i##*/}
    NFS_FOLDER_PATH="$NFS$FOLDER_NAME"

    if [[ ! -d $NFS_FOLDER_PATH ]]; then 
      if [[ "$1" == "-d" ]]; then 
        echo "cp -r $i $NFS"
      else
        cp -r "$i" "$NFS"
        if [[ $? -ne 0 ]]; then 
          echo "ERROR CODE: $? COMMAND: cp -r $i $NFS TIMESTAMP $(date)" >> "$LOG_FILE"
          exit 1 
        fi
      fi
    fi  

    mapfile -t FILES_IN_DIR < <(ls "$i")
    mapfile -t FILES_IN_DIR_TARGET < <(ls "$NFS_FOLDER_PATH") 
    if [[ ${#FILES_IN_DIR[@]} -ne ${#FILES_IN_DIR_TARGET[@]} ]]; then 
      if [[ "$1" == "-d" ]]; then 
        echo "cp -r $i $NFS"
      else
        cp -r "$i" "$NFS"
        if [[ $? -ne 0 ]]; then 
          echo "ERROR CODE: $? COMMAND: cp -r $i $NFS TIMESTAMP $(date)" >> "$LOG_FILE"
          exit 1 
        fi 
      fi

    else     
      __index=0
      for j in "${FILES_IN_DIR[@]}"; do
        CLIENT_HASH=$(sha1sum "$i/$j" | awk '{print $1}')
        SERVER_HASH=$(sha1sum "$NFS_FOLDER_PATH/${FILES_IN_DIR_TARGET[__index]}" | awk '{print $1}')

        
        if [[ "$CLIENT_HASH" != "$SERVER_HASH" ]]; then
          if [[ "$1" == "-d" ]]; then 
            echo "cp -r $i/$j $NFS_FOLDER_PATH"
          else
            cp -r "$i/$j" "$NFS_FOLDER_PATH"
            if [[ $? -ne 0 ]]; then 
              echo "ERROR CODE: $? COMMAND: cp -r $i/$j $NFS_FOLDER_PATH TIMESTAMP $(date)" >> "$LOG_FILE"
              exit 1 
            fi
          fi
        fi

        ((__index++))
      done
    fi

  elif [[ -r $i ]]; then 

    CLIENT_HASH=$(sha1sum "$i" | awk '{print $1}')
    SERVER_HASH=$(sha1sum "$NFS${i##*/}" | awk '{print $1}')
    if [[ $CLIENT_HASH != "$SERVER_HASH" ]]; then 
      if [[ $1 == "-d" ]]; then 
        echo "cp -r $i $NFS"
      else
        cp -r "$i" "$NFS"
        if [[ $? -ne 0 ]]; then 
          echo "ERROR CODE: $? COMMAND: cp -r $i $NFS TIMESTAMP $(date)" >> "$LOG_FILE"
          exit 1 
        fi
      fi
    fi 
  else
    echo "Unknown Error"
    exit 1
  fi 
done
